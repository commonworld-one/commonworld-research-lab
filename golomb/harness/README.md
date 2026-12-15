# Harness — run the checks yourself

Everything the records claim can be re-run from this folder. Sources only: no build output, no logs,
no binaries. Total size is well under a megabyte.

## What you need

- `leanprover/lean4:v4.36.0` through `elan` (the Lean side has **no Mathlib** dependency)
- a C++20 compiler (`c++`; `clang++` on macOS, `g++` on Linux) and `python3`
- `go` — required by `./run_all.sh count56` and by nothing else: the orbit census reads
  `cnt56-solutions.txt`, which only the Go counter writes, so `count56` refuses to start without Go
  rather than running four walks and then failing. `build` and `build`-only steps skip `cnt56` with a
  note when Go is absent; `cell`, `sweep`, `check` and `lean` do not need it.
- `python-sat` (`pip install python-sat`) — only for `cells.py`, i.e. for `./run_all.sh cell g b`
- `kissat404` or `cadical195` (optional, pulled in by `python-sat`; used for the CNF cross-check)

## Entry points

```sh
cd scripts
./run_all.sh build      # compile the counters: count_exact and dfs_exact (C++), cnt56 (Go)
./run_all.sh count56    # every arrangement of 13 notes in Z/56: count_exact, cnt56, orbits (needs go)
./run_all.sh cell 3 7   # one cell from its counting bound up, both rules (needs python-sat)
./run_all.sh sweep 55   # one modulus of the (3,10) row, both rules (the m = 55 refutation)
./run_all.sh check      # predicate cross-check, and every witness we ship
./run_all.sh lean       # build the kernel development; print axiom closures; audit for sorry/axiom
./run_all.sh measure    # the kernel's node rate on the walk (the cost measurement cited in the records)
./run_all.sh asan       # AddressSanitizer build of both counters, run on a 17-note cell
./run_all.sh all        # build + count56 + check + lean
```

Every step creates `scripts/logs/` as it needs it, and every step that fails makes the script exit
non-zero — a missing compiler, a failed `lake build` or a disagreement in the cross-check is never
reported as success. `run_count.sh` is the same entry point under its older name.

Timings on the machine we used (Apple M1, 8 cores): `count56` is about 20 minutes of wall time across
4–8 parallel branches; `lean` builds in 6.7 s from clean; `measure` ranges from minutes to hours
depending on the moduli — that range *is* the result recorded in `records/mg-lean-m55.json`.

## What each file is

| file | what it does |
|---|---|
| `scripts/verify.py` | the literal predicate: enumerates every subset, no pruning, no symmetry reduction, with the rule as an explicit argument (`--rule strict|soft`, default soft) and a check that the notes are canonical residues. This is the checker every `criterion.upper` in the records points at |
| `scripts/count_exact.cpp` | the counted walk over `Z/56` and over `m = 52…55`, one branch per subtree |
| `scripts/dfs_exact.cpp` | the same walk for one modulus, with node accounting; `--soft` switches the rule, `--count` counts every solution instead of stopping at the first |
| `scripts/sweep.sh` | the driver behind the row-`(3,10)` refutations: 26–27 disjoint subtrees per modulus, over the reflection half |
| `scripts/sweep_count.sh` | the driver behind the `Z/56` counts: one subtree per smallest nonzero note, under either rule |
| `scripts/cnt56.go` | the independent counter for `Z/56`: different language, different partition, predicate re-evaluated at the leaf |
| `scripts/count_orbits.py`, `scripts/orbit.py` | the orbit and stabilizer counts (the "672 = one affine orbit" statement) |
| `scripts/cells.py` | the cell table: counting bound, witness, and the one modulus left to exclude per cell |
| `scripts/crosscheck_small.py` | two independent implementations of the predicate over 12 cells × 2 rules, 24 comparisons |
| `scripts/brc_53.py` | the arithmetic that turns `m = 53` from a search into a theorem (Bruck–Ryser–Chowla) |
| `scripts/sat_exact.py`, `scripts/coset_profiles.py`, `scripts/cube_profiles.py` | the two alternative routes we tried for `m = 54, 55` and could not close; kept because a failed route is evidence, not noise |
| `lean/` | the kernel development: `Defs`, `Counting`, `Cells`, `Walk` (the search itself, with its soundness and coverage), `Cards02`, `Cards03`, `AxCheck` |
| `lean/measure/` | the packed-multiplicity prototype used for the node-rate measurement, validated on thirteen cells against the strict table; its stated range is `g ≤ 6` (five-bit fields, a note raises a field by at most two) |

## What to expect

- Every witness in `../records/` passes `verify.py`: `ALL WITNESSES VALID`.
- `count56` reproduces 672 arrangements under both rules; `cnt56.go` agrees; the orbit count finds a
  single affine orbit.
- `lean` reports axiom closures of exactly `[propext, Classical.choice, Quot.sound]`, and the audit
  finds no `sorry`, `native_decide` or `axiom`.
- `measure` is expected to be slow: that is why `m = 55` is excluded by enumeration, not in the kernel.

If a number here disagrees with a record, the record is wrong — please open an issue with the command
and the output.
