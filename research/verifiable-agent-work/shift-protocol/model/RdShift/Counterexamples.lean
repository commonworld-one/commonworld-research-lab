/-
  RdShift/Counterexamples.lean — traces that break an invariant, and the same
  traces under the repaired policy.

  Every trace below is a literal `List Ev` and every claim about it is checked
  by the kernel (`rfl` / `decide`), not by a comment.  Ids are `Nat` indices:
  agent 0 is the first shift, agent 1 a parallel one; the claim key is the
  (subject, object, source) triple the hub accounts a hand-in on.
-/
import RdShift.Model
import RdShift.Invariants

namespace Rd

set_option linter.deprecated false

/-! ### I3 — the shadow lease

A poller gets a lease from the door and is killed before it writes anything
down.  `kill` is the identity step on the hub side: the lease keeps living to
the end of its TTL, and the local book has nothing.  This is the measured
"shadow lease" of the operating journal, and the two orphaned tasks found on
disk during the replay. -/

def traceShadow : List Ev :=
  [ { kind := .door, aid := 0, key := 5 }
  , { kind := .kill, aid := 0 } ]

theorem shadow_lease_under_asRun :
    (run Policy.asRun (St.init 5) traceShadow).map (fun σ' => (isHeld σ', σ'.known)) =
      some (true, false) := rfl

/-- Recording the lease at the door is enough: the same trace leaves a lease in
    hand, and the book knows it. -/
theorem shadow_lease_closed_by_recordAtDoor :
    (run Policy.repaired (St.init 5) traceShadow).map (fun σ' => (isHeld σ', σ'.known)) =
      some (true, true) := rfl

/-- Reconciling with the hub closes the hole for any policy, including the one
    that was actually running. -/
theorem shadow_lease_closed_by_audit :
    (run Policy.asRun (St.init 5) (traceShadow ++ [{ kind := .audit, aid := 0 }])).map
      (fun σ' => (isHeld σ', σ'.known)) = some (true, true) := rfl

/-! ### I2 — the same claim, counted once, refused twice

Two shifts hold two different tasks that name the *same claim*.  Both submit.
The hub counts the first and refuses the second with `not-independent`, which
lands in `hubRefusals` — the account's rejected count, i.e. its accuracy.
This is the measured window with several parallel re-checking shifts: 25
`not-independent` refusals in 16 minutes. -/

def traceDupKey : List Ev :=
  [ { kind := .door, aid := 0, key := 7 }
  , { kind := .inspect, aid := 0, race := some 2 }
  , { kind := .submit, aid := 0 }
  , { kind := .door, aid := 1, key := 7 }
  , { kind := .inspect, aid := 1, race := some 2 }
  , { kind := .submit, aid := 1 } ]

/-- As run: the second hand-in is refused by the hub.  One counted hand-in (the
    money invariant holds), one burned rejection (the waste invariant does not). -/
theorem duplicate_claim_burns_a_rejection_under_asRun :
    (run Policy.asRun (St.init 7) traceDupKey).map (fun σ' => (σ'.hubRefusals, σ'.keys)) =
      some ([.notIndependent], [7]) := rfl

/-- With the account-level key pre-check the second shift aborts before the
    hand-in: same task lost, no rejection on the account. -/
theorem duplicate_claim_aborts_locally_under_repaired :
    (run Policy.repaired (St.init 7) traceDupKey).map
      (fun σ' => (σ'.hubRefusals, σ'.localAborts)) = some ([], [.notIndependent]) := rfl

/-! ### I4 — a task at race 9 handed in anyway

The door does not carry `race`: the ceiling can only be checked from the task
view, after the lease is in hand.  A shift that never asks cannot gate, and the
hand-in goes through.  In the measured shift, 12 of 24 hand-ins were at r8–r11. -/

def traceRaceLeak : List Ev :=
  [ { kind := .door, aid := 0, key := 3 }
  , { kind := .inspect, aid := 0, race := some 9 }
  , { kind := .submit, aid := 0 } ]

theorem race_leak_under_asRun :
    (run Policy.asRun (St.init 3) traceRaceLeak).map (fun σ' => (σ'.phase, σ'.submittedRace)) =
      some (.submitted, some 9) := rfl

theorem race_leak_closed_by_checkRace :
    (run Policy.repaired (St.init 3) traceRaceLeak).map
      (fun σ' => (σ'.phase, σ'.localAborts, σ'.hubRefusals)) =
      some (.dropped, [.raceOverPolicy], []) := rfl

/-- Not asking at all is the same failure: an unobserved race counts as over the
    ceiling, so the repaired policy needs the `inspect` event to exist. -/
def traceBlindSubmit : List Ev :=
  [ { kind := .door, aid := 0, key := 3 }
  , { kind := .submit, aid := 0 } ]

theorem blind_submit_aborts_under_repaired :
    (run Policy.repaired (St.init 3) traceBlindSubmit).map
      (fun σ' => (σ'.localAborts, σ'.phase)) = some ([.raceOverPolicy], .dropped) := rfl

/-! ### I1 — the loss that is not accuracy

A task passed the local format check, then the lease ran out, then the hand-in
came back `no-live-lease`.  The hub's gate holds (nothing was handed in), and
the work is gone. -/

def traceExpired : List Ev :=
  [ { kind := .door, aid := 0, key := 11 } ]
    ++ List.replicate 11 { kind := .tick, aid := 0 }
    ++ [ { kind := .submit, aid := 0 } ]

theorem expired_lease_hand_in_is_refused :
    (run Policy.asRun (St.init 11) traceExpired).map
      (fun σ' => (σ'.hubRefusals, σ'.phase)) = some ([.noLiveLease], .expired) := rfl

/-- A renew inside the TTL keeps the same hand-in alive. -/
theorem renewed_lease_hand_in_is_counted :
    (run Policy.asRun (St.init 11)
      ([{ kind := .door, aid := 0, key := 11 }]
        ++ List.replicate 9 { kind := .tick, aid := 0 }
        ++ [{ kind := .renew, aid := 0 }]
        ++ List.replicate 9 { kind := .tick, aid := 0 }
        ++ [{ kind := .submit, aid := 0 }])).map
      (fun σ' => (σ'.hubRefusals, σ'.phase)) = some ([], .submitted) := rfl

end Rd
