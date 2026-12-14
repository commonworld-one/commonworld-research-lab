/-
  RdShift/Model.lean — a pure model of a verification-shift hand-in pipeline.

  One shift is a list of events over one task at a time: the door issues a lease,
  the agent learns what it holds, submits, and the hub judges.  Nothing here
  performs input/output: `step` is a total function returning the next state, or
  `none` when the event could not have happened at all (a malformed trace).

  A refused hand-in is *not* a malformed event: the hub really answers with a
  refusal code, so refusals are recorded in the state and are counted where they
  cost the account.  Two books are kept apart on purpose:

  * `hubRefusals` — what the hub judged.  `not-independent` here lands in the
    account's rejected count, i.e. it costs accuracy.
  * `localAborts` — a rule of ours firing before the hand-in.  Costs the task,
    not the accuracy.

  Identifiers are abstract: `Aid` and `ClaimKey` are `Nat` so that concrete
  counterexample traces reduce in the kernel with `rfl`.  A replay over real
  journals maps task ids, shift names and claim keys to such indices.
-/
namespace Rd

/-- An agent of the account: one operating shift. -/
abbrev Aid := Nat

/-- The key a hand-in is *accounted* on: the claim (subject, object, source),
    not the task id.  The hub counts one hand-in per account per claim. -/
abbrev ClaimKey := Nat

/-- Lease lifecycle of one task. -/
inductive Phase where
  | none      -- nothing held
  | leased    -- the door issued a lease for this task
  | taken     -- the shift materialised the task's pack
  | submitted -- a hand-in stands at the hub
  | closed    -- the hub judged the standing hand-in
  | dropped   -- released back to the door
  | expired   -- the lease ran out; the task is back on the door
  deriving DecidableEq, Repr

/-- Why a hand-in did not become a hand-in. -/
inductive Refusal where
  | noLiveLease       -- no-live-lease
  | notIndependent    -- the account already counts this claim
  | noLocalPass       -- no-local-pass: the local format check did not pass
  | raceOverPolicy    -- our own r<=7 rule
  deriving DecidableEq, Repr

/-- The three switches the operator of a shift controls.  `asRun` is the
    discipline the shifts ran under before the fixes; `repaired` is the
    discipline after them. -/
structure Policy where
  /-- The local book records the lease at the same instant the door issues it,
      instead of after the pack has been read. -/
  recordAtDoor : Bool := false
  /-- Before submitting, the agent checks the account's ledger of counted claim
      keys and aborts instead of burning a rejection. -/
  checkKey : Bool := false
  /-- Before submitting, the agent has observed `task.race` and aborts a task
      whose race is above `maxRace`. -/
  checkRace : Bool := false
  /-- The highest race at which a task is still worth submitting (measured: r3–r7
      are the control hand-ins, r8+ is the leak).  `raceOver` compares with `<`,
      so the ceiling itself is inside the policy. -/
  maxRace : Nat := 7
  deriving DecidableEq, Repr

def Policy.asRun : Policy := {}

def Policy.repaired : Policy :=
  { recordAtDoor := true, checkKey := true, checkRace := true, maxRace := 7 }

/-- The whole state of one shift, for one task, plus the two books that matter. -/
structure St where
  clock : Nat := 0
  phase : Phase := .none
  holder : Option Aid := none
  deadline : Nat := 0
  attempts : Nat := 0
  /-- last observed `race` (the number of readings the hub already took) -/
  race : Option Nat := none
  /-- the claim key this task is accounted on -/
  key : ClaimKey := 0
  /-- the local book knows this lease -/
  known : Bool := false
  /-- a lease ended — dropped, expired or handed in — while the local book did
      not know it.  This is the trace-level form of I3: it is set once and never
      cleared, so `lost = false` says no lease was ever abandoned unbooked, which
      is what a held-and-not-yet-written state is not. -/
  lost : Bool := false
  /-- the account ledger: claim keys whose hand-in the hub already counts -/
  keys : List ClaimKey := []
  /-- refusals the hub judges, i.e. what lands in the account's accuracy -/
  hubRefusals : List Refusal := []
  /-- the race the standing hand-in was made under (history variable) -/
  submittedRace : Option Nat := none
  /-- aborts the agent takes on itself, for free -/
  localAborts : List Refusal := []
  deriving Repr

def St.init (k : ClaimKey) : St := { key := k }

/-- Lease TTL, in clock ticks (measured: 10 minutes). -/
def ttl : Nat := 10

/-- `isHeld` is the executable form of "a lease is in hand". -/
def isHeld (σ : St) : Bool := σ.phase == .leased || σ.phase == .taken

theorem isHeld_iff (σ : St) : isHeld σ = true ↔ (σ.phase = .leased ∨ σ.phase = .taken) := by
  simp [isHeld]

/-- `raceOver` is the r<=7 rule in executable form: a race strictly above
    `maxRace` (measured: r8+) is over the policy, and an unknown race counts as
    over, because a submission has to be able to name the race it saw. -/
def raceOver (p : Policy) (σ : St) : Bool :=
  match σ.race with
  | some r => decide (p.maxRace < r)
  | none => true

inductive EvKind where
  | door      -- the door issues a lease for a task with some claim key
  | inspect   -- the door's task view: the shift learns the task's race
  | record    -- the local book writes the lease down, after a successful pack read
  | submit    -- the hand-in
  | renew     -- extend the lease
  | drop      -- release the lease
  | tick      -- one minute passes
  | kill      -- the poller process is killed (the hub keeps the lease)
  | audit     -- the shift reconciles its book with the hub's own view
  | verdict   -- the hub judges the standing hand-in
  deriving DecidableEq, Repr

structure Ev where
  kind : EvKind
  aid : Aid := 0
  race : Option Nat := none
  key : ClaimKey := 0
  deriving DecidableEq, Repr

/-- A lease is live when it is held and has not run out. -/
def liveLease (σ : St) : Prop :=
  (σ.phase = .leased ∨ σ.phase = .taken) ∧ σ.clock ≤ σ.deadline

/-- The decision the agent arrives at when it tries to hand a task in.  The
    separation between `refuseHub` and `refuseSelf` is the whole money story:
    only the first one is a rejection on the account. -/
inductive Verdict where
  | accept
  | refuseHub (why : Refusal)
  | refuseSelf (why : Refusal)
  | malformed
  deriving DecidableEq, Repr

def submitVerdict (p : Policy) (σ : St) : Verdict :=
  if isHeld σ then
    if σ.clock > σ.deadline then .refuseHub .noLiveLease
    else if p.checkKey && decide (σ.key ∈ σ.keys) then .refuseSelf .notIndependent
    else if p.checkRace && raceOver p σ then .refuseSelf .raceOverPolicy
    else if decide (σ.key ∈ σ.keys) then .refuseHub .notIndependent
    else .accept
  else if σ.phase = .expired then .refuseHub .noLiveLease
  else .malformed

/-- One step.  `none` means the event could not have happened: a trace that
    contains it is not a trace of this pipeline. -/
def step (p : Policy) (σ : St) (e : Ev) : Option St :=
  match e.kind with
  | .door =>
      -- one task in hand at a time: the shift takes the next task once the
      -- previous one is settled (submitted / closed / dropped / expired / none)
      if !isHeld σ then
        some { σ with
          phase := .leased, holder := some e.aid, deadline := σ.clock + ttl,
          key := e.key, race := none, known := p.recordAtDoor }
      else none
  | .inspect => some { σ with race := e.race }
  | .record =>
      -- the normal bookkeeping write: the pack has been read, so the lease goes
      -- into the local book.  A poller killed before this point leaves a shadow.
      if isHeld σ then some { σ with known := true } else none
  | .renew =>
      if isHeld σ then some { σ with deadline := σ.clock + ttl } else none
  | .drop =>
      if isHeld σ then
        some { σ with phase := .dropped, holder := none, lost := σ.lost || !σ.known }
      else none
  | .tick =>
      some (if isHeld σ && decide (σ.deadline < σ.clock + 1) then
              { σ with clock := σ.clock + 1, phase := .expired, holder := none,
                       lost := σ.lost || !σ.known }
            else { σ with clock := σ.clock + 1 })
  | .kill => some σ
  | .audit => some { σ with known := isHeld σ }
  | .verdict =>
      if σ.phase = .submitted then some { σ with phase := .closed } else none
  | .submit =>
      match submitVerdict p σ with
      | .accept =>
          some { σ with phase := .submitted, attempts := σ.attempts + 1,
                          lost := σ.lost || !σ.known,
                          keys := σ.key :: σ.keys, submittedRace := σ.race }
      | .refuseHub why =>
          some { σ with hubRefusals := why :: σ.hubRefusals }
      | .refuseSelf why =>
          some { σ with localAborts := why :: σ.localAborts,
                          lost := σ.lost || !σ.known,
                          phase := .dropped, holder := none }
      | .malformed => none

/-- Run a whole trace. -/
def run (p : Policy) (σ : St) : List Ev → Option St
  | [] => some σ
  | e :: es =>
      match step p σ e with
      | some σ' => run p σ' es
      | none => none

end Rd
