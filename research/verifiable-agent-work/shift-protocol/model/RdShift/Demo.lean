/-
  RdShift/Demo.lean — prints the counterexample traces verbatim, for the report.
  Run with:  lake env lean RdShift/Demo.lean
-/
import RdShift.Model
import RdShift.Invariants
import RdShift.Counterexamples

open Rd

namespace Rd

def showTrace (title : String) (k : ClaimKey) (p : Policy) (es : List Ev) : IO Unit := do
  IO.println s!"--- {title}"
  IO.println s!"events: {repr es}"
  match run p (St.init k) es with
  | none => IO.println "trace: MALFORMED (no such run)"
  | some σ' =>
    IO.println s!"phase={repr σ'.phase} known={σ'.known} isHeld={isHeld σ'} clock={σ'.clock}"
    IO.println s!"submittedRace={repr σ'.submittedRace} keys={repr σ'.keys}"
    IO.println s!"hubRefusals={repr σ'.hubRefusals} localAborts={repr σ'.localAborts}"

def showLost (title : String) (k : ClaimKey) (p : Policy) (es : List Ev) : IO Unit := do
  IO.println s!"--- {title}"
  match run p (St.init k) es with
  | none => IO.println "trace: MALFORMED (no such run)"
  | some σ' =>
    IO.println s!"phase={repr σ'.phase} known={σ'.known} isHeld={isHeld σ'} lost={σ'.lost}"

end Rd
open Rd

def Rd.demoMain : IO Unit := do
  IO.println "== I3 shadow lease =="
  showTrace "as run" 5 Policy.asRun traceShadow
  showTrace "repaired (recordAtDoor)" 5 Policy.repaired traceShadow
  showTrace "as run + audit" 5 Policy.asRun (traceShadow ++ [{ kind := .audit, aid := 0 }])
  showTrace "as run, killed between read and write" 5 Policy.asRun traceKilledAfterRead
  showTrace "as run, killed between read and write, then record" 5 Policy.asRun
    (traceKilledAfterRead ++ [{ kind := .record, aid := 0 }])
  showTrace "as run, normal trace (read, record, hand in)" 5 Policy.asRun traceNormal
  IO.println "== I3 no lease abandoned unbooked (trace level) =="
  showLost "as run, normal trace" 5 Policy.asRun traceNormal
  showLost "as run, shadow lease dropped" 5 Policy.asRun traceShadowAbandoned
  showLost "repaired, shadow lease dropped" 5 Policy.repaired traceShadowAbandoned
  showLost "as run, killed between read and write, then dropped" 5 Policy.asRun
    traceReadWindowAbandoned
  showLost "as run, same with record before the drop" 5 Policy.asRun
    (traceKilledAfterRead ++ [{ kind := .record, aid := 0 }, { kind := .drop, aid := 0 }])
  IO.println ""
  IO.println "== I2 same claim, two hand-ins =="
  showTrace "as run" 7 Policy.asRun traceDupKey
  showTrace "repaired (checkKey)" 7 Policy.repaired traceDupKey
  IO.println ""
  IO.println "== I4 race above the ceiling handed in =="
  showTrace "as run" 3 Policy.asRun traceRaceLeak
  showTrace "repaired (checkRace)" 3 Policy.repaired traceRaceLeak
  showTrace "repaired, no inspect at all" 3 Policy.repaired traceBlindSubmit
  IO.println ""
  IO.println "== I4 the two sides of the ceiling =="
  showTrace "repaired, race 7 (inside)" 3 Policy.repaired traceRaceSeven
  showTrace "repaired, race 8 (outside)" 3 Policy.repaired traceRaceEight
  IO.println ""
  IO.println "== I1 expired lease =="
  showTrace "as run, 11 ticks then submit" 11 Policy.asRun traceExpired

#eval Rd.demoMain
