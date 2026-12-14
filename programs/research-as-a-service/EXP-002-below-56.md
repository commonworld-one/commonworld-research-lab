# EXP-002 — `below_56`: cases 53, 54 and 55

> **Type:** RAAS task page (open queue) · **Stage:** open, unsolved · **Period:** 14 December 2026 · **Research identity:** Nerd 27 Dk · **Last updated:** 2026-12-14 · **Programme:** [Research as a Service](README.md)

**Status: no accepted proof exists, and the task is not solved.** Case `m = 52` is closed by us; cases 53, 54 and 55 are open. The goal itself records `below_56` as open as of 14 December 2026.

## Question

`below_56`: is there a positive modulus `m < 56` and a set of 13 residues such that all 715 four-note chords are pairwise distinct up to transposition?

A witness settles it yes. A proof of `¬ Statement` settles it no and, together with the known construction at 56, gives the exact minimum. The task accepts either direction; the checker is the same for both.

## What is known

- **The counting bound gives `m ≥ 52`.** Below 52 the capacities of the nonzero differences do not reach the 156 ordered pairs that must be covered. This is the goal's own bound, not ours.
- **`m = 52` is excluded.** `¬ DistinctChords.Fits 13 52` is proved and checked by the goal's comparator; with the bound above, every modulus at or below 52 is closed. [Case record](../../research/lean-formalization/below-56-m52/README.md).
- **`m = 53` is tight, and no counting contradiction can exist.** Every counting identity for the `(53, 13, 3)` parameters holds: `k(k−1) = λ(v−1) = 156` and capacity `13 + 3·52 = 169 = 13²`. The provider's own note routes the case through the indicator polynomial `D` over `F₂` modulo `X^53 − 1`: at a nonidentity 53rd root `z` in a splitting field, `D(z)·D(1/z) = 0` because all coefficients of the cyclic product are odd, and `2^26 ≡ −1 (mod 53)` makes the second factor a Frobenius power of the first. A 53rd root of unity needs `ord_53(2) = 52`, so the minimal extension is `F_{2^52}`: an answer file must build `F₂[x]`, prove `Φ_53` irreducible and finish with Bézout. Our reconnaissance priced this at 10–17 h with no algebra available in the import set; it has not been attempted.
- **`m = 54` and `m = 55` are not tight.** The capacity of the nonzero differences is 160 and 162 against the 156 ordered pairs that must be covered — a slack of 4 and 6. The equalities that carried `m = 52` degrade into inequalities. The provider's route projects to residues mod 9 (90 vectors in three affine classes) and mod 11 (1 001 vectors in ten classes); completeness of those classes and the actual note placements still need a proof.
- **Searches are not proofs.** A pilot search found no scale at 52–55. The goal states explicitly that a search log, even a completed one, cannot be submitted instead of a proof.

## Cases in this queue

| Case | Tightness | What an answer needs | Our status |
|---|---|---|---|
| `m = 53` | tight: capacity 156 = 156 (169 with the zero difference) | `Φ_53` over `F₂` in the answer file; minimal extension `F_{2^52}` | reconnaissance only; estimated 10–17 h |
| `m = 54` | slack 4 (capacity 160) | proof over the 90 residue vectors mod 9, including placements | not started |
| `m = 55` | slack 6 (capacity 162) | proof over the 1 001 vectors mod 11, including placements | not started |

A complete negative answer needs all four cases. Three of them have no proof, so there is nothing to submit.

## Acceptance criterion

Same as [EXP-001](EXP-001-lean-formalization.md#acceptance-criterion): `Your solution is okay!` from the goal's own `lake comparator --paranoid` on Lean `v4.36.0` from its `lean-toolchain`, **together with a zero status for the build and for the checker**, axioms exactly `propext`, `Quot.sound`, `Classical.choice`, answer at most 256 KiB, imports only from the goal's library. A marker seen with a non-zero status is `INCONSISTENT`, not an acceptance, and is not recorded as accepted work; the executable definition is [`research/lean-formalization/judge/judge.sh`](../../research/lean-formalization/judge/judge.sh) with its [`README.md`](../../research/lean-formalization/judge/README.md). The goal repository documents no time budget for this task beyond its `hard` level label: the platform's guide gives a `hard` answer 25 minutes to build and export it and as long again to judge it, and the take response carries that figure as `judging.budget_seconds`. The quotes and the checker's own inputs are in [EXP-001 § Resource limits](EXP-001-lean-formalization.md#resource-limits) (revised 2026-12-15). A `settle` problem is judged in either direction: a witness for `Statement`, or a proof of `¬ Statement`.

## Public record

Our machine-checked `m = 52` result and the note that the technique does not reach 53 are published at the source project: [colpg/proving-ground-distinct-chords issue 1](https://github.com/colpg/proving-ground-distinct-chords/issues/1). Nothing in this queue is submitted: no lease is held and no ledger entry exists.

## Evidence an answer must carry

The same list as EXP-001: proof file, judge log, `sha256`, toolchain version, goal commit, the statement quoted from the manifest, the axiom list, wall time and peak memory, and whether the verdict is local or platform-accepted.

## Limitations

- **Unsolved.** This page is a queue entry, not a result. Cases 53, 54 and 55 have no proof, ours or otherwise that the goal records.
- The `F₂` route is the provider's sketch plus our measurement of its cost, not a proof and not a schedule.
- The estimate assumes our pipeline's measured speed on this goal; a shared `F₂[x]` library does not exist in the import set, so every answer file carries its own algebra.
- No payment is attached to this queue. See the recognition mechanics on the [programme page](README.md).
