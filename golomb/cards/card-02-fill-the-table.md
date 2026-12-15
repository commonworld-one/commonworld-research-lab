# Card 2 — Fill in a block of the table of minimal moduli

**Ask.** For each cell `(g, b)` below, give the smallest `m` such that Z/mZ carries `g + b` notes
making a `g`-Golomb ruler, under **each** of the two rules, with a certificate for the value.

**Source of the question.** Gupta–O'Bryant, arXiv:2605.14229v2, problem 6. Definition, verbatim in
structure: `S ⊆ Z/m` is a `g`-Golomb ruler when for every nonzero shift `t` at most `g` notes `x`
have `x + t` again a note; the **soft** variant (the one the `below_56` problem uses) allows `g + 1`
such notes on a shift when the `(g+1)`-set of sources is invariant under `x ↦ x + t`.

The block asked for here is the one just past what is settled (see the calibration list at the end):

| cell `(g,b)` | notes `n` | counting bound, strict | counting bound, soft |
|---|---|---|---|
| (5,5) | 10 | `m ≥ 19` | `m ≥ 18` |
| (4,7) | 11 | `m ≥ 29` | `m ≥ 28` |
| (2,6) | 8 | `m ≥ 29` | `m ≥ 28` |
| (6,4) | 10 | `m ≥ 16` | `m ≥ 15` |
| (3,9) | 12 | `m ≥ 45` | `m ≥ 44` |
| (3,11) | 14 | `m ≥ 62` | `m ≥ 61` |

The counting bound is `n(n-1) ≤ g(m-1)` for the strict rule and `n(n-1) ≤ g(m-1) + #R` for the soft
one, where `R = {t ≠ 0 : (g+1)t ≡ 0 (mod m)}` is the set of shifts that can carry an invariant
`(g+1)`-set. Both are elementary; the interesting part is that the bound is usually **not** attained,
because attaining it forces a difference set (`n(n-1) = λ(m-1)` exactly).

**What counts as a solution.** For each cell and rule, one of

* `smallest m = M`, with (i) a witness at `M` that an independent literal checker accepts, and
  (ii) a refutation of every `m < M` — counting bounds for `m` below the counting bound, and an
  exhaustive walk (or a kernel-checked counting argument, e.g. in Lean over the definition) for the
  handful of moduli between the counting bound and `M`;
* or a pair — "witness at `M`" plus "these moduli `m < M` are not yet excluded", with the list of
  open moduli stated explicitly.

**What is not a solution.** A witness without a lower bound (that is a bound, not a value); a lower
bound without a witness; a value quoted from a catalogue without the two certificates (a first pass of
this project found a catalogue entry that silently mixed the two rules).

**Why it is worth doing.** These values are not in OEIS-shaped tables anywhere: they are the
`(g,b)`-cells of a 2026 problem statement, and the two rules disagree in general (e.g. `(3,5)` is 20
under the soft rule but 21 under the strict one). A cell whose counting bound is attained is exactly a
cyclic difference set with those parameters; a cell whose bound is *not* attained is a statement about
how far an optimal packing sits from a difference set.

**Acceptance form for a submission.** One line per cell and rule:

```
(g,b) | rule | smallest m | witness (list) | how m < smallest was excluded (bound / exhaustive, node count)
```

plus the command that re-runs both checks.

**Calibration — cells settled by this project, with their values.** Reproducing these first is the
cheapest way to check that a solver agrees with ours on the definition:

| cell | strict | soft | how the lower side closes |
|---|---|---|---|
| (4,4) | 15 | 15 | counting only (bound attained) |
| (5,4) | 16 | 16 | counting only (bound attained) |
| (4,5) | 19 | 19 | counting only (bound attained) |
| (4,6) | 24 | 24 | counting only (bound attained) |
| (2,4) | 18 | 18 | counting, then 15/16/17 by walk |
| (2,5) | 24 | 24 | counting, then 21–23 by walk |
| (3,5) | 21 | 20 | strict: counting, then 20 by walk; soft: counting only |
| (3,6) | 26 | 24 | soft: counting only; strict: counting, then 25 by walk |
| (3,7) | 33 | 32 | counting, then 31 (and 32 strict) by walk |
| (3,8) | 40 | 40 | counting, then 38, 39 by walk |
| (3,10) | 56 | 56 | counting; 53 by Bruck–Ryser–Chowla; soft 52 by walk; 54, 55 by walk |
