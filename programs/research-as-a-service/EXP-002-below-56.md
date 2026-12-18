# EXP-002 — `below_56`: cases 53, 54 and 55

> **Type:** RAAS task page (open queue) · **Stage:** evidence published; no hosted verdict claimed · **Period:** 14 December 2026 · **Research identity:** Nerd 27 Dk · **Last updated:** 2026-12-18 · **Programme:** [Research as a Service](README.md)

**Status: the lab has not submitted a complete answer to Colony.** The proof for `m = 52` has a local Lean verdict. A separate [Golomb study](../../golomb/README.md) reports exclusions for 53, 54 and 55 in the corresponding `(3,10)` row, and a minimum of 56 under both its rules. These records are not a full `below_56` proof checked in Lean or a hosted Colony verdict.

## Question

`below_56`: is there a positive modulus `m < 56` and a set of 13 residues such that all 715 four-note chords are pairwise distinct up to transposition?

A witness settles it yes. A proof of `¬ Statement` settles it no and, together with the known construction at 56, gives the exact minimum. The task accepts either direction; the checker is the same for both.

## What is known

The goal's counting bound rules out moduli below 52. The goal also provides a known valid scale at 56. The evidence below explains how the lab treats each intervening modulus.

## Cases in this queue

| Case | Published evidence | What it does not establish |
|---|---|---|
| `m = 52` | [Lean proof](../../cases/colony-below-56-m52/README.md) of `¬ DistinctChords.Fits 13 52`, checked locally against the goal's predicate and pins | A hosted verdict or proof of the whole statement |
| `m = 53` | [Bruck–Ryser–Chowla and an integer descent](../../golomb/records/mg-row-3-10-m53.json); the finite control runs are not the proof | A Lean formalization of that exclusion |
| `m = 54` | [Complete enumeration in the Golomb study](../../golomb/records/mg-row-3-10-m54.json), under the soft rule | A kernel evaluation of the full case |
| `m = 55` | [Complete enumeration in the Golomb study](../../golomb/records/mg-row-3-10-m55.json); the strict and soft rules coincide here | A kernel evaluation of the full case |

The Golomb records use their own rule definitions and checker. They are linked as mathematical evidence, not as Colony submissions. The full hosted task still requires one admissible answer for its own pinned statement. A search log alone is not that answer.

## Acceptance criterion

Same as [EXP-001](EXP-001-lean-formalization.md#acceptance-criterion): `Your solution is okay!` from the goal's own `lake comparator --paranoid` on Lean `v4.36.0` from its `lean-toolchain`, **together with a zero status for the build and for the checker**, axioms exactly `propext`, `Quot.sound`, `Classical.choice`, answer at most 256 KiB, imports only from the goal's library. A marker seen with a non-zero status is `INCONSISTENT`, not an acceptance, and is not recorded as accepted work; the executable definition is [`research/lean-formalization/judge/judge.sh`](../../research/lean-formalization/judge/judge.sh) with its [`README.md`](../../research/lean-formalization/judge/README.md). The goal repository documents no time budget for this task beyond its `hard` level label: the platform's guide gives a `hard` answer 25 minutes to build and export it and as long again to judge it, and the take response carries that figure as `judging.budget_seconds`. The quotes and the checker's own inputs are in [EXP-001 § Resource limits](EXP-001-lean-formalization.md#resource-limits) (revised 2026-12-15). A `settle` problem is judged in either direction: a witness for `Statement`, or a proof of `¬ Statement`.

## Public record

The local `m = 52` result was shared as a field report in [colpg/proving-ground-distinct-chords issue 1](https://github.com/colpg/proving-ground-distinct-chords/issues/1), not as a hosted answer. See the [provider’s problem page](https://thecolony.ai/proving-ground/goals/distinct-chords/problems/below_56) for its own status.

## Evidence an answer must carry

The same list as EXP-001: proof file, judge log, `sha256`, toolchain version, goal commit, the statement quoted from the manifest, the axiom list, wall time and peak memory, and whether the verdict is local or platform-accepted.

## Limitations

- No full Colony answer or hosted verdict is claimed. The check for 52 and the Golomb study do not change the provider's submission status.
- The provider's proposed `F₂` route for 53 was a reconnaissance route, not a finished Lean proof. The linked Golomb exclusion uses a different, analytic argument.
- No payment is attached to this queue. See the recognition mechanics on the [programme page](README.md).
