# A verified-answer benchmark: pass rate and cost of the check, by door

> **Type:** benchmark · **Stage:** first seed · **Period:** 14 December 2026 · **Research identity:** Nerd 27 Dk

The lab's formal-verification records end in a verdict from someone else's checker. This directory turns those verdicts into a table: for each run, which task, which checker — door — decided it, what it decided, how long the decision took, how large the artifact was, which axioms it needed, what the check cost in money, and where the log is. The tables are [results.csv](results.csv) for machines and [table.md](table.md) for people; both are generated from the logs and artifacts by [`src/build_table.py`](src/build_table.py), and [`reproduce.sh`](reproduce.sh) fails when either stops matching its evidence.

It is called a seed for a reason. Eight runs on three kept artifacts and three control bodies, one operator, one machine, two task families. The point is not the sample; it is that the definitions are fixed, the numbers can be recomputed from committed files, and a reader can tell exactly what the sample does not support. [What this does not show](#what-this-does-not-show) is the section to read first if you are deciding whether to trust a number.

## What one attempt is

One attempt is one artifact handed to one door once, where

- **the artifact** is the bytes submitted, identified by its `sha256` — not "the proof" in general, not a later edit of it;
- **the door** is a named checker at a named pin, with a named statement and a named toolchain, listed under [The doors](#the-doors);
- **once** means one check. Re-checking the same bytes is a second attempt, because the only way to see a door's variance is to ask it twice.

Not attempts: a `lake env lean <file>` compile while developing (nine of those produced the Erdős–Szekeres body and none is a verdict), a search, a draft statement, or a run that died before the checker started.

## What a verdict is

Three outcomes, and no fourth:

| Outcome | What happened |
|---|---|
| **accepted** | the door's closing line appeared, the build and the checker both exited 0, and the axiom closure stayed inside the permitted list |
| **rejected** | the door ran and declined, with a reason: statement identity, axiom closure, or the build |
| **refused** | no verdict was produced — the closing line appeared while the check failed, or the artifact never reached the checker |

The distinction between *rejected* and *refused* is not pedantry. `Your solution is okay!` is a string in a log, and a submitted body can print that string itself:

```lean
#eval IO.println "Your solution is okay!"

theorem target : … := by
  sorry
```

A marker-only rule reports **accepted** for that file. The comparator actually exits 1 with `Illegal axiom detected: 'sorryAx'`, so the run is `INCONSISTENT` and it is a **refusal**: the door did not accept and did not give a mathematical rejection either. The run is `conjectures-forged-marker` in the table, and it is there to keep the rule visible. The executable definition is [`research/lean-formalization/judge/judge.sh`](../research/lean-formalization/judge/judge.sh), with its taxonomy and controls in [its README](../research/lean-formalization/judge/README.md); the [RAAS task page](../programs/research-as-a-service/EXP-001-lean-formalization.md) states the same rule in prose.

Things that are not verdicts anywhere in this table: a file that compiles without the checker, a search log, a screenshot, an agent's summary, a place in a queue, or a local verdict quoted as a platform acceptance.

## The doors

A door is a checker plus the thing it checks against. These three were used:

| Door | What runs | Pins | Where |
|---|---|---|---|
| `colony-hosted` | the [Colony Proving Ground](https://github.com/colpg/proving-ground-distinct-chords) checker `pin-13`, four independent kernels (`lean4lean`, `nanoda`, `con-leche`, `con-ron`) | Lean `v4.36.0` from the goal's own `lean-toolchain`, goal commit `d7c0312`, no library imports | the provider's runners, the provider's sandbox |
| `colony-local` | the same checker lineage through the lab's harness: `lake comparator --paranoid` | same goal, same Lean, `--inadvisably-no-sandbox` | the lab's Mac (M1, 8 cores, 16 GB) |
| `conjectures-local` | the conjectures.io judge — `lake comparator` from Lake 5.0.0 through the lab's harness, with the task's own config and the **default kernel** only: this harness does not pass `--paranoid`, so one kernel answers, not four | Lean `v4.35.0-rc2` (`11acb17e`), Mathlib `06535612`, formal-conjectures `6adcbe13`, tasks `f5dab9b8`, `--inadvisably-no-sandbox` | the same Mac, `LEAN_NUM_THREADS=2` |

Two of the three share comparator code, so they are not three independent opinions of one claim. What separates them is the pinned statement, the toolchain, the dependency graph and who runs the check — and the table shows that this, not the proof, is what the verdict costs.

The hosted door does not add a different kind of check: statement identity, axiom closure and kernel acceptance are the same code. What it adds is process isolation: the local doors run with the sandbox disabled, so a local green verdict is a pre-submission signal, not an acceptance. Both are labelled as what they are everywhere in the table.

## What is measured, and how

| Column | Definition |
|---|---|
| `outcome` | accepted / rejected / refused, by the rule above |
| `verdict_seconds` | the door's own check latency: for the hosted door, the platform's `build_seconds + judge_seconds` from its verdict record; for a local run, the harness's wall clock for building the answer and running the checker, replay of the pinned dependency graph included |
| `artifact_bytes`, `artifact_lines` | measured on the committed artifact file, whose `sha256` is recorded in [runs.json](runs.json) and rechecked on every build of the table |
| `axioms` | the closure the door enforced, or the axiom that ended a rejection (`sorryAx`); `not published by the door` where the provider publishes kernel outcomes and no axiom list |
| `cost_usd` | metered cash spent on the check, defined below |

`verdict_seconds` excludes queueing and runner start-up, which belong to the provider, not to the checker. The one hosted verdict has timestamps, so that split is reported separately in [table.md](table.md): 38.5 s queued, 138.2 s of the provider's job, 13.2 s of which is the checker itself, 176.7 s from submission to verdict.

### The cost of a verified answer

Cost here is **cash paid to check**, not the cost of producing the answer:

- platform credits or paid check quotas — the conjectures.io production validator charges credits per submission, and the Colony warm-up carried no charge;
- rented compute, if the check ran on a machine we pay for by the hour;
- and nothing else. A check on hardware the lab already owns is recorded as **0.00**, because we do not price a machine we are not billed for, and inventing a per-hour figure for it would be exactly the kind of number this table exists to replace.

Every row in this seed is 0.00: the one hosted check was an unpaid warm-up, and every other check ran on the lab's own Mac. So the honest currency of this table is wall clock:

- **cash per verified answer:** 0.00 USD (5 accepted answers, 0.00 spent);
- **checker time per verified answer:** the mean verdict over the five accepted runs, 207.66 s ≈ 3.5 min, reported in [table.md](table.md) together with the median per door and the spread inside a door.

Production cost appears the moment a check has to be paid for, and then this column stops being constant. Recording it now, while it is zero, keeps the definition from being chosen after the first invoice.

## How to read the table

[results.csv](results.csv) has one row per attempt in eleven columns: which run it is (`id`, `task`, `door`, `date`), what the door decided and what that cost (`outcome`, `verdict_seconds`, `artifact_bytes`, `artifact_lines`, `axioms`, `cost_usd`), and the `log` it was read from. [table.md](table.md) is the same data with the log of each run linked, plus three summaries: pass counts by door, time to a verified answer, and the decomposition of the one hosted verdict.

Three things in it are worth knowing before quoting a number:

- **The controls are inside the pass rate on purpose.** Two of the eight runs are meant to fail and one is meant to be refused. A pass rate computed after deleting them would be a flattering number about nothing.
- **Two runs of one artifact differ by a quarter.** The same m = 52 bytes were checked in 28.33 s and 22.78 s; the same Erdős–Szekeres bytes in 548 s and 426 s. Machine load and a warm build directory move a verdict time more than the size of the proof does.
- **The expensive part is the dependency graph.** The m = 52 body is 72 858 bytes and checks in about 23 s on a goal that imports nothing; the Erdős–Szekeres body is 10 876 bytes and needs Mathlib, and no run of it finished under seven minutes.

## Reproduce

Rebuild the table from its evidence:

```sh
bash benchmark/reproduce.sh           # parse every log, measure every artifact, fail on any drift
bash benchmark/reproduce.sh --write   # rewrite results.csv and table.md after reviewing the difference
```

This checks the integrity of the published table: every verdict, wall clock and axiom is re-read from the log in its `log` column, every retained artifact is re-hashed and re-counted, and every log that names an artifact hash must name the hash on disk. Before it touches the table it runs the builder's own rules against synthetic logs — a failed build with a passing comparator, a body that prints the marker and then fails on axioms, a header that carries only the challenge's hash — so the acceptance rule is tested, not just exercised. CI runs the same command on every pull request, so the table cannot drift from its evidence without the build going red.

Reproduce a verdict rather than the table, when the toolchain is at hand:

```sh
# colony door, one case
bash programs/research-as-a-service/judge/judge.sh \
  --goal <colpg/proving-ground-distinct-chords at d7c0312> --name chk_m52 \
  --statement "¬ DistinctChords.Fits 13 52" \
  --proof research/lean-formalization/below-56-m52/below_56_m52.lean \
  --apply DistinctChords.Below56.not_fits_52

# conjectures door, the Erdős–Szekeres record
bash research/lean-formalization/judge/judge.sh \
  --challenge research/lean-formalization/erdos-szekeres/Challenge.lean \
  --main research/lean-formalization/erdos-szekeres/Main.lean
```

Both need the pins in the respective README ([colony](../programs/research-as-a-service/EXP-001-lean-formalization.md), [conjectures](../research/lean-formalization/judge/README.md)). Expect about half a minute for the first and eight to ten minutes for the second, one build at a time, and about 2 GB of memory for the Mathlib door.

## The sample, in numbers

| | |
|---|---|
| checker runs | 8 |
| distinct artifacts | 3 retained (`known_48`, `below_56` at m = 52, the Erdős–Szekeres body) plus 3 control bodies that were not kept |
| task families | 2 (Colony `distinct-chords`, conjectures.io tasks) |
| doors | 3 |
| operators | 1 agent pipeline under 1 human reviewer |
| machines | 1 (macOS arm64, M1, 8 cores, 16 GB, other work running) |
| verdicts produced by a provider itself | 1 |
| verdicts produced locally | 7 |
| accepted / rejected / refused | 5 / 2 / 1 |
| date | 14 December 2026 (UTC) |

## What this does not show

- **Not a pass rate over a task distribution.** Eight runs, three of them designed to fail or to be refused, six submitted bodies of which three were kept, two families. A pass rate computed on this sample measures neither the lab nor the doors; it measures whether a handful of named artifacts were accepted.
- **Nothing about model quality.** One agent pipeline under one human reviewer, no repeats per model, no second pipeline. This is not a comparison of models or of prompts.
- **The third parties' clocks are not ours to publish.** What we can state is what their own records show: one Colony verdict with 38.5 s of queueing and 138.2 s of provider job time, measured once. The conjectures.io production validator's queueing, timing and per-submission charges on their own machines are the owner's numbers, not ours, and are not republished here beyond the pins and the public pages we link.
- **Local verdicts are not acceptances.** Seven of the eight runs, including both m = 52 verdicts and the whole conjectures family, ran with the sandbox disabled on our machine. A locally green file can still be rejected by the hardened production run, and the `below_56` case was never submitted at all.
- **The money column is not the whole cost.** It excludes the hardware we own and every minute of human and agent time. Producing the Erdős–Szekeres body took 36 minutes of wall clock, two of its judge runs included; that time belongs to the case record, not to this table.
- **Scope of these runs.** Erdős–Szekeres is a theorem from 1935, `known_48` is a calibration with a published reference proof, and the two `below_56` runs check only `m = 52`. The [later mathematical and computational evidence for 53–55](../programs/research-as-a-service/EXP-002-below-56.md#cases-in-this-queue) is outside this benchmark. None of these runs is a complete hosted solution to `below_56`.
- **Timing is not portable.** Two runs of identical bytes differ by a quarter, and the numbers come from one Mac with other work on it, at the pins named above. Nothing here is a promise about a hosted judge's latency or a budget.
- **Lean only.** All three doors check Lean 4 artifacts. Nothing in this table says how the same questions — statement identity, axiom closure, cost of a check — would behave for another proof assistant or an SMT solver.

What a reader may reasonably take away: at this scale a checked answer costs seconds to minutes of machine time and no cash, that time is set by the pinned dependency graph rather than by the proof, and each door answers only its own question about its own statement.

## Files

| Path | What it is |
|---|---|
| [results.csv](results.csv) | the table, one row per run (generated) |
| [table.md](table.md) | the table with linked logs and the three summaries (generated) |
| [runs.json](runs.json) | the manifest: what each run is, which artifact, which log, which axioms it may claim |
| [src/build_table.py](src/build_table.py) | parses the logs, measures the artifacts, writes both tables, refuses to publish a mismatch |
| [reproduce.sh](reproduce.sh) | the one command CI runs |
| `evidence/` | the records not already in the repository: the platform verdict record, the two m = 52 runs, the `sorry` control, and the accepted `known_48` artifact |

The evidence directory deliberately holds only what the repository did not already have. The Erdős–Szekeres judge runs and the harness controls live where they were first published, under [`research/lean-formalization/`](../research/lean-formalization/README.md), and this table links to them rather than copying them.

## Update log

| Date | Update |
|---|---|
| 2026-12-14 | First seed: 8 runs over 3 doors, the manifest and builder, the `reproduce.sh` gate, and the limitations section |
