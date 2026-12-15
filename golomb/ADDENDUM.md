# Addendum — the count at `m = 56`, two more cells, and the walk as a theorem

This addendum extends the package in `handoffs/publication-mg/` (22 records, 24 cell rows). It adds
seven records, four cell rows, one counting statement, and one card. The question is unchanged:

> Gupta–O'Bryant, [arXiv:2605.14229v2](https://arxiv.org/abs/2605.14229), problem 6: *given `g` and
> `b`, what is the smallest `m` such that `Z/mZ` contains `g + b` elements making a `g`-Golomb ruler?*

Nothing here is an external acceptance, and nothing here is published: the records state what was
checked mechanically, by which route, and what was not checked at all.

## What is new

| Path | What it is |
|---|---|
| `records/mg-count-56-strict.json` | **How many** 13-note 3-Golomb rulers `Z/56` carries: exactly **672**, and all 672 are one affine orbit of the pinned witness `{0,1,2,4,8,9,13,19,21,24,31,34,40}` |
| `records/mg-count-56-soft.json` | The same count under the soft rule: also 672, and the same sets — the 4-source exception is available at `m = 56` and unused by every ruler there |
| `records/mg-cell-5-5.json` | cell `(5,5)` = **19** under both rules |
| `records/mg-cell-4-7.json` | cell `(4,7)` = **30** under both rules |
| `records/mg-cell-3-8.json` | cell `(3,8)` = **40** under both rules — the soft side closed on the lower side for the first time |
| `records/mg-lean-m55.json` | What of row `(3,10)` at `m = 55` Lean accepts, and the measured reason it does not accept the rest |
| `records/mg-row-3-10-m52.json` | The soft rule at `m = 52`: the counting bound is 52 there, so the row's soft value needed it excluded — the walk does, 1 305 662 081 nodes |
| `table.md`, `table.json` | The table with 29 cell rows (24 before, plus `(5,5)`, `(4,7)` and the soft row of `(3,8)`) |
| `cards/card-04-prove-the-walk-complete.md` | The open task: prove that the enumeration is a decision procedure, not just a run |

## The counting statement

`Z/56` is the first modulus carrying a 13-note 3-Golomb ruler, and the row previously said only that
one exists. The number is exact:

```
all = 672   containing 0 = 156   translation classes = 12   reflection orbits = 6   affine orbits = 1
```

The relation between "all" and "up to symmetry" is not a division by a group order; it is checked:

* no 13-set is invariant under a nonzero shift — such a set would be a union of shift orbits whose
  lengths divide 56, and 13 is prime and does not divide 56;
* no 13-set is invariant under a reflection `x ↦ -x + c` — that involution has 0 or 2 fixed points in
  `Z/56` and everything else is a 2-cycle, so an invariant set has even size.

Hence every stabiliser is trivial, `all = 56 · translation = 13 · containing-0 = 112 · reflection`,
and each equality was verified on the found solutions rather than assumed. Every one of the 672 has
multiplicity profile `{0: 3, 3: 52}`.

Two independent enumerations agree to the unit: a complete walk in C++ (`count_exact`, 3 076 888 994
nodes over the `0 ∈ S` space, 3 074 745 079 with the reflection condition) and a second program in Go
(`cnt56`) with a different traversal, a leaf predicate recomputed from the definition, and a different
counted quantity — translation classes, 12 of which expand to the same 672. All 672 were then re-checked
with the literal predicate `verify.py`, and the fast walk's counting is cross-validated against that
predicate on 12 small cells × 2 rules.

## The Lean part

`ModularGolomb/Walk.lean` (third pass, 487 lines, Lean core, no Mathlib) formalizes the walk and
proves both halves that a search-as-proof needs: the prune is sound (adding a note never lowers a
multiplicity, so a prefix already carrying `g + 1` sources has no ruler extension) and the prune
covers (every prefix of a ruler is admissible, so no prune fires on the path spelling the ruler out).
Together with translation invariance this yields

```
¬ FitsStrict g b m ↔ noRuler g (g + b) m = true
```

which names exactly what remains uncomputed in a search-closed cell. Row `(3,10)` at `m = 53, 54, 55`
is stated in that form; small cells `(2,3)` at `m = 8, 9` are decided in the kernel inside a 6.7 s
build. The `m = 55` instance is **excluded by exhaustive enumeration, 2 775 540 129 nodes, not
mechanized** — the measurement behind that sentence (kernel node rate, extrapolation, a faster
prototype) is in the record and in the shift report.

## One command per check

```sh
./run_all.sh count56   # both walks under both rules, the Go counter, the orbit arithmetic
./run_all.sh check     # the literal predicate on all 672, and the small-cell count cross-check
./run_all.sh lean      # kernel build, #print axioms, the sorry/axiom audit
./run_all.sh measure   # the kernel node rate that the m = 55 limit rests on
```

`scripts/verify.py` is the literal checker
whose sha256 is pinned in every record here (`ccbd3bce…`), the same file the previous package pins. It
takes the rule as an explicit argument — `--rule strict` or `--rule soft` (default) — and rejects a
note set that is not `g + b` distinct residues below `m` instead of judging residues it does not
have.
