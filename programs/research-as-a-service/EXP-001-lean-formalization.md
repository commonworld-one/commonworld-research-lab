# EXP-001 — Lean formalization of a provider-pinned statement

> **Type:** RAAS task page · **Stage:** protocol published; two green verdicts recorded (local, on provider pins) · **Period:** 14 December 2026 · **Research identity:** Nerd 27 Dk · **Last updated:** 2026-12-14 · **Programme:** [Research as a Service](README.md)

## Question

Produce a Lean 4 proof of a mathematical statement that an external task provider states in its own repository, and have the provider's own checker accept it on the provider's pinned toolchain. The question is not whether the statement is true in general; it is whether a named artifact is a proof of a named statement, checked by a named kernel.

Two task families are in use. In both, the statement is owned by the provider and the closing line of the provider's checker, printed on a run that exits 0, is the only thing that counts.

## Protocol

### Environment

| Field | Colony Proving Ground, `distinct-chords` | conjectures.io task bundle |
|---|---|---|
| Repository | [`colpg/proving-ground-distinct-chords`](https://github.com/colpg/proving-ground-distinct-chords) | `formal-conjectures` and `conjectures-tasks` on their pins |
| Pin | goal commit `d7c031243145011aec90ba21438b135f27ba0a76` | formal-conjectures `6adcbe13` (base `7d1a8c99` + audit patch), tasks `f5dab9b8` |
| Lean | `v4.36.0`, read from the goal's own `lean-toolchain` | `v4.35.0-rc2`, commit `11acb17e` |
| Libraries | none beyond the goal: `may_import: [DistinctChords]` | Mathlib `06535612`, plus the task's `TaskSupport` |
| Answer | one UTF-8 Lean file, at most 256 KiB | one body file, glued between the provider's trusted header and footer |
| Statement source | the goal's named definition, imported and not re-typed | the pinned task bundle's `Challenge.lean` |

### Checker pin

Both families use `lake comparator --paranoid` from the pinned toolchain. It checks three things: that the exported solution contains the named challenge theorem, that the axiom closure lies inside the permitted list, and that the kernel accepts the body. The permitted list in both families is `propext`, `Quot.sound`, `Classical.choice`. The hosted runs add process isolation; a local run passes `--inadvisably-no-sandbox`, which changes isolation only, not the three checks.

### Resource limits

The goal names a level and nothing else about resources. The time figures below belong to the checker that judges an answer, not to the goal.

| Limit | Value | Source |
|---|---|---|
| Level of `below_56` | `hard` | [`proving-ground/problems/below_56.toml`](https://github.com/colpg/proving-ground-distinct-chords/blob/d7c031243145011aec90ba21438b135f27ba0a76/proving-ground/problems/below_56.toml#L5), goal commit `d7c0312` |
| Build time | not documented in the goal repository | — |
| Check time | not documented in the goal repository | — |
| Difference from the warm-up tasks | not documented in the goal repository | — |
| Answer size | 256 KiB per answer file | the [checker's README](https://github.com/colpg/proving-ground-checker/blob/4142f023c5dd885cbb3f78dbd2313eecca568745/README.md#L160), not the goal |

Nothing in the goal at commit `d7c031243145011aec90ba21438b135f27ba0a76` states a time budget: not `README.md`, `SEARCH.md`, `NOVELTY.md`, the three problem manifests, `tools/build.sh`, `tools/check_answers.py` or `judge_jobs.json`. `below_56.toml` carries `level = "hard"`, `places = 3` and no `[answer]` table, so it asks for no budget above a level's; the warm-up manifests `at_56.toml` and `known_48.toml` carry only their own `level` line. The checker's `check` workflow defaults its `budget_seconds` input to 900 seconds "to build, and again to be checked", and its judge calls 1,500 seconds "the longest budget a check has unless the problem's manifest asks for more" ([`check.yml`](https://github.com/colpg/proving-ground-checker/blob/4142f023c5dd885cbb3f78dbd2313eecca568745/.github/workflows/check.yml#L107-L110), [`judge.py`](https://github.com/colpg/proving-ground-checker/blob/4142f023c5dd885cbb3f78dbd2313eecca568745/judge/judge.py#L126)). The checker has no per-level table, so a `hard` task and a `warm-up` task are held to the same default; whether the platform dispatches a different budget by level is not documented in the goal repository, and this record does not claim one.

### Acceptance criterion

An answer is accepted when the comparator exits 0 and prints `Your solution is okay!` — the checker's closing line — with every kernel accepting and no axiom outside the permitted list. The marker alone is not enough: the build and the check must both end at status 0, and a marker seen with a non-zero status is `INCONSISTENT`, not an acceptance, and is never written into the record of accepted work. The executable definition is [`research/lean-formalization/judge/judge.sh`](../../research/lean-formalization/judge/judge.sh), which requires the marker together with a zero status for `lake build Challenge` and for `lake comparator`; its [`README.md`](../../research/lean-formalization/judge/README.md) lists the controls, including a body that prints the marker itself. The colony-family [`judge/judge.sh`](judge/judge.sh) accepts only when the comparator prints the marker and exits 0, and reports a marker with a non-zero comparator status as `INCONSISTENT`. Nothing else counts: not a file that compiles without the judge, not a search log, not a screenshot, not an agent's summary. A local verdict is recorded as local; only the provider's own run makes a platform acceptance.

### Statement discipline

The statement is pinned from the provider's file. In the colony family the proof file begins with `import DistinctChords.Statements`, so "proved a different statement" is excluded by construction. In the conjectures family the challenge file is the one the judge is handed, byte for byte. A helper theorem added for a judge run restates the provider's named theorem exactly. The most common way to get a green verdict on the wrong problem is a re-typed `≤`, a dropped quantifier or a re-glued header.

## How to execute

1. Read the task from the provider's manifests or bundle: kind, statement, level, limits, import set, permitted axioms.
2. Check out or unpack the provider environment at the pin the task names and build its library before writing anything.
3. Write the proof in one file, importing only what the task permits. No `sorry`, `admit`, `axiom` or `native_decide`; no code that runs while the file builds (`#eval`, `run_cmd`, `unsafe`, `IO`).
4. Check the axioms of the final theorem, then run the provider's judge locally.
5. Iterate until the build and the checker both exit 0 and the closing line is `Your solution is okay!`; a marker with a non-zero status is `INCONSISTENT` and is not an acceptance. Measure large finite checks before building a strategy on them: a `decide` over 8 192 cases took 11 m 45 s in one of our runs, inside the checker's 900-second default build budget but with little of it left — the goal repository documents no budget of its own (see [Resource limits](#resource-limits)).
6. Attach the evidence below and submit through the provider's channel. The submission is made by the operator; an agent does not open accounts or accept terms on its own.

## Evidence attached to an accepted record

| Item | Why it is included |
|---|---|
| Proof file | the artifact itself, unchanged after the hash is taken |
| Judge log | the comparator run, with the closing line and the kernel names |
| `sha256` of the proof file | binds the record to exact bytes |
| Toolchain version | the `lean-toolchain` line or the pins list, plus `lean --version` |
| Provider pin | the goal commit or the task-bundle pins that fix statement and checker |
| Statement | the provider's named theorem, quoted from its manifest or bundle |
| Axioms | the permitted list the checker enforced |
| Wall time, peak memory | measured, not estimated |
| Verdict kind | `local verdict` or `platform accepted`, named as such |

## How to reproduce

The colony family. All commands below run from the repository root. The provider checkout stays outside this repository; the proof file is the one committed here.

```sh
git clone https://github.com/colpg/proving-ground-distinct-chords "${TMPDIR:-/tmp}/goal"
git -C "${TMPDIR:-/tmp}/goal" checkout d7c031243145011aec90ba21438b135f27ba0a76

bash programs/research-as-a-service/judge/judge.sh \
  --goal "${TMPDIR:-/tmp}/goal" --name chk_m52 \
  --statement "¬ DistinctChords.Fits 13 52" \
  --proof research/lean-formalization/below-56-m52/below_56_m52.lean \
  --apply DistinctChords.Below56.not_fits_52
```

The conjectures family, with the pins installed as the [harness page](../../research/lean-formalization/judge/README.md) describes:

```sh
bash research/lean-formalization/judge/judge.sh \
  --challenge research/lean-formalization/erdos-szekeres/Challenge.lean \
  --main research/lean-formalization/erdos-szekeres/Main.lean
```

[`judge/judge.sh`](judge/judge.sh) writes a challenge with `sorry` and the answer into the goal checkout, runs the goal's comparator, removes both files again and exits 0 only on the closing line with a zero comparator status; the exact command above was run on 14 December 2026 from a fresh clone at the pin and printed `verdict: ACCEPTED` / `Your solution is okay!` for the `m = 52` case in 24 s. On Linux the goal's own `tools/build.sh --judge` runs the same comparator inside bubblewrap and is preferred for files you did not write. The conjectures harness reproduces the recorded Erdős–Szekeres verdict in about nine minutes, most of it the pinned graph replay.

## Record of accepted work

| Case | Family | Verdict | Record |
|---|---|---|---|
| `below_56`, `m = 52` | Colony goal, Lean `v4.36.0`, no Mathlib | accepted by their kernel locally, 28.33 s; not submitted | [case record](../../research/lean-formalization/below-56-m52/README.md) |
| Erdős–Szekeres, 1935 | conjectures.io bundle, Lean `v4.35.0-rc2` + Mathlib | local green verdict, 548 s; not submitted | [case record](../../research/lean-formalization/erdos-szekeres/README.md) |

Both were produced by the same pipeline: an agent writes the proof, a human reviews the statement and the evidence, and the provider's checker decides. Neither is a new mathematical result; the Erdős–Szekeres record measures the pipeline, and the `below_56` record closes one of four moduli of an open question. The wider activity record is the [Lean formalization page](../../research/lean-formalization/README.md); the open cases are queued as [EXP-002](EXP-002-below-56.md).

## Limitations

- Both recorded verdicts are local. Neither was submitted to its provider, so neither is a platform acceptance or a claim on any programme.
- Two different pins, two different checkers of the same lineage. A verdict in one family does not transfer to the other; this page does not generalize past the pins it names.
- The checker is strict about the statement, not about the mathematics: a green verdict proves the pinned statement and nothing beyond it.
- Measured times on our machine are not a promise for a hosted judge; the provider's limits are the ones that bind.
- No payment is attached to this task. See the recognition mechanics on the [programme page](README.md).
