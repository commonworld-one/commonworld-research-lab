## What this adds

Acceptance records and the table they support, for problem 6 of Gupta–O'Bryant,
[arXiv:2605.14229v2](https://arxiv.org/abs/2605.14229): the smallest modulus `m` such that `Z/mZ`
carries `g + b` notes forming a `g`-Golomb ruler, under the strict rule and under the soft rule.

* `records/mg-*.json` — 29 records, one verdict each: 22 for cells `(g,b)`, 4 for the row `(3,10)`
  (`m = 52` under the soft rule, `m = 54` under the soft rule, `m = 55`, and `m = 53` by
  Bruck–Ryser–Chowla), 2 for the arrangement count at `m = 56`, 1 for the walk as a theorem.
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

The two rules are recorded separately, because the lowering of the value is different for each.

| rule | value | how everything below the value was closed |
|---|---|---|
| **strict** | **`m = 56`** | counting bound for `m ≤ 52` (kernel theorem `no_fitsStrict_3_10`) · Bruck–Ryser–Chowla at `m = 53` (no solution to `z² = 10x² + 3y²`, none mod 5) · **computational** exhaustive walk at `m = 54` and `m = 55`, 2 119 398 913 and 2 775 540 129 nodes, not kernel-checked · witness at `m = 56` |
| **soft** | **`m = 56`** | counting bound for `m < 52` only — at `m = 52` the bound is an *equality* (`13·12 = 3·51 + 3`, the three exceptional shifts 13, 26, 39), so it excludes nothing · **computational** soft sweep at `m = 52`, 1 305 662 081 nodes · Bruck–Ryser–Chowla at `m = 53`, where the two rules coincide (`gcd(4,53) = 1`) · **computational** soft sweep at `m = 54`, 2 119 398 913 nodes · `m = 55` falls to the strict sweep, where the rules coincide (`gcd(4,55) = 1`) · witness at `m = 56` |

Every exclusion marked **computational** is a complete enumeration with its node and leaf counts in
the record — a decision procedure, not a kernel proof. The Lean development mechanizes the walk's
soundness and coverage (`¬ FitsStrict g b m ↔ noRuler g (g+b) m = true`) but does not evaluate it at
these moduli, and each such record says so in its `limits`.

| | value | how it was closed |
|---|---|---|
| arrangements at `m = 56` | **672**, a single affine orbit | four counts of different quantity, an independent Go counter, and a literal re-check of all 672 |
| three further cells | `(5,5) = 19`, `(4,7) = 30`, `(3,8) = 40` | counting bound plus one modulus, UNSAT confirmed by CNF and by full enumeration; `(4,6)`, `(5,4)` and the lower end of `(3,8)` are now kernel theorems (`cell_4_6_strict`, `cell_5_4_strict`, `cell_3_8_strict`) |
| the `m = 56` witness | `{0,1,2,4,8,9,13,19,21,24,31,34,40}` | the pin's witness, re-checked literally under both rules; all 672 arrangements are one affine orbit of it |

The Lean development proves the enumeration sound and complete
(`¬ FitsStrict g b m ↔ noRuler g (g+b) m = true`), with axiom closures of exactly
`[propext, Classical.choice, Quot.sound]` and no `sorry`, `native_decide` or `axiom` anywhere.

## What is not claimed

`m = 54` and `m = 55` are excluded by enumeration, not in the kernel. The measured cost of
mechanizing them — 2 775 540 129 walk nodes, tens of nodes per second in the kernel and about 5·10⁴
nodes per second with the packed prototype (≈ 15 CPU-hours) — is
recorded in `records/mg-lean-m55.json` rather than hidden, and card 4 states the cheaper route we
would need before trying. Every record lists what it did not verify.

## How to check

```sh
cd golomb/harness/scripts
./run_all.sh build      # count_exact, dfs_exact (C++), cnt56 (Go)
./run_all.sh check      # predicate cross-check, every record's witness, the pinned orbit check
./run_all.sh lean       # kernel build, axiom closures, sorry/axiom audit
./run_all.sh cell 3 7   # one cell from its counting bound up, both rules (needs python-sat)
./run_all.sh sweep 55   # the row-(3,10) refutation at one modulus, both rules
python3 ../../scripts/verify.py check 3 10 56 0,1,2,4,8,9,13,19,21,24,31,34,40 --rule strict
```

Every entry point runs from a clean checkout (sources only, no `logs/`, no binaries) and exits
non-zero when anything fails.
