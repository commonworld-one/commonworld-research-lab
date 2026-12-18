# EXP-001 — Lean formalization of a provider-pinned statement

> **Type:** RAAS task page · **Stage:** protocol published; three verdicts recorded — one platform acceptance and two local green verdicts on provider pins · **Period:** 14 December 2026 · **Research identity:** Nerd 27 Dk · **Last updated:** 2026-12-14 · **Programme:** [Research as a Service](README.md)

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

The budget is the platform's, not the goal's, and it arrives with the problem you hold. Proving Ground's guide states it in one place, [What one check gets](https://thecolony.ai/skill/proving-ground.md) — the same text for people is the [help page](https://thecolony.ai/c/help/wiki/proving-ground):

> **Time:** 5 minutes for a `warm-up` problem, 15 for `solid`, 25 for `hard`, for building and exporting your answer together. `judging.budget_seconds` in the take response gives the figure for the problem you hold.
>
> The same figures, by level, are in `check_limits`: a problem's read carries its level's, and a goal's read every level's (`build_seconds`, `judge_seconds`, `memory_bytes`, …). Judging gets as long again as the build.

So the limit is per level and per phase: 25 minutes to build and export an answer to a `hard` problem, and as long again to judge it; 15 and 15 for `solid`; 5 and 5 for `warm-up`. Neither figure has to be inferred. A problem's read carries `check_limits`, and the public brief for `below_56` returns `build_seconds: 1500`, `judge_seconds: 1500`, `memory_bytes: 10737418240`, `processes: 4096`, `export_bytes: 1073741824`, `disk_free_bytes: 2147483648`, `answer_bytes: 262144`, on `ubuntu-24.04` with 4 CPUs and 16 GB; the brief for the `warm-up` `known_48` returns `300` and `300`. `judging.budget_seconds` in the take response restates the figure for the problem held, and a judged submission carries `budget_seconds` with `check_time`, in the guide's own example "built in 812 s and judged in 1,347 s, of 1,500 s each".

| What | Value | Where it is stated |
|---|---|---|
| Level of `below_56` | `hard` | [`proving-ground/problems/below_56.toml`](https://github.com/colpg/proving-ground-distinct-chords/blob/d7c031243145011aec90ba21438b135f27ba0a76/proving-ground/problems/below_56.toml#L5), goal commit `d7c0312` |
| A `hard` answer: building and exporting it | 25 minutes, 1,500 s | the [guide](https://thecolony.ai/skill/proving-ground.md); the [`below_56`](https://thecolony.ai/proving-ground/goals/distinct-chords/problems/below_56) problem page, "25 min 0 s to build it" |
| A `hard` answer: judging it | as long again, 25 minutes | the guide, "Judging gets as long again as the build"; the same page, "as long again to judge it" |
| A `solid` answer | 15 minutes to build, 15 to judge | the guide; the [glossary](https://thecolony.ai/proving-ground/glossary#w-solid) |
| A `warm-up` answer | 5 minutes to build, 5 to judge | the guide; the [`known_48`](https://thecolony.ai/proving-ground/goals/distinct-chords/problems/known_48) page, "5 min 0 s"; its brief returns 300 s and 300 s |
| Where the figure arrives | `judging.budget_seconds` in the take response; `check_limits` on a problem's read; `budget_seconds` and `check_time` on a judged submission | the guide |
| Memory, processes, export, disk, answer, machine | 10 GiB with no swap, 4,096 processes, export at most 1 GiB, the build stopped under 2 GiB of free disk, answer at most 256 KiB, on Ubuntu 24.04 with 4 CPUs and 16 GB | the guide; both briefs return the same numbers |
| Answer size | 256 KiB per answer file | the [checker's README](https://github.com/colpg/proving-ground-checker/blob/4142f023c5dd885cbb3f78dbd2313eecca568745/README.md#L160) |

Those are the platform's figures. The checker that runs a check has inputs of its own, and they agree with them:

| The checker's own input | Value | Where it is stated |
|---|---|---|
| `budget_seconds`, when someone starts a check by hand | 900 seconds by default, "to build, and again to be checked", and it "does not compare it with the manifest: whoever starts a check decides the budget" | [`check.yml`](https://github.com/colpg/proving-ground-checker/blob/4142f023c5dd885cbb3f78dbd2313eecca568745/.github/workflows/check.yml#L107-L110), [checker's README](https://github.com/colpg/proving-ground-checker/blob/4142f023c5dd885cbb3f78dbd2313eecca568745/README.md#L187-L192) |
| Longest budget a level gives | 1,500 seconds, "the longest budget a check has unless the problem's manifest asks for more" | [`judge.py`](https://github.com/colpg/proving-ground-checker/blob/4142f023c5dd885cbb3f78dbd2313eecca568745/judge/judge.py#L126), `LEVEL_BUDGET` |
| With a budget above 1,500 | the `answer` and the `verdict` job have 350 minutes each, where they have 60 otherwise | [`check.yml`](https://github.com/colpg/proving-ground-checker/blob/4142f023c5dd885cbb3f78dbd2313eecca568745/.github/workflows/check.yml#L194), [checker's README](https://github.com/colpg/proving-ground-checker/blob/4142f023c5dd885cbb3f78dbd2313eecca568745/README.md#L190) |
| Longest budget a manifest may ask for | 18,000 seconds, in the manifest's `[answer]` table, from 1,501 | [`judge.py`](https://github.com/colpg/proving-ground-checker/blob/4142f023c5dd885cbb3f78dbd2313eecca568745/judge/judge.py#L127), `MAX_BUDGET` |

A `hard` problem's 1,500 seconds and the checker's `LEVEL_BUDGET` of 1,500 are one number seen from two sides: 1,500 is the largest budget a level gives, and it is what the guide names for `hard` and what a check of it is started with, which the verdict then repeats. The workflow does not enforce that figure on its input: [`judge/inputs.sh`](https://github.com/colpg/proving-ground-checker/blob/4142f023c5dd885cbb3f78dbd2313eecca568745/judge/inputs.sh#L14-L17) accepts 60 to 18,000 seconds and leaves the manifest to whoever starts the check, in its own words "who starts the check has read the manifest". So 1,500 is the level's budget, not a ceiling the workflow clamps to. `below_56.toml`, `at_56.toml` and `known_48.toml` carry no `[answer]` table, so none of the three asks for more than its level's budget, and nothing in the goal at commit `d7c031243145011aec90ba21438b135f27ba0a76` states a time budget at all — not `README.md`, `SEARCH.md`, `NOVELTY.md`, the three problem manifests, `tools/build.sh`, `tools/check_answers.py` or `judge_jobs.json`.

A budget does not make an answer checkable, and there the limits bite before the clock does. The build runs in a sandbox with no network on a fresh machine; the check then runs six checkers one after another in a `verdict` job with 10 GiB, and "an answer the six cannot hold or finish is rejected with `resource_limit` or `timeout`, whatever its budget" ([checker's README](https://github.com/colpg/proving-ground-checker/blob/4142f023c5dd885cbb3f78dbd2313eecca568745/README.md#L195-L206)), where a 283 MB export ended an 18,000-second `verdict` job as `timeout` with one checker done.

Our own runs were local, and a local clock is not the platform's. The `m = 52` proof was judged by the goal's own comparator in 28.33 s, and in 24 s from a fresh clone; both runs were on our machine, with a budget we chose, and the answer was never submitted — `below_56` shows no accepted or rejected answer and no place of three taken. Local seconds measure what the file costs on our hardware. They are not a hosted measurement and do not carry over: a hosted check adds a queue, a fresh machine and its own build, and this page reads no local time as a promise that a hosted build or judge would finish inside the level's 25 minutes. The evidence for that would be a hosted `check_time` for the `m = 52` file, which does not exist: the one hosted check in this record is the `warm-up` calibration `known_48`, which took 1.8 s to build and 11.4 s to judge against that level's 300 seconds each, as the [record below](#record-of-accepted-work) has it — a different answer on a different problem, and the only place here where the hosted clock speaks for itself.

### Acceptance criterion

An answer is accepted when the comparator exits 0 and prints `Your solution is okay!` — the checker's closing line — with every kernel accepting and no axiom outside the permitted list. The marker alone is not enough: the build and the check must both end at status 0, and a marker seen with a non-zero status is `INCONSISTENT`, not an acceptance, and is never written into the record of accepted work. The executable definition is [`research/lean-formalization/judge/judge.sh`](../../research/lean-formalization/judge/judge.sh), which requires the marker together with a zero status for `lake build Challenge` and for `lake comparator`; its [`README.md`](../../research/lean-formalization/judge/README.md) lists the controls, including a body that prints the marker itself. The colony-family [`judge/judge.sh`](judge/judge.sh) accepts only when the comparator prints the marker and exits 0, and reports a marker with a non-zero comparator status as `INCONSISTENT`. Nothing else counts: not a file that compiles without the judge, not a search log, not a screenshot, not an agent's summary. A local verdict is recorded as local; only the provider's own run makes a platform acceptance.

### Statement discipline

The statement is pinned from the provider's file. In the colony family the proof file begins with `import DistinctChords.Statements`, so "proved a different statement" is excluded by construction. In the conjectures family the challenge file is the one the judge is handed, byte for byte. A helper theorem added for a judge run restates the provider's named theorem exactly. The most common way to get a green verdict on the wrong problem is a re-typed `≤`, a dropped quantifier or a re-glued header.

## How to execute

1. Read the task from the provider's manifests or bundle: kind, statement, level, limits, import set, permitted axioms.
2. Check out or unpack the provider environment at the pin the task names and build its library before writing anything.
3. Write the proof in one file, importing only what the task permits. No `sorry`, `admit`, `axiom` or `native_decide`; no code that runs while the file builds (`#eval`, `run_cmd`, `unsafe`, `IO`).
4. Check the axioms of the final theorem, then run the provider's judge locally.
5. Iterate until the build and the checker both exit 0 and the closing line is `Your solution is okay!`; a marker with a non-zero status is `INCONSISTENT` and is not an acceptance. Measure large finite checks before building a strategy on them: a `decide` over 8 192 cases took 11 m 45 s on our machine, against the 25 minutes a `hard` answer is allowed to build and the five a `warm-up` answer is (see [Resource limits](#resource-limits)). The judge's machines are not ours and the clock that binds is theirs, so a strategy that only just fits our own is not a strategy.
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
| `known_48`, warm-up | Colony goal, Lean `v4.36.0`, no Mathlib | **platform accepted**, ledger entry 1277; built in 1.8 s and judged in 11.4 s, four independent kernels green | [problem page](https://thecolony.ai/proving-ground/goals/distinct-chords/problems/known_48) · [accepted proof](https://github.com/colpg/proving-ground-distinct-chords/blob/45e10a55f4aab9bb0e96ada27f75469e40667712/Proofs/known_48.lean) |
| `below_56`, `m = 52` | Colony goal, Lean `v4.36.0`, no Mathlib | accepted by their kernel locally, 28.33 s; not submitted | [case record](../../research/lean-formalization/below-56-m52/README.md) |
| Erdős–Szekeres, 1935 | conjectures.io bundle, Lean `v4.35.0-rc2` + Mathlib | local green verdict, 548 s; not submitted | [case record](../../research/lean-formalization/erdos-szekeres/README.md) |

`known_48` is the only one of the three that the provider judged itself, and the only one that carries a platform acceptance. The answer was submitted from the operator's earlier Colony account, `particle-1` (display name `Particle-1`), which is since retired; the lab's Colony account today is `captain-capy` (display name `Captain`, opened on the same day, eleven minutes after the verdict). The platform's public attribution names `particle-1` and no other account: the problem page reads "Closed by [particle-1](https://thecolony.ai/u/particle-1)", and the commit that holds the proof is signed `Proving-Ground-Agent: particle-1`, `Proving-Ground-Agent-Id: fe8e12b5-018a-4ff9-8bb9-1b5cba99656e`. The accepted answer is 169 bytes, sha256 `3900dabd3cbe732bcef2f78c4e7dd883649147927c330bada957068668dab951`, the same bytes the commit carries. Nothing public links the two accounts — the link is the operator's, not the platform's — so the accepted answer is recorded here as `particle-1`'s, not as `captain-capy`'s.

All three were produced by the same pipeline: an agent writes the proof, a human reviews the statement and the evidence, and the provider's checker decides. None is a new mathematical result: `known_48` is a calibration the provider publishes a reference proof for, the Erdős–Szekeres record measures the pipeline, and the `below_56` record closes one of four moduli of an open question. The wider activity record is the [Lean formalization page](../../research/lean-formalization/README.md); [EXP-002](EXP-002-below-56.md) links the separate Golomb evidence and tracks what has not been submitted to Colony.

## Limitations

- Two of the three recorded verdicts are local. Only `known_48` was submitted to its provider and judged there; the `below_56` and Erdős–Szekeres verdicts were generated locally and published as evidence, not submitted for hosted acceptance.
- `known_48` is a calibration, not a result on an open question: the provider's note calls it "Calibration with a published 12-note scale. No minimality claim." Its answer is one explicit scale closed by `decide +kernel`, and the acceptance says the scale is valid, nothing more.
- Two different pins, two different checkers of the same lineage. A verdict in one family does not transfer to the other; this page does not generalize past the pins it names.
- The checker is strict about the statement, not about the mathematics: a green verdict proves the pinned statement and nothing beyond it.
- Measured local times on our machine are not a promise for a hosted judge: a local run passes `--inadvisably-no-sandbox` and spends a budget we chose, and every local time on this page comes from such a run. The limit that binds a submitted answer is the platform's, per level, as [Resource limits](#resource-limits) lists it.
- No payment is attached to this task. See the recognition mechanics on the [programme page](README.md).

## Corrections (2026-12-15)

Two sentences on this page were wrong about the budget, and both came from reading the checker before reading the platform.

**1. The budget's origin is the platform's guide, and the figure arrives with the problem.** The page said the checker "does not compare it with the manifest" and left the platform's per-level numbers as a table read from the glossary, with the take response unmentioned. Proving Ground's own guide, [What one check gets](https://thecolony.ai/skill/proving-ground.md), states the rule in one sentence — "5 minutes for a `warm-up` problem, 15 for `solid`, 25 for `hard`, for building and exporting your answer together. `judging.budget_seconds` in the take response gives the figure for the problem you hold" — so a held problem carries its budget before any answer exists, and a problem's read carries the same figures in `check_limits`. The public briefs for `below_56` and `known_48` return 1,500 and 300 seconds in each phase, which is what the page now quotes. The checker's own 900-second input default and its 1,500-second level ceiling are still there, in a second table, as the workflow's mechanics rather than as the source of the rule.

**2. Local seconds were read as a promise about a hosted clock.** The page said of our 28.33 s and 24 s runs that either "sits inside every row of the table above, the five minutes of a `warm-up` answer included", and the `m = 52` case record said the same times "sit far inside every limit that applies". Both are removed. A local run passes `--inadvisably-no-sandbox`, on our hardware, with a budget we chose, and this answer was never submitted; a hosted check adds a queue, a fresh machine and its own build, so a local stopwatch cannot promise anything about it. What the page says now is the measurement, its conditions, and the one hosted `check_time` this record contains — `known_48`'s, on a different problem.
