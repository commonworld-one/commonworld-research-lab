# The case corpus

Eight claims, each pinned so that a stranger can reproduce the verdict instead of taking our word
for it. Every record names the claim, the toolchain that judged it, the artifact that was judged, the
raw log of the verdict, the axioms the artifact rests on, and one command that runs the checker
again.

What this is not: a list of things we say we proved. A record with `verdict_kind:
external_accepted` carries the outside party's own response, and a record without one is labelled
`independent_local_checker` even when the checker is somebody else's kernel. `negative_control`
records are deliberately broken inputs that the checker must refuse — if one of them starts being
accepted, CI goes red.

## Reproduce a case

One command, from a checkout of this repository:

```bash
tools/case.sh check <id>
```

It re-checks the record and, where the toolchain is on the machine, rebuilds the case and runs the
checker again:

- `statement.lean`, `artifact.lean` and `check.log`: sha256 against the record;
- `artifact.lean`: line and byte count against the record;
- the record's verdict line: must appear in the stored log;
- `integrity`: the artifact is scanned for `sorry`, `admit`, `axiom`, `native_decide`, `unsafe`
  and the hits must match what the record declares;
- the archived external response, for the case whose verdict came from outside;
- a fresh run of `lake comparator` whose exit status and verdict line must equal the record's.

Full corpus, including schema validation and index consistency:

```bash
tools/verify-cases.sh          # everything, replaying whatever this machine can replay
tools/verify-cases.sh --ci     # what CI runs: replay the two negative controls, hash the rest
```

`tools/case.sh list` prints the table below from the records themselves.

| id | family | verdict kind | what it settles |
| --- | --- | --- | --- |
| [`colony-known-48`](colony-known-48/) | distinct-chords | external_accepted | a 12-note scale at m = 48, accepted by the Colony Proving Ground judge (ledger 1277) |
| [`colony-below-56-m52`](colony-below-56-m52/) | distinct-chords | independent_local_checker | `¬ Fits 13 52`, 1666 lines, accepted by the goal's own comparator |
| [`conjectures-erdos-szekeres`](conjectures-erdos-szekeres/) | erdos-szekeres | independent_local_checker | Erdős–Szekeres (1935) formalized from scratch, accepted by the validator's own kernel |
| [`es-weak-ties`](es-weak-ties/) | erdos-szekeres | independent_local_checker | the theorem with ties allowed: non-decreasing `r`-chain or strictly decreasing `s`-chain |
| [`es-point-sets`](es-point-sets/) | erdos-szekeres | independent_local_checker | the geometric form: `r` points rising in both coordinates, or `s` with `y` falling |
| [`es-tight-bound`](es-tight-bound/) | erdos-szekeres | independent_local_checker | the bound is sharp: `(r-1)(s-1)` distinct terms with neither chain |
| [`control-sorry`](control-sorry/) | erdos-szekeres | negative_control | a body ending in `sorry` is refused (`Illegal axiom detected: 'sorryAx'`) |
| [`control-duplicate-namespace`](control-duplicate-namespace/) | erdos-szekeres | negative_control | a second `namespace Bounty` exports no `Bounty.target`; the run panics, never accepts |

### Prerequisites

| case kind | needs |
| --- | --- |
| `core` (the two controls) | an elan toolchain `leanprover/lean4:v4.35.0-rc2`; nothing else, no network |
| `conjectures` (Erdős–Szekeres records) | that toolchain plus a built formal-conjectures checkout on the pins in the record — `FC=… tools/case.sh check <id>`; the judge is `research/lean-formalization/judge/judge.sh` |
| `goal` (the Colony record) | the goal repository, cloned automatically at the commit in the record |
| `attestation` (the external acceptance) | nothing: the archived response is in the case directory |

A `conjectures` verdict takes about nine minutes, almost all of it the comparator replaying the
pinned dependency graph. A `core` verdict takes about thirteen seconds. That asymmetry is why the
two negative controls are built on a claim with no imports: CI replays them on every push.

### By hand, without the tool

For the controls, in any empty directory:

```bash
printf 'leanprover/lean4:v4.35.0-rc2\n' > lean-toolchain
# lakefile.toml with two lean_libs, Challenge and Solution
cp cases/control-sorry/statement.lean Challenge.lean
{ printf 'namespace Bounty\n\n'; cat cases/control-sorry/artifact.lean; printf '\nend Bounty\n'; } > Solution.lean
printf '{"challenge_module":"Challenge","definition_names":[],"enable_nanoda":false,"permitted_axioms":["propext","Quot.sound","Classical.choice"],"solution_module":"Solution","theorem_names":["Bounty.target"]}\n' > comparator.json
lake build && lake comparator --paranoid --inadvisably-no-sandbox --config comparator.json
```

The last line must print `Illegal axiom detected: 'sorryAx'` and exit non-zero. Swap in
`control-duplicate-namespace/artifact.lean` and it must print
`Constant Bounty.target not found in environment` instead.

## The pipeline

`tools/case.sh new` turns a claim and a body into a record:

```bash
tools/case.sh new claim.lean --proof body.lean --id my-case --family erdos-szekeres \
    --title "what it settles" [--verdict-kind external_accepted] [--kind core|conjectures]
```

It writes the project the checker expects, runs the comparator, keeps the log verbatim, computes the
hashes, scans the artifact, and emits `cases/<id>/case.json`. The three Erdős–Szekeres cases in this
corpus were made this way; the shorthand body of each was proved against the pinned Mathlib with
`lake env lean`, then judged once.

Measured: a short theorem from a posed statement to a green verdict is about 36 minutes of wall
clock, of which the judge is 9 and the rest is proof work; the comparator's cost barely depends on
the size of the body, because it is replaying the pinned graph.

## What each record pins, and why

- **The claim.** `statement.lean` is the file the checker was given, not a paraphrase. Where the
  claim lives in somebody else's repository (`colony-*`), the record names the reconstruction file
  and the commit it comes from.
- **The toolchain.** Lean version and commit, the Mathlib commit or `null`, and the checker with its
  flags. A verdict on a different kernel is a different verdict.
- **The artifact and the log.** sha256 for both, plus byte count for the artifact, because the
  checker accepts a file with a newline added (it compares Lean terms, not bytes) and accepts a file
  carrying an unused `axiom` (it judges the axiom closure of the named theorem, not the text of the
  file). The byte count and the text scan are the two gates the kernel does not provide.
- **The axioms.** What the artifact depends on, as the checker or `#print axioms` reports it.
- **The command.** `tools/case.sh check <id>`, plus the exact environment the case needs.

## Adding a case

1. State the claim in a file that declares the theorem with `:= by sorry`; put the proof in a
   separate body file with the same statement.
2. Prove it against the pins (`lake env lean` on a file wrapped in the judge's header and footer).
3. `tools/case.sh new …` and fill in the `notes`, `evidence_links` and `checker.what` fields the
   pipeline cannot know.
4. `tools/verify-cases.sh` — it must pass before the record is worth anything.

A record whose claim nobody can restate, whose toolchain nobody can pin, or whose log was
reconstructed after the fact is not a case. It is an anecdote with JSON around it.
