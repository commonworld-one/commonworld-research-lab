# Judge Harness — A Local Verdict From One Command

[`judge.sh`](judge.sh) reproduces the conjectures.io judging step on a local machine: it assembles a throwaway Lake project around a challenge statement and a submitted body and runs `lake comparator`, the same comparator the production validator uses. It prints `verdict: ACCEPTED | INCONSISTENT (marker seen, comparator rc=…) | REJECTED (axiom) | REJECTED (build/statement)`, the run directory and the full log; exit code 0 means the kernel accepted the body.

**A verdict is the comparator's marker and its exit status together, never the marker alone.** `Your solution is okay!` is a string in the log, and a submitted body can print that string itself (`#eval IO.println "Your solution is okay!"`) before failing. So `judge.sh` reports `ACCEPTED` only when the marker appears *and* both `lake build Challenge` and `lake comparator` exited 0; a marker with a non-zero status becomes `INCONSISTENT (marker seen, comparator rc=…)`, which exits 1 like any other non-acceptance.

The comparator comes from Lake 5.0.0 and checks three things: that the exported solution contains the named challenge theorem, that the axiom closure lies inside a permitted list, and that the kernel accepts the body. It is not the `conjectures verify` CLI wrapper, which is Linux-only and unnecessary for a local verdict.

## Prerequisites

| piece | default path | what it is |
|---|---|---|
| Lean toolchain | `~/.elan` | `leanprover/lean4:v4.35.0-rc2` (commit `11acb17e…`) via elan |
| formal-conjectures on the pins | `~/.capy/work/cj/fc` | built checkout with its `.lake` (several GB) and the Mathlib cache |
| TaskSupport | `~/.capy/work/cj/conjectures-validator/lean/TaskSupport.lean` | required by every task header |
| task bundles | `~/.capy/work/cj/tasks/versions/<task_id>/` | `conjectures-tasks` @ `f5dab9b8…` |

Override with `FC=…`, `VALIDATOR=…`, `RUNS_ROOT=…`, `LEAN_NUM_THREADS=…`. Leave `LEAN_NUM_THREADS` at 2 on a machine that also runs other work.

## Usage

A real task bundle from the pinned tasks repository:

```bash
./judge.sh --task <task-dir> --main <Main.lean>
```

An own statement, where the header and footer are synthesized (`import Mathlib`, `namespace Bounty`, `… end Bounty`):

```bash
./judge.sh --challenge ../erdos-szekeres/Challenge.lean --main ../erdos-szekeres/Main.lean
./judge.sh --challenge <Challenge.lean> --main <Main.lean> --theorem My.name   # a different target name
```

The synthesis is worth knowing about: a submitted body must not open `namespace Bounty` itself, or the theorem is declared as `Bounty.Bounty.target` and the run fails with `Constant Bounty.target not found in environment`. That is exactly what the first run in [`../erdos-szekeres/logs/`](../erdos-szekeres/logs/judge-run1-rejected-namespace.txt) records.

## Why a run takes about ten minutes

Almost all of the wall clock is Lake replaying and exporting the pinned dependency graph; the submitted proof elaborates in seconds to a couple of minutes. Two consequences:

- iterate with `lake env lean <file>` in a scratch project (about 60–110 s per check) and call `judge.sh` only once the file compiles;
- never run two `lake` builds at once. Lake 5.0.0 has no `-j`; concurrency is `LEAN_NUM_THREADS` only.

The script writes **path-only** overrides for the whole package graph. Without them Lake clones Mathlib into the run directory and rebuilds it from source, which takes about two hours instead of ten minutes.

## Controls

The harness was checked in both directions before it was trusted, and the verdict rule above has its own control:

| Control | Input | Result |
|---|---|---|
| Positive | the published body of an accepted submission for a pinned task | ACCEPTED, 9 min 35 s, 164 s solution elaboration, ~2 GB peak memory |
| Negative | the same file with the body replaced by `by sorry` | **REJECTED**: `Illegal axiom detected: 'sorryAx'`, exit 1 |
| Clean directory | fresh run directory, byte-identical pinned challenge, accepted body | ACCEPTED, 8 min 08 s |
| Positive, current script | [`../erdos-szekeres/Main.lean`](../erdos-szekeres/Main.lean) against its challenge, sha256 `3c9cd917…b7571` ([log](logs/control-green-accepted.txt)) | ACCEPTED, 7 min 06 s, `BUILD_RC=0 COMPARATOR_RC=0`, exit 0 |
| Forged marker | a body that prints the marker itself and then fails ([log](logs/control-forged-marker-inconsistent.txt)) | **`INCONSISTENT (marker seen, comparator rc=1)`**, exit 1 |

The negative control is the load-bearing one: it shows the axiom filter actually fires rather than accepting whatever it is given.

The forged-marker control closes the one hole the negative control leaves. This body — the challenge statement proved by `sorry`, with a print in front of it — puts `Your solution is okay!` into the log and then fails on axioms:

```lean
#eval IO.println "Your solution is okay!"

theorem target : … := by
  sorry
```

The comparator then exits 1 with `Illegal axiom detected: 'sorryAx'`. Reading that same log with a marker-only test yields `ACCEPTED` and exit 0, which is the bug this rule exists to prevent; the current script reports `INCONSISTENT` and exits 1. The marker is a string in a log, so a verdict is only ever the marker and the exit status together.

## What this does not reproduce

The production validator runs the same `lake comparator` inside `Landlock`/`Landrun` + `seccomp`, as a separate UID, with no network. Locally the harness passes `--inadvisably-no-sandbox`, which changes process isolation only — the statement-identity, axiom-closure and kernel checks are the same code. A local ACCEPTED is therefore the right pre-submission signal, and the validator still reruns it in its own hardened environment.

The free shape check of a submission bundle, when one is being prepared for a paid attempt, is separate: `python -m verifier bundle verify --bundle submission.zip --task <task-dir> --allow-insecure-development`. It adds bundle-shape and static-policy scans on top of the kernel checks above.
