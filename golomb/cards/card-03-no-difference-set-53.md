# Card 3 — No cyclic (53,13,3) difference set: certify the nonexistence of one modulus

**Ask.** Show that Z/53 carries no 13-element set every one of whose 52 nonzero shifts is realized
exactly three times — equivalently, that no cyclic `(53,13,3)` difference set exists.

**Why it is the same question as card 1 at `m = 53`.** A 13-note strict 3-Golomb ruler in Z/53 has
`13 · 12 = 156` ordered pairs of distinct notes spread over 52 nonzero shifts with at most 3 pairs per
shift. `156 = 3 · 52` exactly, so every shift carries exactly three: the ruler **is** a cyclic
`(53,13,3)` difference set. So the design-theoretic answer decides the extremal case of the row.

**The argument to certify.**

1. A cyclic `(53,13,3)` difference set is a symmetric `2-(53,13,3)` design with a 53-cycle, so it is a
   symmetric design with `v = 53`, `k = 13`, `λ = 3`, and `k(k-1) = λ(v-1)` holds: `156 = 156`.
2. Bruck–Ryser–Chowla: a symmetric `2-(v,k,λ)` design with `v` odd forces the Diophantine equation
   `z² = (k-λ)x² + (-1)^((v-1)/2) λ y²` to have an integer solution with `(x,y,z) ≠ (0,0,0)`.
   Here `(v-1)/2 = 26` is even, so the equation is `z² = 10x² + 3y²`.
3. `z² = 10x² + 3y²` has no such solution: mod 5, `z² ≡ 3y²` forces `y ≡ z ≡ 0 (mod 5)` (squares mod 5
   are 0,1,4, while `3y²` takes 0,2,3), and substituting `y = 5y'`, `z = 5z'` gives
   `5z'² = 2x² + 15y'²`, which forces `x ≡ 0 (mod 5)`. A primitive solution cannot have 5 dividing all
   three, so there is none.
4. Therefore the design does not exist, therefore neither does the difference set, therefore no
   13-note strict 3-Golomb ruler lives in Z/53.

**What counts as a solution.** Either (a) this argument, written out with every step checkable and with
the residue computations (step 3) verified mechanically, ideally with the descent formalized in a proof
assistant; or (b) a completely independent proof — for instance an exhaustive refutation of the 13-subsets
of Z/53 with the enumerated space and node counts stated, or a verified UNSAT certificate of a CNF that is
shown equisatisfiable with the definition.

**What is not a solution.** "No difference set with these parameters is listed in the handbook" (a
absence of a listing is not a proof of absence); "a search found none" without the space described.

**Traps worth stating up front.**

* The classical Bruck–Ryser–Chowla condition is often quoted only for projective planes (`λ = 1`), and
  the version for symmetric designs is sometimes mis-stated as applying only to even `v`. For `v = 53`
  the correct reading (`v` odd, sign `(-1)^((v-1)/2) = +1`) is what fires; a check that "the standard
  condition does not apply because 53 is odd" is wrong.
* The equation to test is with `k - λ = 10`, not with `k = 13` and not with `λ + 1`.
* Passing the test at `m = 53` says nothing about `m = 54` and `m = 55`, where the deficiency is 3 and 6
  respectively and no design argument applies.

**Cost.** The argument is a page. The mechanical part (residue checks, the `10 · 5000²` brute-force
sanity scan) is a second of CPU.
