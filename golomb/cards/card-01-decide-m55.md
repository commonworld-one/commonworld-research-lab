# Card 1 — Decide one modulus: is there a 13-note 3-Golomb ruler in Z/55?

**Ask.** Yes or no, with a certificate: does Z/55 contain a set of 13 residues such that every nonzero
shift `t` carries at most 3 "sources", i.e. at most 3 notes `x` with `x + t` also a note?

**Source of the question.** Gupta–O'Bryant, arXiv:2605.14229v2, problem 6: *given `g` and `b`, what
is the smallest `m` such that Z/mZ contains `g + b` elements making a `g`-Golomb ruler?* The cell is
`(g, b) = (3, 10)`, so 13 notes. The known values around it: 156 pairs of notes have to be spread
over the 52 nonzero shifts of Z/53, over 53 shifts at m = 54, over 54 shifts at m = 55 — every shift
carrying at most 3.

**Formal definition used (this is the whole content of the question).** For `S ⊆ Z/m` and `t ≠ 0` put
`sources(t) = {x ∈ S : x + t ∈ S}`. Then

* **strict rule** — `S` is a ruler iff the notes are pairwise distinct and `|sources(t)| ≤ 3` for every
  `t ≠ 0`;
* **soft rule** — the same, except that `|sources(t)| = 4` is allowed when `sources(t)` is invariant
  under `x ↦ x + t` (the chord meets itself under a symmetry of the cyclic group instead of duplicating
  another chord).

At `m = 55` the two rules coincide: `4t ≡ 0 (mod 55)` forces `t = 0`, so no nonzero shift admits an
invariant 4-set. At `m = 53` they also coincide (`gcd(4,53) = 1`). At `m = 54` they differ on the
shift `t = 27`, where an invariant 4-set is a union of two pairs `{x, x+27}`.

**What counts as a solution.**

1. **A witness**: the 13 residues, plus a check of all 54 nonzero shifts at the given modulus,
   producing the multiplicity profile `r(t) = |sources(t)|`. Acceptance: an independent checker
   (a literal, unpruned enumeration over the definition, no symmetry reductions) reports
   `valid = true`, and the profile has no `r(t) > 3` (resp. no `r(t) = 4` outside the invariant case).
2. **A refutation**: an exhaustive argument that no such set exists. Acceptance requires the space to
   be described exactly — which sets were enumerated, which symmetry was used to cut the space
   (translation `S ↦ S + c` and reflection `S ↦ −S` are automorphisms; nothing else is), how many
   nodes were visited, and how the pruning is sound (a shift's multiplicity only grows as notes are
   added, so a subtree can be discarded as soon as some shift exceeds the cap). A CNF encoding of the
   same predicate decided UNSAT by a complete solver counts, if the encoding is shown to be
   equisatisfiable with the definition above.

**What is not a solution.** "A local search did not find one." "A SAT solver ran for an hour without
an answer." "The counting bound does not exclude it." Each of these is worth recording as a data
point, none of them decides the question.

**Why it is worth deciding.** The published numbers for this row stop at a witness for `m = 56`
(the first pass of this project reproduced it: `{0,1,2,4,8,9,13,19,21,24,31,34,40}` has profile
`{3: 52}`, so it is strict). `m = 53` falls to a design-theoretic argument (card 3). That leaves
`m = 54` and `m = 55`: a witness at either improves the published upper bound for the cell; a proof
that both fail closes the row at exactly 56.

**Cost estimate.** The exhaustive walk at `m = 55` with the two symmetries is on the order of `10^9`
--`10^10` nodes: here it took 2 775 540 129 nodes, about 5 minutes on 7 cores. A CNF with ~3·10^4
clauses and ~1.3·10^4 variables is the same question, but plain CDCL did not close it in 30 minutes on
one core — the walk is the cheaper route at this density.

**Status in this project.** Decided: `m = 55` and `m = 54` both carry no ruler (the second even under
the soft rule), so the cell sits at 56. This card is kept as the template for how such a decision is
certified — the next live instance of the same shape is `(3,11)` at `m ≥ 62`.
