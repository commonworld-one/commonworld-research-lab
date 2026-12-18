# The case corpus

The [generated index](index.json) is the source of truth for the case list and counts. Each
case records the statement, artifact, log, verdict kind and how to verify the evidence. Run
`bash tools/case.sh list` from the repository root for a readable list.

| Verdict kind | What the record establishes | Example |
| --- | --- | --- |
| `external_accepted` | An external provider issued the verdict; the corpus verifies the archived response, not a new verdict. | [Colony’s `known_48`](colony-known-48/) |
| `independent_local_checker` | A pinned checker issued a local verdict. This does not imply a hosted acceptance or an independent operator. | [Why 52 is impossible](colony-below-56-m52/README.md) |
| `negative_control` | A deliberately invalid case has a recorded rejection or refusal. On replay, the exit code and diagnostic must match. | [Missing proof control](control-sorry/) |

## Reproduce a case

Run from the repository root:

```bash
bash tools/case.sh check <id> --no-replay  # verify the archived evidence only
bash tools/case.sh check <id> --replay     # also rerun the checker where supported
```

Archive checks validate hashes, artifact size and line count, the stored verdict line and the
declared text scan. Attestations also validate the archived provider response and do not replay,
even when `--replay` is requested. Read the output to distinguish a replay from a successful
archive check. Without either flag, core and goal cases replay by default; conjectures cases
replay only when the configured checkout has been built.

`bash tools/verify-cases.sh` also validates the schema and compares the committed index with a
freshly generated index. The [CI corpus job](../.github/workflows/ci.yml) runs the `--ci` mode:
it checks every archive and replays the core cases flagged for CI. The separate
[adversarial gate](../tools/verify-adversarial.sh) replays its four recorded controls, including
the one that requires the upstream goal. These sets overlap. A green build does not mean all
case proofs were rerun: the local positive results are checked as archived evidence in CI.

### Prerequisites

| Case kind | What replay needs |
| --- | --- |
| `core` | The Lean toolchain named in the record, available through elan. |
| `conjectures` | The pinned Lean toolchain and a built formal-conjectures checkout on the record’s pins; set `FC` to that checkout. |
| `goal` | The pinned Lean toolchain, Git and `rsync`. The harness fetches the goal and checks out the recorded commit. |
| `attestation` | No Lean toolchain. The provider response is archived in the case directory. |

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
