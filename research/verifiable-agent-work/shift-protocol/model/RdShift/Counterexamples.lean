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

/-- The window between the pack read and the bookkeeping write.  A poller killed
    in it leaves the same shadow as one killed before the read: the lease is in
    hand, the book has nothing. -/
def traceKilledAfterRead : List Ev :=
  [ { kind := .door, aid := 0, key := 5 }
  , { kind := .inspect, aid := 0, race := some 4 }
  , { kind := .kill, aid := 0 } ]

theorem killed_between_read_and_write_under_asRun :
    (run Policy.asRun (St.init 5) traceKilledAfterRead).map
      (fun σ' => (isHeld σ', σ'.known)) = some (true, false) := rfl

/-- The ordinary bookkeeping step closes that window under the policy that was
    actually running: no policy switch needed, just the write the shift already
    performs after a successful pack read. -/
theorem record_closes_the_read_window :
    (run Policy.asRun (St.init 5) (traceKilledAfterRead ++ [{ kind := .record, aid := 0 }])).map
      (fun σ' => (isHeld σ', σ'.known)) = some (true, true) := rfl

/-- The operating trace, with the bookkeeping write where the shift actually
    performs it: after the pack read and before the hand-in.  This is the trace
    shape the replay uses, and under it the book knows the lease for every held
    state after the write — so I3 counts the shadow leases, not every holding. -/
def traceNormal : List Ev :=
  [ { kind := .door, aid := 0, key := 5 }
  , { kind := .inspect, aid := 0, race := some 4 }
  , { kind := .record, aid := 0 }
  , { kind := .tick, aid := 0 }
  , { kind := .submit, aid := 0 }
  , { kind := .verdict, aid := 0 } ]

theorem normal_trace_is_booked_under_asRun :
    (run Policy.asRun (St.init 5) traceNormal).map
      (fun σ' => (σ'.phase, σ'.known, σ'.keys)) = some (.closed, true, [5]) := rfl

/-- The instantaneous form of I3 is false on the operating trace, and only inside
    the write window: two prefixes in, the lease is held and the book does not
    know it yet.  Naming it here keeps the two forms apart — the prefix is what
    `shadowFree` rejects, and it is not a shadow. -/
theorem normal_trace_unbooked_window :
    (run Policy.asRun (St.init 5) (traceNormal.take 2)).map
      (fun σ' => (isHeld σ', σ'.known)) = some (true, false) := rfl

/-- The trace-level form of I3 on the operating trace: no lease is abandoned
    unbooked, `lost` stays false. -/
theorem normal_trace_abandons_no_lease :
    (run Policy.asRun (St.init 5) traceNormal).map (fun σ' => (σ'.lost, σ'.phase)) =
      some (false, .closed) := rfl

/-- A shadow lease that is then dropped is a lease abandoned unbooked: `lost`
    turns true, and this is the state the replay counts. -/
def traceShadowAbandoned : List Ev := traceShadow ++ [{ kind := .drop, aid := 0 }]

theorem abandoned_shadow_lease_is_lost :
    (run Policy.asRun (St.init 5) traceShadowAbandoned).map
      (fun σ' => (σ'.lost, σ'.phase)) = some (true, .dropped) := rfl

/-- Writing the lease at the door keeps the same trace clean. -/
theorem abandoned_shadow_lease_clean_under_recordAtDoor :
    (run Policy.repaired (St.init 5) traceShadowAbandoned).map (fun σ' => σ'.lost) =
      some false := rfl

/-- The write window is the whole of I3: a poller killed between the read and the
    write, and then dropped, is a lost lease … -/
def traceReadWindowAbandoned : List Ev :=
  traceKilledAfterRead ++ [{ kind := .drop, aid := 0 }]

theorem read_window_abandoned_is_lost :
    (run Policy.asRun (St.init 5) traceReadWindowAbandoned).map (fun σ' => σ'.lost) =
      some true := rfl

/-- …and the ordinary write closes it: same kill, one `record` before the drop. -/
theorem read_window_abandoned_clean_after_record :
    (run Policy.asRun (St.init 5)
      (traceKilledAfterRead ++ [{ kind := .record, aid := 0 }, { kind := .drop, aid := 0 }])).map
      (fun σ' => σ'.lost) = some false := rfl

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

/-! ### I4 — the two sides of the ceiling

The measured rule is `r ≤ 7`: r3–r7 are the control hand-ins and r8+ is the
leak.  The boundary is therefore inclusive at 7 and exclusive at 8, and both
sides are checked here rather than argued in prose. -/

def traceRaceSeven : List Ev :=
  [ { kind := .door, aid := 0, key := 3 }
  , { kind := .inspect, aid := 0, race := some 7 }
  , { kind := .submit, aid := 0 } ]

/-- r = 7 is *inside* the policy: the hand-in goes through. -/
theorem race_seven_is_handed_in_under_repaired :
    (run Policy.repaired (St.init 3) traceRaceSeven).map
      (fun σ' => (σ'.phase, σ'.submittedRace, σ'.localAborts)) =
      some (.submitted, some 7, []) := rfl

/-- …and the same trace under the policy that was actually running also goes
    through, so the difference at r = 7 is the policy, not the model. -/
theorem race_seven_is_handed_in_under_asRun :
    (run Policy.asRun (St.init 3) traceRaceSeven).map (fun σ' => σ'.submittedRace) =
      some (some 7) := rfl

def traceRaceEight : List Ev :=
  [ { kind := .door, aid := 0, key := 3 }
  , { kind := .inspect, aid := 0, race := some 8 }
  , { kind := .submit, aid := 0 } ]

/-- r = 8 is the first task outside it: aborted locally, nothing counted. -/
theorem race_eight_is_dropped_under_repaired :
    (run Policy.repaired (St.init 3) traceRaceEight).map
      (fun σ' => (σ'.phase, σ'.localAborts, σ'.hubRefusals)) =
      some (.dropped, [.raceOverPolicy], []) := rfl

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
