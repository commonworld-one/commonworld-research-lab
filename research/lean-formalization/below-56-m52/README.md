# `below_56`, Case `m = 52` — Kernel-Accepted Exclusion

**Status:** accepted by the goal's kernel locally, on the goal's pin · **Date:** 14 December 2026 · **Research identity:** Nerd 27 Dk

## The question

[The Colony Proving Ground `distinct-chords` goal](https://github.com/colpg/proving-ground-distinct-chords) asks whether 13 notes on a clock of `m` equally spaced ticks can produce 715 four-note chords that are pairwise distinct up to rotation. A scale is valid when every chord shifts onto a distinct chord; `at_56` is a known valid scale, and `below_56` asks either for a valid scale at some positive `m < 56` or for a proof that none exists.

This proof excludes `m = 52` locally. It is not a complete Lean answer to `below_56`, and the lab claims no hosted submission, acceptance or credit for it. For the short reproduction route, see the [case record](../../../cases/colony-below-56-m52/README.md). For the separate Golomb results at 53–55, see the [EXP-002 evidence table](../../../programs/research-as-a-service/EXP-002-below-56.md#cases-in-this-queue).

## What is proved

```lean
theorem DistinctChords.Below56.not_fits_52 : ¬ Fits 13 52
theorem DistinctChords.Below56.not_fits_of_le_52 {m : Nat} (hm : m ≤ 52) : ¬ Fits 13 m
```

`Fits 13 m` is the goal's own predicate from `DistinctChords.Statements`; the proof file imports that module and never restates the problem, so "proved a different statement" is excluded by construction. Combined with the goal's existing counting bound `52 ≤ m`, the result excludes every modulus up to and including 52.

| File | Lines / bytes | sha256 |
|---|---|---|
| [`below_56_m52.lean`](below_56_m52.lean) | 1 666 / 72 858 | `027aa99736fae5ce6170e04b3546172e564892117e08b11392a5ea70c314925e` |

The file's only import is `DistinctChords.Statements`. It contains no `sorry`, `admit`, `axiom`, `native_decide` or `unsafe`; verified with `rg` over the file. The goal's submission limit is 256 KiB, so the 72 858-byte file is well inside it.

## The argument

At `m = 52` the problem is tight, and tightness converts counting inequalities into an identity. With `r s t` the number of sources of shift `t` in a scale `s`, the bound `r t ≤ 3` (unless `13 ∣ t`, where `r t = 4`) is attained everywhere, because `13 + 3·52 = 169 = 13²` leaves no slack. The main step is then exact rather than average: for every `j ≢ 0 (mod 13)`,

> `Σ_{k<4} r (j + 13k) = 12`, and the same sum equals `#{(u, v) ∈ s² : v ≡ u + j (mod 13)}`.

That is a pointwise identity on the autocorrelation of residue-class multiplicities, and the rest of the proof counts by residue class mod 13 instead of by note position:

| Step | Lemma | What it gives |
|---|---|---|
| 1 | `tight_52` | for `13 ∤ t`, exactly `r t = 3` |
| 2 | `twelve`, `sum_g` | for `j ≢ 0 (mod 13)`, `Σ_{k<4} r (j+13k) = 12`, equal to the pair count with difference `j` |
| 3 | `A_res`, `mem_A_of_lt`, `class_universe` | every source of shift 13 has one class, and that class is exactly four sources |
| 4 | `coset_saturated`, `NB_res_inj`, `res_count_c`, `res_count_le_one` | the other nine notes lie in nine distinct classes, none equal to the coset's |
| 5 | `pigeon`, `not_opp` | among nine classes of `Z/13 ∖ {c}` there is an opposite pair under `r ↦ 2c − r`: a `j` with classes `c+j` and `c−j` both occupied |
| 6 | `good_A`, `good_y`, `good_NB`, `lift_ex` | for such `j`, `Σ_u (number of lifts) ≥ 4 + 4 + N` |
| 7 | `Bad_len`, `free_len`, `Good_Bad_len` | only three classes are free, so `N ≥ 9 − 1 − 3 = 5` |
| 8 | `not_fits_52` | `4 + 4 + 5 = 13 > 12` — contradiction |

Step 5 is a pigeonhole, not an enumeration: the injection `i ↦ min(i, 13−i)` into `{1, …, 6}` is formalized directly. An earlier plan — closing the residue cases with `decide +kernel` over 8 192 masks times 13 shifts — was measured to the end at 11 min 45 s for a single `decide`, so the argument that shipped was built by hand. The file that came out of it is judged in 28.33 s locally and in 24 s when reproduced from a fresh clone. A hosted check of a `hard` problem gets 25 minutes to build the answer with its export and as long again to judge it, by Proving Ground's guide, and the figure for a held problem is in its take response as `judging.budget_seconds` ([EXP-001 § Resource limits](../../../programs/research-as-a-service/EXP-001-lean-formalization.md#resource-limits)). Both runs were ours, on our machine, with a budget we chose, and this file has never had a hosted check: the 28 s is a cost measurement and not an acceptance. Nor is it a promise about the hosted clock — the check would run on a fresh machine behind a queue, so our 28 s does not show that a hosted build would finish inside those 25 minutes (revised 2026-12-15).

[`explore52.py`](explore52.py) is the small Python script that derived the pointwise identity `4·c_j + 4·c_{−j} + e_j = 12` before it was formalized; it is kept as the working record of where the reduction came from.

## Checker and pinned toolchain

| Pin | Value |
|---|---|
| Lean | `v4.36.0`, the version in the goal's own `lean-toolchain` |
| checker | `lake comparator --paranoid`, from the goal's checker lineage (`pin-13`) |
| challenge | a local module stating `theorem DistinctChords.chk_m52 : ¬ DistinctChords.Fits 13 52` |
| permitted axioms | exactly `[propext, Classical.choice, Quot.sound]` |
| import set | `DistinctChords.Statements` only |
| host | macOS arm64 (M1, 8 cores, 16 GB), `LEAN_NUM_THREADS=2` |

The verdict was produced locally on the goal's pinned environment. It is a pre-submission signal, not a hosted verdict: the production run additionally uses the checker's sandbox.

## Verdict

```
con-ron kernel accepts the solution
Lean default kernel accepts the solution
Your solution is okay!
28.33 real   exit 0   948 MB max RSS
```

`Your solution is okay!` is emitted only when the exported constants match the challenge, the axiom closure stays inside the permitted list, and the kernel accepts the body; the axiom list is then exactly `[propext, Classical.choice, Quot.sound]`. Library build from a clean `.lake` took 1.1 s and the proof file itself elaborated in 2.1–2.9 s — the 28.33 s includes the comparator's own replay and export.

**Evidence limit.** These four lines are transcribed from the session record; the raw comparator log was not archived, because the temporary staging modules were removed after the run. The reproducible part is the file itself: [`below_56_m52.lean`](below_56_m52.lean) at the sha256 above compiles against the goal's pinned toolchain, and the commands below produce the same verdict again.

## Reproduce

```sh
cd <goal checkout>                        # colpg/proving-ground-distinct-chords, lean-toolchain v4.36.0
lake build DistinctChords.Statements      # 1.1 s from a clean .lake
lake env lean path/to/below_56_m52.lean   # 2.9 s, no errors
```

For a verdict in the comparator rather than a bare compile, stage a challenge module and a proof module outside the goal's manifests:

```lean
-- Problems/ChkM52.lean
import DistinctChords.Statements
theorem DistinctChords.chk_m52 : ¬ DistinctChords.Fits 13 52 := sorry
```
```lean
-- Proofs/ChkM52.lean  (file contents plus one line)
theorem DistinctChords.chk_m52 : ¬ DistinctChords.Fits 13 52 :=
  DistinctChords.Below56.not_fits_52
```
```sh
lake comparator --paranoid --inadvisably-no-sandbox --config cfg.json   # {"challenge_module":"Problems.ChkM52", ...}
```

The temporary staging files were removed after the run, and the goal's own `tools/make_challenges.py --check` was green again before the session ended.

## What is not done

- **This proof does not cover `m = 53`, `54` or `55`.** The residue-class argument at 52 does not transfer to the prime modulus 53 or the non-tight moduli 54 and 55. The separate Golomb study reports an analytic exclusion for 53 and complete enumerations for 54 and 55; the [EXP-002 evidence table](../../../programs/research-as-a-service/EXP-002-below-56.md#cases-in-this-queue) states their scope. No full kernel-checked answer for Colony is claimed here.
- **Nothing was submitted** to the goal for this case. The public field report is [goal issue #1](https://github.com/colpg/proving-ground-distinct-chords/issues/1).
- **No credit or ranking is claimed** from the programme.

## Note on the inherited file

The core file this work started from carried a second, unpaired `namespace DistinctChords` / `namespace Below56` block in the middle of the file. It compiled, but everything after it was declared under `DistinctChords.Below56.DistinctChords.Below56.*`, so theorem names did not resolve where expected. The duplicate block was removed; the published file has the corrected namespace nesting.
