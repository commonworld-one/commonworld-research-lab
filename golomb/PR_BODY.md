## What this adds

Acceptance records and the table they support, for problem 6 of Gupta–O'Bryant,
[arXiv:2605.14229v2](https://arxiv.org/abs/2605.14229): the smallest modulus `m` such that `Z/mZ`
carries `g + b` notes forming a `g`-Golomb ruler, under the strict rule and under the soft rule.

* `records/mg-*.json` — 28 records, one verdict each: 22 for cells `(g,b)`, 3 for the row `(3,10)`
  at `m = 53, 54, 55`, 2 for the arrangement count at `m = 56`, 1 for the walk as a theorem.
* `table.md`, `table.json` — the table: 29 cell rows plus the two `(3,10)` rows, each with the
  witness and the route by which everything below the value was closed.
* `cards/card-01..04.md` — four self-contained task statements for what is still open: decide
  `m = 54`/`m = 55` for `(3,10)`, fill the next block of cells, certify the `(53,13,3)`
  difference-set argument on its own, and prove the enumeration complete along a cheaper route.
* `harness/` — the counters (`count_exact` in C++, `cnt56` in Go), the literal checker, the orbit
  counter, the CNF route and the Lean development, each with a README: every number in the records
  can be re-run from here, and `lake build` on the Lean development succeeds from clean in under
  5 seconds.
* `README.md` — what a record contains, the four verdict forms, and how to check one.

## The result

| | value | how it was closed |
|---|---|---|
| `(3,10)` row | **`m = 56`** | `m ≤ 52` counting bound · `m = 53` difference-set argument (Bruck–Ryser–Chowla, no solution to `z² = 10x² + 3y²`, none mod 5) · `m = 54`, `m = 55` exhaustive enumeration, 2 119 398 913 and 2 775 540 129 nodes with documented coverage · `m = 56` witness |
| arrangements at `m = 56` | **672**, a single affine orbit | four counts of different quantity, an independent Go counter, and a literal re-check of all 672 |
| two further cells | `(5,5) = 19`, `(4,7) = 30`, `(3,8) = 40` | counting bound plus one modulus, UNSAT confirmed by CNF and by full enumeration |

The Lean development proves the enumeration sound and complete
(`¬ FitsStrict g b m ↔ noRuler g (g+b) m = true`), with axiom closures of exactly
`[propext, Classical.choice, Quot.sound]` and no `sorry`, `native_decide` or `axiom` anywhere.

## What is not claimed

`m = 54` and `m = 55` are excluded by enumeration, not in the kernel. The measured cost of
mechanizing them — 2.8·10⁹ nodes at ~150 nodes/s, or 77 CPU-hours with the packed prototype — is
recorded in `records/mg-lean-m55.json` rather than hidden, and card 4 states the cheaper route we
would need before trying. Every record lists what it did not verify.

## How to check

```sh
cd golomb/harness/scripts && ./run_all.sh check    # witnesses and the predicate cross-check
python3 ../../scripts/verify.py check 3 10 56 0,1,2,4,8,9,13,19,21,24,31,34,40   # valid=True
cd ../lean && lake build                            # kernel development, ~5 s from clean
```
