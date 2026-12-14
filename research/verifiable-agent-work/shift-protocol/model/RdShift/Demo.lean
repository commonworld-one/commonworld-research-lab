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

end Rd
open Rd

def Rd.demoMain : IO Unit := do
  IO.println "== I3 shadow lease =="
  showTrace "as run" 5 Policy.asRun traceShadow
  showTrace "repaired (recordAtDoor)" 5 Policy.repaired traceShadow
  showTrace "as run + audit" 5 Policy.asRun (traceShadow ++ [{ kind := .audit, aid := 0 }])
  IO.println ""
  IO.println "== I2 same claim, two hand-ins =="
  showTrace "as run" 7 Policy.asRun traceDupKey
  showTrace "repaired (checkKey)" 7 Policy.repaired traceDupKey
  IO.println ""
  IO.println "== I4 race 9 handed in =="
  showTrace "as run" 3 Policy.asRun traceRaceLeak
  showTrace "repaired (checkRace)" 3 Policy.repaired traceRaceLeak
  showTrace "repaired, no inspect at all" 3 Policy.repaired traceBlindSubmit
  IO.println ""
  IO.println "== I1 expired lease =="
  showTrace "as run, 11 ticks then submit" 11 Policy.asRun traceExpired

#eval Rd.demoMain
