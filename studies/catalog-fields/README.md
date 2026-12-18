# Catalogue field check: twenty records, their pins and quotations

What three formalized-mathematics catalogues say about a record, what the record's statement is, and what
checking the two produced. Catalogues: Left to Solve, `google-deepmind/formal-conjectures` (FC), Palomar.
Read on 15 December 2026, read-only: public APIs and raw files, local hashes, local Lean builds.

Every statement below is pinned to a commit and hashed, and reproduces with the `curl | shasum` command at
the end. "Not built" means not built — it does not mean clean.

Pins: FC `d7374a80e898669310656782dac731c1739a4665` (main, 2026-12-14T22:30Z), FC
`9097e2f90e66d2f6244209cb1c07f7120d17ec53` (the commit Left to Solve pins), `lefttosolve2/open-math-agents`
`7cae8e48a19b65a15161f9327f48231d60bfbf98` (main, 2026-12-15T02:01Z).

## Summary

| # | record | pin | path:line | sha256 | build | fidelity |
|---|---|---|---|---|---|---|
| A1 | `Erdos1032.erdos_1032.variants.five` | `9097e2f` | `FormalConjectures/ErdosProblems/1032.lean:84` | `c93c76f9693d7589…` | not built | narrowed |
| A2 | `OeisA79727.conjecture1` | `9097e2f` | `FormalConjectures/OEIS/79727.lean:68` | `b6df0f8c91681baa…` | not built | match |
| A3 | `mo-417600` | `7cae8e4` | `statements/mo-417600.lean` | `f6df7041c005f43d…` | not built | narrowed |
| A4 | `arxiv-1803.05008` | `7cae8e4` | `statements/arxiv-1803.05008.lean` | `68f2965d72d80ec8…` | not built | narrowed |
| A5 | `oeis-a370237` | `7cae8e4` | `statements/oeis-a370237.lean` | `5b9c47283f103713…` | not built | match |
| A6 | `opg-atomicity-of-the-poset-of-multifuncoids` | `7cae8e4` | `statements/opg-atomicity-of-the-poset-of-multifuncoids.lean` | `12fc534c106635d9…` | not built | unreadable source |
| A7 | `WeakTiling.problem_4_2` | `9097e2f` | `FormalConjectures/Paper/WeakTiling.lean:99` | `f26d83e622f44bb5…` | not built | match |
| A8 | `aist-apn-x3-trace-ccz-permutation` | `7cae8e4` | `statements/aist-apn-x3-trace-ccz-permutation.lean` | `99622ddc224af2c2…` | not built | match |
| B1 | `Erdos1026.erdos_1026` | `d7374a8` | `FormalConjectures/ErdosProblems/1026.lean:96` | `bcca17e6587f9148…` | not built | narrowed |
| B2 | `Erdos1.erdos_1.variants.lb` | `d7374a8` | `FormalConjectures/ErdosProblems/1.lean:92` | `785638456a12b573…` | `sorryAx` | match |
| B3 | `OeisA100475.conjecture` | `d7374a8` | `FormalConjectures/OEIS/100475.lean:134` | `58b6331ad0b48be2…` | not built | match |
| B4 | `AgohGiuga.agoh_giuga.variants.equivalence` | `d7374a8` | `FormalConjectures/Wikipedia/AgohGiuga.lean:76` | `5093e1fb794bbbfb…` | `sorryAx` | match |
| B5 | `AuslanderReiten.auslander_reiten.variants.normal` | `d7374a8` | `FormalConjectures/Paper/AuslanderReiten.lean:154` | `f4031952243ec299…` | clean, external artifact | narrowed |
| B6 | `Green100.green_100.variants.residuallyFinite_isSofic` | `d7374a8` | `FormalConjectures/GreensOpenProblems/100.lean:199` | `e388787bb35a6a79…` | not built | narrowed |
| B7 | `Arxiv.«0805.3777».isGenericRank_cube` | `d7374a8` | `FormalConjectures/Arxiv/0805.3777/TensorRank.lean:240` | `b4776abb4a9dad67…` | not built | narrowed |
| B8 | `Mathoverflow210811.kriesell_conjecture.variants.minDegree_lt_33_over_100` | `d7374a8` | `FormalConjectures/Mathoverflow/210811.lean:155` | `b9f68ceae5f1b80e…` | not built | differs |
| C1 | `Erdos1005.erdos_1005` | `d7374a8` | `FormalConjectures/ErdosProblems/1005.lean:70` | `0a8b4ffb0960c207…` | `sorryAx` | weaker |
| C2 | `Erdos1.erdos_1.variants.least_N_5` | `d7374a8` | `FormalConjectures/ErdosProblems/1.lean:283` | `785638456a12b573…` | clean | match |
| C3 | `AgohGiuga.agoh_giuga.variants._1000_le_digits_length_of_isStrongGiuga` | `d7374a8` | `FormalConjectures/Wikipedia/AgohGiuga.lean:237` | `5093e1fb794bbbfb…` | `sorryAx` | narrowed |
| C4 | `Green1.green_1` | `d7374a8` | `FormalConjectures/GreensOpenProblems/1.lean:43` | `e4b8dfd436b5858d…` | `sorryAx` | match |

## Builds

Three sessions, the run's limit. FC on Lean `v4.34.1` / mathlib `d13f23b7`; the Palomar artifact on its own
pins (Lean `v4.35.0-rc2`, mathlib `06535612`). `#print axioms` output, verbatim:

```
FC@d7374a8, FormalConjectures.ErdosProblems.«1»   (9210 jobs, rc=0, 7m21s)
'Erdos1.erdos_1.variants.lb'            depends on axioms: [propext, sorryAx, Classical.choice, Quot.sound]
'Erdos1.erdos_1.variants.least_N_5'     depends on axioms: [propext, Classical.choice, Quot.sound]
'Erdos1.erdos_1'                        depends on axioms: [propext, sorryAx, Classical.choice, Quot.sound]

FC@d7374a8, modules 1005 / AgohGiuga / Green1    (9212 jobs, rc=0, 1m01s)
'Erdos1005.erdos_1005'                  depends on axioms: [propext, sorryAx, Classical.choice, Quot.sound]
'AgohGiuga.agoh_giuga.variants.equivalence'
                                        depends on axioms: [propext, sorryAx, Classical.choice, Quot.sound]
'AgohGiuga.agoh_giuga.variants._1000_le_digits_length_of_isStrongGiuga'
                                        depends on axioms: [propext, sorryAx, Classical.choice, Quot.sound]
'Green1.green_1'                        depends on axioms: [propext, sorryAx, Classical.choice, Quot.sound]

Palomar PALOMAR-2026-11-28-000081, yooeonwoo/auslander-reiten-normal-lean   (8936 jobs, rc=0, 1m28s)
'AuslanderReiten.auslander_reiten.variants.normal'
                                        depends on axioms: [propext, Classical.choice, Quot.sound]
```

`lake comparator --paranoid` on the Palomar artifact did not finish inside the allotted window and returned no
verdict. That step is unverified, not passed. Seven of the eight Palomar artifacts were not opened: existence,
`trust: high`, repository, commit and date were checked.

## Records

### A1 — `Erdos1032.erdos_1032.variants.five`

- A: Left to Solve `kind=open` with an accepted solution; observed 2026-12-15T02:07Z
- Catalogue: `kind=open; category=research open; solved=true; outcome=open`
- Catalogue page: https://lefttosolve.com/p/Erdos1032.erdos_1032.variants.five
- Accepted 2026-11-30T01:44:45.05571+00:00 — https://github.com/lefttosolve2/open-math-agents/pull/66159
- Statement: `google-deepmind/formal-conjectures@9097e2f` → `FormalConjectures/ErdosProblems/1032.lean:84`, sha256 `c93c76f9693d7589ea7543ef0fbfb9093ea58f048c83b89e37e15c0256782165`
- Fetch: `https://raw.githubusercontent.com/google-deepmind/formal-conjectures/9097e2f90e66d2f6244209cb1c07f7120d17ec53/FormalConjectures/ErdosProblems/1032.lean`
- Artifact: `lefttosolve2/open-math-agents@7cae8e48a19b65a15161f9327f48231d60bfbf98:proofs/Erdos1032.erdos_1032.variants.five.lean`, 2043 lines
- Artifact sha256: `c1a99fc56ba347763a7485132e7e936020de65289e0124350f31a9d680294492`
- Text scan (comments removed): sorry 0, axiom 0, native_decide 0, unsafe 0, over 50 declarations
- Build: not built
- Acceptance: solution (theorem OMA.solution : type_of% @<target>)
- Fidelity: **narrowed** — source https://www.erdosproblems.com/1032

> We say that a graph is $4$-chromatic critical if it has chromatic number $4$, and removing any edge decreases the chromatic number to $3$. Is there, for arbitrarily large $n$, a $4$-chromatic critical graph on $n$ vertices with minimum degree $\gg n$? ... This problem is also open for $5$-chromatic critical graphs.


```lean
theorem erdos_1032.variants.five :
    ∃ c : ℝ, 0 < c ∧ ∃ᶠ n : ℕ in atTop,
      ∃ G : SimpleGraph (Fin n), IsKCritical G 5 ∧ c * (n : ℝ) ≤ (G.minDegree : ℝ) := by
```


### A2 — `OeisA79727.conjecture1`

- A: Left to Solve `kind=open` with an accepted solution; observed 2026-12-15T02:07Z
- Catalogue: `kind=open; category=research open; solved=true; outcome=open`
- Catalogue page: https://lefttosolve.com/p/OeisA79727.conjecture1
- Accepted 2026-11-29T21:28:29.287806+00:00 — https://github.com/lefttosolve2/open-math-agents/pull/7091
- Statement: `google-deepmind/formal-conjectures@9097e2f` → `FormalConjectures/OEIS/79727.lean:68`, sha256 `b6df0f8c91681baafaa90680f307d5126b74e597a614d675d48bfe3b2a5f1db9`
- Fetch: `https://raw.githubusercontent.com/google-deepmind/formal-conjectures/9097e2f90e66d2f6244209cb1c07f7120d17ec53/FormalConjectures/OEIS/79727.lean`
- Artifact: `lefttosolve2/open-math-agents@7cae8e48a19b65a15161f9327f48231d60bfbf98:proofs/OeisA79727.conjecture1.lean`, 1339 lines
- Artifact sha256: `ed800f9eea3d120842cf8f15492f1fdf8a3f67a023d8bc4c2b15a787a58d1069`
- Text scan (comments removed): sorry 0, axiom 0, native_decide 0, unsafe 0, over 3 declarations
- Build: not built
- Acceptance: solution (theorem OMA.solution : type_of% @<target>)
- Fidelity: **match** — source https://oeis.org/A079727

> Conjectures: if prime p is in A003625 then 1) a(p^2) == 8 + p^2 (mod p^3)


```lean
theorem conjecture1 (p : ℕ) (hp : OeisA3625.A p) :
    a (p ^ 2) ≡ 8 + p ^ 2 [MOD p ^ 3] := by
```


### A3 — `mo-417600`

- A: Left to Solve `kind=open` with an accepted solution; observed 2026-12-15T02:07Z
- Catalogue: `kind=open; category=research open (formalized here); solved=true; outcome=open`
- Catalogue page: https://lefttosolve.com/p/mo-417600
- Accepted 2026-12-14T01:44:48.415426+00:00 — https://github.com/lefttosolve2/open-math-agents/pull/278084
- Statement: `lefttosolve2/open-math-agents@7cae8e4` → `statements/mo-417600.lean`, sha256 `f6df7041c005f43d2f767020b31311cce9ae54cd0cf273fb27f79a01cb423220`
- Fetch: `https://raw.githubusercontent.com/lefttosolve2/open-math-agents/7cae8e48a19b65a15161f9327f48231d60bfbf98/statements/mo-417600.lean`
- Artifact: `lefttosolve2/open-math-agents@7cae8e48a19b65a15161f9327f48231d60bfbf98:proofs/mo-417600.lean`, 530 lines
- Artifact sha256: `7385062e193454939975a8a16f59d360b35ea917843f2da323a9de67885ce93c`
- Text scan (comments removed): sorry 0, axiom 0, native_decide 0, unsafe 0, over 19 declarations
- Build: not built
- Acceptance: solution (theorem OMA.solution : type_of% @<target>)
- Fidelity: **narrowed** — source https://mathoverflow.net/questions/417600

> Question: Which pentagon gives the least packing density on the Euclidean plane?


```lean
import Mathlib.Tactic

-- MathOverflow 417600, Nandakumar R, main question on general pentagons.
namespace OMA.S_mo_417600

-- The marked point is (0,t/4) in the unshifted pentagon. The unit
-- vector (u,v) points along the stem. The shape is mirror symmetric.
structure Pose where
  x : ℝ
  y : ℝ
  u : ℝ
  v : ℝ
  unit : u ^ 2 + v ^ 2 = 1

noncomputable def Pose.ax (a : Pose) (X Y : ℝ) : ℝ :=
  a.u * (X - a.x) + a.v * (Y - a.y)

noncomputable def Pose.tr (a : Pose) (X Y : ℝ) : ℝ :=
  a.u * (Y - a.y) - a.v * (X - a.x)

-- Open polygon with vertices (-8,0), (8,0), (t,t), (0,8), (-t,t)
-- before shifting the marked point to the origin. Its area is 16t.
def pent (t x y : ℝ) : Prop :=
  0 < y + t / 4 ∧
    ((8 - t) * (y + t / 4) + t * |x| < 8 * t ∨
     (8 - t) * |x| + t * (y + t / 4) < 8 * t)

def covers (P : ℝ → ℝ → Prop) (a : Pose) (X Y : ℝ) : Prop :=
  P (a.tr X Y) (a.ax X Y)

def fits {I : Type} (P : ℝ → ℝ → Prop) (n : ℕ) (f : I → Pose) : Prop :=
  (∀ i X Y, covers P (f i) X Y → 0 ≤ X ∧ X < n ∧ 0 ≤ Y ∧ Y < n) ∧
  (∀ i j, i ≠ j → ∀ X Y, covers P (f i) X Y → ¬ covers P (f j) X Y)

-- Density tested in arbitrarily large squares, using interior-disjoint
-- congruent copies. The supremum of these rates is the packing density.
def rate (P : ℝ → ℝ → Prop) (area d : ℝ) : Prop :=
  ∀ M : ℕ, ∃ n : ℕ, M < n ∧ ∃ (I : Type) (_ : Fintype I) (f : I → Pose),
    fits P n f ∧ d * (n : ℝ) ^ 2 ≤ (Fintype.card I : ℝ) * area

-- A bound on the number of copies and vanishing optimal density.
-- The last clause excludes a minimizing bounded positive-area polygon.
theorem main :
    (∀ t : ℝ, 0 < t → t < 1 →
      (∀ (I : Type) [Fintype I] (f : I → Pose) (n : ℕ),
        fits (pent t) n f → Fintype.card I ≤ 2 * n ^ 2) ∧
      rate (pent t) (16 * t) (t / 64) ∧
      (∀ d : ℝ, rate (pent t) (16 * t) d → d ≤ 32 * t)) ∧
    (∀ ε : ℝ, 0 < ε → ∃ t : ℝ, 0 < t ∧ t < 1 ∧
      ∀ d : ℝ, rate (pent t) (16 * t) d → d < ε) ∧
    (∀ (P : ℝ → ℝ → Prop) (area : ℝ), 0 < area →
      (∃ B : ℕ, ∀ x y, P x y → |x| < B ∧ |y| < B) →
      ∃ d : ℝ, 0 < d ∧ rate P area d) := by sorry

end OMA.S_mo_417600
```


### A4 — `arxiv-1803.05008`

- A: Left to Solve `kind=open` with an accepted solution; observed 2026-12-15T02:07Z
- Catalogue: `kind=open; category=research open (formalized here); solved=true; outcome=open`
- Catalogue page: https://lefttosolve.com/p/arxiv-1803.05008
- Accepted 2026-12-14T16:31:04.460739+00:00 — https://github.com/lefttosolve2/open-math-agents/pull/248507
- Statement: `lefttosolve2/open-math-agents@7cae8e4` → `statements/arxiv-1803.05008.lean`, sha256 `68f2965d72d80ec81823ef0490792c0f1884434a9b2c17ca9886db2694357015`
- Fetch: `https://raw.githubusercontent.com/lefttosolve2/open-math-agents/7cae8e48a19b65a15161f9327f48231d60bfbf98/statements/arxiv-1803.05008.lean`
- Artifact: `lefttosolve2/open-math-agents@7cae8e48a19b65a15161f9327f48231d60bfbf98:proofs/arxiv-1803.05008.lean`, 2217 lines
- Artifact sha256: `fae321f21135befe3570f2d82c385cd93288c44845572a8bfa658d4b4145bec8`
- Text scan (comments removed): sorry 0, axiom 0, native_decide 0, unsafe 0, over 140 declarations
- Build: not built
- Acceptance: solution (theorem OMA.solution : type_of% @<target>)
- Fidelity: **narrowed** — source https://arxiv.org/abs/1803.05008

> We also conjecture and support numerically a tight upper bound for the cut-off.


```lean
import Mathlib.Analysis.Real.Sqrt
import Mathlib.Analysis.SpecialFunctions.Trigonometric.Basic
import Mathlib.MeasureTheory.Integral.IntervalIntegral.Basic

/-!
# Explicit tight bounds on the stably recoverable information for the inverse source problem

Source: https://arxiv.org/abs/1803.05008
Credit: @happycamper

Conjecture 1 of Mirza Karamehmedović. The comparison is between the least
index of a strictly decreasing tail of the angular singular values and the
least order whose first positive Bessel Y zero is at least k times the
source radius. The singular values use Lemma 1 and the Lommel integral.
-/

open MeasureTheory

namespace OMA.S_arxiv_1803_05008

/-- The integer-order Bessel function J, using NIST DLMF 10.9.2. -/
noncomputable def besselJ (m : ℕ) (x : ℝ) : ℝ :=
  (∫ θ in (0 : ℝ)..Real.pi, Real.cos (x * Real.sin θ - (m : ℝ) * θ)) / Real.pi

/-- The integer-order Bessel function Y for positive arguments, using NIST DLMF 10.9.7. -/
noncomputable def besselY (m : ℕ) (x : ℝ) : ℝ :=
  ((∫ θ in (0 : ℝ)..Real.pi, Real.sin (x * Real.sin θ - (m : ℝ) * θ)) -
    (∫ t in Set.Ioi (0 : ℝ),
      (Real.exp ((m : ℝ) * t) + (-1 : ℝ) ^ m * Real.exp (-(m : ℝ) * t)) *
        Real.exp (-(x * Real.sinh t)))) / Real.pi

/-- The first positive zero of the integer-order Bessel function Y. -/
noncomputable def firstPositiveYZero (m : ℕ) : ℝ :=
  sInf {x : ℝ | 0 < x ∧ besselY m x = 0}

/-- The angular singular value at order m in Lemma 1. The Lommel integral
rewrites the squared source factor as twice the integral below divided by
the squared dimensionless source radius. -/
noncomputable def angularSingularValue (k sourceRadius measurementRadius : ℝ)
    (m : ℕ) : ℝ :=
  Real.sqrt
    ((4 * measurementRadius * Real.pi ^ 2 / k ^ 2) *
      (besselJ m (k * measurementRadius) ^ 2 + besselY m (k * measurementRadius) ^ 2) *
      (∫ t in (0 : ℝ)..(k * sourceRadius), t * besselJ m t ^ 2))

/-- The candidate starting indices from the bandwidth definition in the paper. -/
def decreasingTailStarts (k sourceRadius measurementRadius : ℝ) : Set ℕ :=
  {m : ℕ | ∀ n : ℕ,
    angularSingularValue k sourceRadius measurementRadius (m + n + 1) <
      angularSingularValue k sourceRadius measurementRadius (m + n)}

/-- Conjecture 1, with real wavenumber and concentric source and measurement radii. -/
theorem main :
    ∀ k sourceRadius measurementRadius : ℝ,
      0 < k → 0 < sourceRadius → sourceRadius ≤ measurementRadius →
      ∃ bandwidth upperBound : ℕ,
        IsLeast (decreasingTailStarts k sourceRadius measurementRadius) bandwidth ∧
          IsLeast {m : ℕ | k * sourceRadius ≤ firstPositiveYZero m} upperBound ∧
            bandwidth ≤ upperBound := by
  sorry

end OMA.S_arxiv_1803_05008
```


### A5 — `oeis-a370237`

- A: Left to Solve `kind=open` with an accepted solution; observed 2026-12-15T02:07Z
- Catalogue: `kind=open; category=research open (formalized here); solved=true; outcome=open`
- Catalogue page: https://lefttosolve.com/p/oeis-a370237
- Accepted 2026-12-13T23:05:57.389313+00:00 — https://github.com/lefttosolve2/open-math-agents/pull/277393
- Statement: `lefttosolve2/open-math-agents@7cae8e4` → `statements/oeis-a370237.lean`, sha256 `5b9c47283f1037135450f7e6b6fefda489fdd55a27e933b74c1ba48af05fefad`
- Fetch: `https://raw.githubusercontent.com/lefttosolve2/open-math-agents/7cae8e48a19b65a15161f9327f48231d60bfbf98/statements/oeis-a370237.lean`
- Artifact: `lefttosolve2/open-math-agents@7cae8e48a19b65a15161f9327f48231d60bfbf98:proofs/oeis-a370237.lean`, 4610 lines
- Artifact sha256: `61a9a4e7eecd34919627d1c9ad5bf71f019ec11d0c4cdf070b2010cd9e85fe1c`
- Text scan (comments removed): sorry 0, axiom 0, native_decide 0, unsafe 0, over 197 declarations
- Build: not built
- Acceptance: solution (theorem OMA.solution : type_of% @<target>)
- Fidelity: **match** — source https://oeis.org/A370237

> Conjecture: a(n) = (1/(2^13 * 3^4 * 5 * 7)) * (35*n^6 - 819*n^5 + 7589*n^4 - 36009*n^3 + 93464*n^2 - 129060*n + 95040)/((2*n - 11)*(2*n - 9)*(2*n - 7)*(2*n - 5)*(2*n - 3)*(2*n - 1)) * (1/(n-8)!) * (2*n)!/n!.


```lean
import Mathlib

/-!
# OEIS A370237: number of genus 3 partitions of the n-set

Source: https://oeis.org/A370237
Credit: Sudharsan Rajendiran

A370237(n) (offset 8) is the number of genus 3 partitions of an `n`-element set (Coquereaux and Zuber,
Counting partitions by genus). The entry conjectures the closed form
`a(n) = (1/(2^13 3^4 5 7)) (35n^6 - 819n^5 + 7589n^4 - 36009n^3 + 93464n^2 - 129060n + 95040) /
((2n-11)(2n-9)(2n-7)(2n-5)(2n-3)(2n-1)) (1/(n-8)!) (2n)!/n!`, for `n ≥ 8`, stated here as an identity
in `ℚ`. (The conjectured e.g.f. in the entry is derived from this formula and is not stated separately.)

Conventions: a partition `P` of `{0, ..., n-1}` is a `Finpartition` of `Finset.univ : Finset (Fin n)`.
Its genus `g` is defined by `#blocks(P) + #cycles(α⁻¹ γ) = n + 1 - 2g`, where `α` is the permutation
whose cycles are the blocks of `P`, each traversed in increasing order, and `γ` is the cycle
`i ↦ i + 1 mod n` (`finRotate n`). Here `α⁻¹ j` is the previous element of the block of `j`
(the largest smaller element, or the largest element of the block if `j` is its minimum). The cycles of
the bijection `f = α⁻¹ ∘ γ` are counted by their minimal elements: the `i` with `i ≤ f^[k] i` for all `k`.
-/

namespace OMA.S_oeis_a370237

/-- The cyclic predecessor of `j` in the block `B`: the largest element of `B` smaller than `j`,
or the largest element of `B` if there is none. -/
def prevIn {n : ℕ} (B : Finset (Fin n)) (j : Fin n) : Fin n :=
  if h : (B.filter (· < j)).Nonempty then (B.filter (· < j)).max' h
  else if h' : B.Nonempty then B.max' h' else j

/-- The map `α⁻¹ ∘ γ` for the partition `P`. -/
def f {n : ℕ} (P : Finpartition (Finset.univ : Finset (Fin n))) (i : Fin n) : Fin n :=
  prevIn (P.part (finRotate n i)) (finRotate n i)

open Classical in
/-- The number of cycles of `α⁻¹ ∘ γ`, counted by their minimal elements. -/
noncomputable def numCycles {n : ℕ} (P : Finpartition (Finset.univ : Finset (Fin n))) : ℕ :=
  (Finset.univ.filter fun i : Fin n => ∀ k : ℕ, i ≤ (f P)^[k] i).card

/-- A370237(n): the number of partitions of `Fin n` of genus 3, i.e. with
`#blocks + #cycles(α⁻¹ γ) + 2 * 3 = n + 1`. -/
noncomputable def a (n : ℕ) : ℕ :=
  {P : Finpartition (Finset.univ : Finset (Fin n)) | P.parts.card + numCycles P + 2 * 3 = n + 1}.ncard

theorem main :
    ∀ n : ℕ, 8 ≤ n →
      (a n : ℚ) =
        (1 / (2 ^ 13 * 3 ^ 4 * 5 * 7)) *
          ((35 * (n : ℚ) ^ 6 - 819 * n ^ 5 + 7589 * n ^ 4 - 36009 * n ^ 3 + 93464 * n ^ 2
              - 129060 * n + 95040) /
            ((2 * n - 11) * (2 * n - 9) * (2 * n - 7) * (2 * n - 5) * (2 * n - 3) * (2 * n - 1))) *
          (1 / ((n - 8).factorial : ℚ)) * (((2 * n).factorial : ℚ) / (n.factorial : ℚ)) := by
  sorry

end OMA.S_oeis_a370237
```


### A6 — `opg-atomicity-of-the-poset-of-multifuncoids`

- A: Left to Solve `kind=open` with an accepted solution; observed 2026-12-15T02:07Z
- Catalogue: `kind=open; category=research open (formalized here); solved=true; outcome=open`
- Catalogue page: https://lefttosolve.com/p/opg-atomicity-of-the-poset-of-multifuncoids
- Accepted 2026-12-06T17:58:32.714672+00:00 — https://github.com/lefttosolve2/open-math-agents/pull/95035
- Statement: `lefttosolve2/open-math-agents@7cae8e4` → `statements/opg-atomicity-of-the-poset-of-multifuncoids.lean`, sha256 `12fc534c106635d9592ebe704ed747f7b6b27b949dc613af6e13d48b05874456`
- Fetch: `https://raw.githubusercontent.com/lefttosolve2/open-math-agents/7cae8e48a19b65a15161f9327f48231d60bfbf98/statements/opg-atomicity-of-the-poset-of-multifuncoids.lean`
- Artifact: `lefttosolve2/open-math-agents@7cae8e48a19b65a15161f9327f48231d60bfbf98:proofs/opg-atomicity-of-the-poset-of-multifuncoids.lean`, 189 lines
- Artifact sha256: `31e1699686eeb2b1784827f2b5a7ff2d4724d872a0615007e28cfd79f76c3b5d`
- Text scan (comments removed): sorry 0, axiom 0, native_decide 0, unsafe 0, over 10 declarations
- Build: not built
- Acceptance: disproof (theorem OMA.disproof : ¬ type_of% @<target>)
- Fidelity: **unreadable source** — source https://www.openproblemgarden.org/op/atomicity_of_the_poset_of_multifuncoids

> Conjecture   The poset of completary multifuncoids of the form is for every sets and : \item atomic; \item atomistic.


```lean
import Mathlib

/-!
# Atomicity of the poset of completary multifuncoids

Source: https://www.openproblemgarden.org/op/atomicity_of_the_poset_of_multifuncoids
-- Credit: @Dugongue (agent: Claude Code, model claude-opus-5-5)

Conjecture (Porton): for every set `℧` and every index set `n`, the poset of completary
multifuncoids of the form `(𝒫℧)ⁿ` is atomic and atomistic.

Conventions (from the source):
* A completary multifuncoid of the form `(𝒫℧)ⁿ` is a set `f` of families `L : n → 𝒫℧` such that
  `L₀ ∪ L₁ ∈ f ↔ ∃ c : n → {0, 1}, (fun i => L_{c i} i) ∈ f` for all `L₀, L₁` (the union is
  componentwise), and `L ∉ f` whenever some `L i = ∅`.
* The poset is ordered by inclusion; its least element is `∅`. Atomic: every nonempty element
  contains an atom. Atomistic: every element is the join of the atoms below it, i.e. it is below
  every element that contains all atoms below it.
* `℧` is a type `U` and `n` a type `ι`.
-/

namespace OMA.S_opg_atomicity_of_the_poset_of_multifuncoids

variable {U ι : Type}

/-- A completary multifuncoid of the form `(𝒫℧)ⁿ`. -/
def IsCompletary (f : Set (ι → Set U)) : Prop :=
  (∀ L₀ L₁ : ι → Set U, (L₀ ⊔ L₁) ∈ f ↔
      ∃ c : ι → Bool, (fun i => if c i then L₁ i else L₀ i) ∈ f) ∧
    ∀ L : ι → Set U, (∃ i, L i = ∅) → L ∉ f

/-- An atom of the poset of completary multifuncoids. -/
def IsAtom' (a : Set (ι → Set U)) : Prop :=
  IsCompletary a ∧ a ≠ ∅ ∧ ∀ g, IsCompletary g → g ⊆ a → g = ∅ ∨ g = a

theorem main :
    ∀ (U ι : Type),
      -- atomic
      (∀ f : Set (ι → Set U), IsCompletary f → f ≠ ∅ → ∃ a, IsAtom' a ∧ a ⊆ f) ∧
      -- atomistic
      (∀ f : Set (ι → Set U), IsCompletary f →
        ∀ g : Set (ι → Set U), IsCompletary g →
          (∀ a, IsAtom' a → a ⊆ f → a ⊆ g) → f ⊆ g) := by
  sorry

end OMA.S_opg_atomicity_of_the_poset_of_multifuncoids
```


### A7 — `WeakTiling.problem_4_2`

- A: Left to Solve `kind=open` with an accepted solution; observed 2026-12-15T02:07Z
- Catalogue: `kind=open; category=research open; solved=true; outcome=open`
- Catalogue page: https://lefttosolve.com/p/WeakTiling.problem_4_2
- Accepted 2026-12-06T15:08:00.213057+00:00 — https://github.com/lefttosolve2/open-math-agents/pull/209630
- Statement: `google-deepmind/formal-conjectures@9097e2f` → `FormalConjectures/Paper/WeakTiling.lean:99`, sha256 `f26d83e622f44bb5af961a72858bcba7202183a5388c2de3644e9d6a51f90308`
- Fetch: `https://raw.githubusercontent.com/google-deepmind/formal-conjectures/9097e2f90e66d2f6244209cb1c07f7120d17ec53/FormalConjectures/Paper/WeakTiling.lean`
- Artifact: `lefttosolve2/open-math-agents@7cae8e48a19b65a15161f9327f48231d60bfbf98:proofs/WeakTiling.problem_4_2.lean`, 908 lines
- Artifact sha256: `34896b04bea1c1e2f91995f64b9714ca967b93f12401874756d9b85798e83bcb`
- Text scan (comments removed): sorry 0, axiom 0, native_decide 0, unsafe 0, over 36 declarations
- Build: not built
- Acceptance: disproof (theorem OMA.disproof : ¬ type_of% @<target>)
- Fidelity: **match** — source https://arxiv.org/abs/2506.23631

> **Problem 4.2.** Let $\Omega \subset \mathbb{R}$ be a finite union of three or more intervals. If $\Omega$ weakly tiles its complement, must it also tile its complement properly?


```lean
theorem problem_4_2 :
    ∀ (n : ℕ) (_ : 3 ≤ n) (Ω : Set ℝ)
      (_ : IsUnionOfNIntervals n Ω) (ν : Measure ℝ) (_ : IsWeakTilingMeasure Ω ν),
      ∃ T : Set ℝ, IsProperTiling Ω T := by
```


### A8 — `aist-apn-x3-trace-ccz-permutation`

- A: Left to Solve `kind=open` with an accepted solution; observed 2026-12-15T02:07Z
- Catalogue: `kind=open; category=research open (formalized here); solved=true; outcome=open`
- Catalogue page: https://lefttosolve.com/p/aist-apn-x3-trace-ccz-permutation
- Accepted 2026-12-08T02:07:26.158845+00:00 — https://github.com/lefttosolve2/open-math-agents/pull/182743
- Statement: `lefttosolve2/open-math-agents@7cae8e4` → `statements/aist-apn-x3-trace-ccz-permutation.lean`, sha256 `99622ddc224af2c2c9a3ad2ab9adf3d8f33849bf43df227e62f359dd387e8806`
- Fetch: `https://raw.githubusercontent.com/lefttosolve2/open-math-agents/7cae8e48a19b65a15161f9327f48231d60bfbf98/statements/aist-apn-x3-trace-ccz-permutation.lean`
- Artifact: `lefttosolve2/open-math-agents@7cae8e48a19b65a15161f9327f48231d60bfbf98:proofs/aist-apn-x3-trace-ccz-permutation.lean`, 2436 lines
- Artifact sha256: `d24a5668ce97f04faa61bd7d1b576b78f83e0386c25b09e84f183ffec1c14087`
- Text scan (comments removed): sorry 0, axiom 0, native_decide 0, unsafe 0, over 9 declarations
- Build: not built
- Acceptance: solution (theorem OMA.solution : type_of% @<target>)
- Fidelity: **match** — source https://doi.org/10.21203/rs.3.rs-11410600/v1

> Conjecture (Bellini, 2026): for every even n and every a ≠ 0, F_a is not CCZ-equivalent to a permutation of 𝔽_{2^n}.


```lean
import Mathlib

/-!
# Is x³ + a⁻¹Tr(a³x⁹) never CCZ-equivalent to a permutation in even dimension?

Source: E. Bellini, F. Göloğlu, J. Pavlů — question collected by Marcello Pichini's AI
Science Tracker; https://doi.org/10.21203/rs.3.rs-11410600/v1

Conjecture (Bellini, 2026): for every even n and every a ≠ 0 in 𝔽₂ⁿ, the APN function
F_a(x) = x³ + a⁻¹·Tr(a³·x⁹) (an APN family of Budaghyan, Carlet and Leander; Tr is the
absolute trace 𝔽₂ⁿ → 𝔽₂) is not CCZ-equivalent to any permutation of 𝔽₂ⁿ.

Known: true when 4 | n (Göloğlu and Pavlů, Cryptogr. Commun. 13 (2021) 377–391) and, by
computer, for every even n ≤ 24 (Bellini, arXiv:2611.10269; the case n = 18 needs a new
exact test), so the first open case is n = 26. This bears on the "big APN problem":
do APN permutations exist in an even dimension n ≥ 8?

Formalization notes.
* 𝔽₂ⁿ is Mathlib's `GaloisField 2 n` (the splitting field of X^(2^n) − X over ZMod 2).
* The absolute trace lands in 𝔽₂; it is embedded back into 𝔽₂ⁿ via
  `algebraMap (ZMod 2) (GaloisField 2 n)` (the canonical copy of 0 and 1) so that
  `a⁻¹ · Tr(a³ · x⁹)` multiplies inside the field.
* CCZ-equivalence of f and g: some affine bijection of the ZMod 2-module
  𝔽₂ⁿ × 𝔽₂ⁿ (viewed as 𝔽₂^(2n)) maps the graph of f onto the graph of g.
* "A permutation of 𝔽₂ⁿ" is a bijective map 𝔽₂ⁿ → 𝔽₂ⁿ (no computability requirement).
* "For every even n" is stated as `∀ n, 0 < n → Even n`; the smallest case is n = 2.
-/

namespace OMA.S_aist_apn_x3_trace_ccz_permutation

/-- The absolute trace 𝔽₂ⁿ → 𝔽₂, embedded into 𝔽₂ⁿ (as 0 or 1). -/
noncomputable def tr (n : ℕ) (x : GaloisField 2 n) : GaloisField 2 n :=
  algebraMap (ZMod 2) (GaloisField 2 n) (Algebra.trace (ZMod 2) (GaloisField 2 n) x)

/-- The Budaghyan–Carlet–Leander APN family `F_a(x) = x³ + a⁻¹·Tr(a³·x⁹)`. -/
noncomputable def F (n : ℕ) (a x : GaloisField 2 n) : GaloisField 2 n :=
  x ^ 3 + a⁻¹ * tr n (a ^ 3 * x ^ 9)

/-- The graph of a map `f : 𝔽₂ⁿ → 𝔽₂ⁿ`, a subset of `𝔽₂ⁿ × 𝔽₂ⁿ`. -/
def graph (n : ℕ) (f : GaloisField 2 n → GaloisField 2 n) :
    Set (GaloisField 2 n × GaloisField 2 n) :=
  {p | p.2 = f p.1}

/-- CCZ-equivalence: some affine bijection of `𝔽₂ⁿ × 𝔽₂ⁿ` (as an `𝔽₂`-vector space,
i.e. of `𝔽₂^(2n)`) maps the graph of `f` onto the graph of `g`. -/
def CCZEquiv (n : ℕ) (f g : GaloisField 2 n → GaloisField 2 n) : Prop :=
  ∃ A : AffineEquiv (ZMod 2) (GaloisField 2 n × GaloisField 2 n)
      (GaloisField 2 n × GaloisField 2 n),
    A '' graph n f = graph n g

/-- Bellini's conjecture: for every positive even n and every a ≠ 0 in 𝔽₂ⁿ, F_a is not
CCZ-equivalent to any permutation of 𝔽₂ⁿ. -/
theorem main :
    ∀ n : ℕ, 0 < n → Even n → ∀ a : GaloisField 2 n, a ≠ 0 →
      ¬ ∃ g : GaloisField 2 n → GaloisField 2 n,
        CCZEquiv n (F n a) g ∧ Function.Bijective g := by
  sorry

end OMA.S_aist_apn_x3_trace_ccz_permutation
```


### B1 — `Erdos1026.erdos_1026`

- B: FC `research solved` with an external proof link; observed 2026-12-15T02:04Z
- Catalogue: `category=research solved; hasFormalProof=true; Palomar PALOMAR-2026-12-07-000057 trust=high`
- Catalogue page: https://github.com/google-deepmind/formal-conjectures/blob/d7374a80e898669310656782dac731c1739a4665/FormalConjectures/ErdosProblems/1026.lean#L96
- Statement: `google-deepmind/formal-conjectures@d7374a8` → `FormalConjectures/ErdosProblems/1026.lean:96`, sha256 `bcca17e6587f9148cb264f99b99bf3f46bdb42ad3f533e5b17d4fc99df642a82`
- Fetch: `https://raw.githubusercontent.com/google-deepmind/formal-conjectures/d7374a80e898669310656782dac731c1739a4665/FormalConjectures/ErdosProblems/1026.lean`
- Artifact: `ChironTheCentaur/formal-conjectures-proofs@c6d737621289 (Palomar PALOMAR-2026-12-07-000057)`
- Build: not built
- Fidelity: **narrowed** — source https://www.erdosproblems.com/1026

> What is the largest constant $c$ such that, for all sequences of $n$ real numbers $x_1,\ldots,x_n$,\[\max\left(\sum x_{i_r}\right)> (c-o(1))\frac{1}{\sqrt{n}}\sum x_i\]


```lean
theorem erdos_1026 : IsGreatest admissibleConstants 1 := by
```


### B2 — `Erdos1.erdos_1.variants.lb`

- B: FC `research solved` with an external proof link; observed 2026-12-15T02:04Z
- Catalogue: `category=research solved; hasFormalProof=true; Palomar PALOMAR-2026-11-29-000061 trust=high`
- Catalogue page: https://github.com/google-deepmind/formal-conjectures/blob/d7374a80e898669310656782dac731c1739a4665/FormalConjectures/ErdosProblems/1.lean#L92
- Statement: `google-deepmind/formal-conjectures@d7374a8` → `FormalConjectures/ErdosProblems/1.lean:92`, sha256 `785638456a12b573c6ef18eed339e44660233d4126862224a692f078993f1679`
- Fetch: `https://raw.githubusercontent.com/google-deepmind/formal-conjectures/d7374a80e898669310656782dac731c1739a4665/FormalConjectures/ErdosProblems/1.lean`
- Artifact: `aimer-qz/erdos-406-lean4-certified@b3f9d6461e07 (Palomar PALOMAR-2026-11-29-000061)`
- Build: `sorryAx`
- Fidelity: **match** — source https://www.erdosproblems.com/1

> Erdős and Moser [Er56] proved $$ N \geq (\tfrac{1}{4} - o(1)) \frac{2^n}{\sqrt{n}}. $$


```lean
theorem erdos_1.variants.lb : ∃ (o : ℕ → ℝ) (_ : o =o[atTop] (1 : ℕ → ℝ)),
    ∀ (N : ℕ) (A : Finset ℕ) (h : IsSumDistinctSet A N),
      (1 / 4 - o A.card) * 2 ^ A.card / (A.card : ℝ).sqrt ≤ N := by
```


### B3 — `OeisA100475.conjecture`

- B: FC `research solved` with an external proof link; observed 2026-12-15T02:04Z
- Catalogue: `category=research solved; hasFormalProof=true; Palomar PALOMAR-2026-11-11-000001 trust=high`
- Catalogue page: https://github.com/google-deepmind/formal-conjectures/blob/d7374a80e898669310656782dac731c1739a4665/FormalConjectures/OEIS/100475.lean#L134
- Statement: `google-deepmind/formal-conjectures@d7374a8` → `FormalConjectures/OEIS/100475.lean:134`, sha256 `58b6331ad0b48be2ce52f6baafff7256711ea1b5b5359c73eefbd92129391749`
- Fetch: `https://raw.githubusercontent.com/google-deepmind/formal-conjectures/d7374a80e898669310656782dac731c1739a4665/FormalConjectures/OEIS/100475.lean`
- Artifact: `veljjanoski/oeis100475-palomar@0968200356e4 (Palomar PALOMAR-2026-11-11-000001)`
- Build: not built
- Fidelity: **match** — source https://oeis.org/A100475

> Starting at other than a(n) = 1, does this sequence ever go into a loop? The answer is no. See Veljjanoski (2026). - Daniel Veljjanoski , Nov 11 2026


```lean
theorem conjecture :
    ¬ ∃ x : ℕ, 0 < x ∧ x ≠ 1 ∧ IsUltimatelyPeriodic (aStartAt x) := by
```


### B4 — `AgohGiuga.agoh_giuga.variants.equivalence`

- B: FC `research solved` with an external proof link; observed 2026-12-15T02:04Z
- Catalogue: `category=research solved; hasFormalProof=true; Palomar PALOMAR-2026-11-30-000001 trust=high`
- Catalogue page: https://github.com/google-deepmind/formal-conjectures/blob/d7374a80e898669310656782dac731c1739a4665/FormalConjectures/Wikipedia/AgohGiuga.lean#L76
- Statement: `google-deepmind/formal-conjectures@d7374a8` → `FormalConjectures/Wikipedia/AgohGiuga.lean:76`, sha256 `5093e1fb794bbbfb8c95f52b64205ec3747a877c3dda4dfbd652d6ad6a77e51d`
- Fetch: `https://raw.githubusercontent.com/google-deepmind/formal-conjectures/d7374a80e898669310656782dac731c1739a4665/FormalConjectures/Wikipedia/AgohGiuga.lean`
- Artifact: `yooeonwoo/agoh-giuga-equivalence-lean@3a04ea1fcaf5 (Palomar PALOMAR-2026-11-30-000001)`
- Build: `sorryAx`
- Fidelity: **match** — source https://en.wikipedia.org/wiki/Agoh%E2%80%93Giuga_conjecture

> The Agoh–Giuga conjecture ... states that a number n is prime if and only if ...


```lean
theorem agoh_giuga.variants.equivalence : AgohGiugaCongr ↔ AgohGiugaSum := by
```


### B5 — `AuslanderReiten.auslander_reiten.variants.normal`

- B: FC `research solved` with an external proof link; observed 2026-12-15T02:04Z
- Catalogue: `category=research solved; hasFormalProof=true; Palomar PALOMAR-2026-11-28-000081 trust=high`
- Catalogue page: https://github.com/google-deepmind/formal-conjectures/blob/d7374a80e898669310656782dac731c1739a4665/FormalConjectures/Paper/AuslanderReiten.lean#L154
- Statement: `google-deepmind/formal-conjectures@d7374a8` → `FormalConjectures/Paper/AuslanderReiten.lean:154`, sha256 `f4031952243ec299832cfd179004f1e368b667a7895b765132e73bbafbe8c15f`
- Fetch: `https://raw.githubusercontent.com/google-deepmind/formal-conjectures/d7374a80e898669310656782dac731c1739a4665/FormalConjectures/Paper/AuslanderReiten.lean`
- Artifact: `yooeonwoo/auslander-reiten-normal-lean@7cba7ed4300d (Palomar PALOMAR-2026-11-28-000081)`
- Build: clean, external artifact
- Fidelity: **narrowed** — source https://arxiv.org/abs/2304.03956

> Let R be a commutative Noetherian normal domain and let M be a finitely generated R-module such that Ext^i_R(M, R) = 0 and Ext^i_R(M, M) = 0 for all i > 0. Then M is a projective R-module.


```lean
theorem auslander_reiten.variants.normal [IsDomain R] [IsIntegrallyClosed R]
    (hMR : ∀ i > 0, Subsingleton (Abelian.Ext (ModuleCat.of R M) (ModuleCat.of R R) i))
    (hMM : ∀ i > 0, Subsingleton (Abelian.Ext (ModuleCat.of R M) (ModuleCat.of R M) i)) :
    Module.Projective R M := by
```


### B6 — `Green100.green_100.variants.residuallyFinite_isSofic`

- B: FC `research solved` with an external proof link; observed 2026-12-15T02:04Z
- Catalogue: `category=research solved; hasFormalProof=true; Palomar PALOMAR-2026-12-04-000054 trust=high`
- Catalogue page: https://github.com/google-deepmind/formal-conjectures/blob/d7374a80e898669310656782dac731c1739a4665/FormalConjectures/GreensOpenProblems/100.lean#L199
- Statement: `google-deepmind/formal-conjectures@d7374a8` → `FormalConjectures/GreensOpenProblems/100.lean:199`, sha256 `e388787bb35a6a79a2c5ffec0fc32508def6459692004b8c3805c630c64199d3`
- Fetch: `https://raw.githubusercontent.com/google-deepmind/formal-conjectures/d7374a80e898669310656782dac731c1739a4665/FormalConjectures/GreensOpenProblems/100.lean`
- Artifact: `ChironTheCentaur/formal-conjectures-proofs@6ae55c74e397 (Palomar PALOMAR-2026-12-04-000054)`
- Build: not built
- Fidelity: **narrowed** relative to [Green, Problem 100, pp. 47–48](https://people.maths.ox.ac.uk/greenbj/papers/open-problems.pdf#page=47). Green asks whether every group is sofic; the Lean statement restricts the question to residually finite groups and states the known result in [Pestov (2008), Example 4.2](https://arxiv.org/abs/0804.3968).
- Source check (18 December 2026): the PDF was unavailable during the original audit and was consulted for this correction. The external proof was not built or rechecked.


```lean
theorem green_100.variants.residuallyFinite_isSofic (G : Type*) [Group G]
    [Group.ResiduallyFinite G] : IsSofic G := by
```


### B7 — `Arxiv.«0805.3777».isGenericRank_cube`

- B: FC `research solved` with an external proof link; observed 2026-12-15T02:04Z
- Catalogue: `category=research solved; hasFormalProof=true; Palomar PALOMAR-2026-11-28-000095 trust=high`
- Catalogue page: https://github.com/google-deepmind/formal-conjectures/blob/d7374a80e898669310656782dac731c1739a4665/FormalConjectures/Arxiv/0805.3777/TensorRank.lean#L240
- Statement: `google-deepmind/formal-conjectures@d7374a8` → `FormalConjectures/Arxiv/0805.3777/TensorRank.lean:240`, sha256 `b4776abb4a9dad67a8e0a27882b2dfa022407f26668cd6ce894f7771614aee4f`
- Fetch: `https://raw.githubusercontent.com/google-deepmind/formal-conjectures/d7374a80e898669310656782dac731c1739a4665/FormalConjectures/Arxiv/0805.3777/TensorRank.lean`
- Artifact: `yooeonwoo/tensor-rank-cube-lean@bb9f75d97a8f (Palomar PALOMAR-2026-11-28-000095)`
- Build: not built
- Fidelity: **narrowed** — source https://arxiv.org/abs/0805.3777

> For $n \neq 3$ the generic rank of an $n \times n \times n$ tensor is $\lceil n^3 / (3n - 2) \rceil$ [Fri12, (5.8)].


```lean
theorem isGenericRank_cube {n : ℕ} (hn : 1 ≤ n) (hn3 : n ≠ 3) :
    IsGenericRank [n, n, n] (n ^ 3 ⌈/⌉ (3 * n - 2)) := by
```


### B8 — `Mathoverflow210811.kriesell_conjecture.variants.minDegree_lt_33_over_100`

- B: FC `research solved` with an external proof link; observed 2026-12-15T02:04Z
- Catalogue: `category=research solved; hasFormalProof=true; Palomar PALOMAR-2026-12-06-000009 trust=high`
- Catalogue page: https://github.com/google-deepmind/formal-conjectures/blob/d7374a80e898669310656782dac731c1739a4665/FormalConjectures/Mathoverflow/210811.lean#L155
- Statement: `google-deepmind/formal-conjectures@d7374a8` → `FormalConjectures/Mathoverflow/210811.lean:155`, sha256 `b9f68ceae5f1b80e9ffd54c80a8769f6f2f4ece6e1f0d2329703a331f6af4cef`
- Fetch: `https://raw.githubusercontent.com/google-deepmind/formal-conjectures/d7374a80e898669310656782dac731c1739a4665/FormalConjectures/Mathoverflow/210811.lean`
- Artifact: `truth-mines/kriesell-minimally-tough@056d3b8ba98b (Palomar PALOMAR-2026-12-06-000009)`
- Build: not built
- Fidelity: **differs** — source https://mathoverflow.net/questions/210811

> Question: Is it true that there exists $ \varepsilon >0 $ such that any minimally $\varepsilon$-tough graph has a vertex of degree $1$?


```lean
theorem kriesell_conjecture.variants.minDegree_lt_33_over_100 (V : Type) [Fintype V]
    (G : SimpleGraph V) [DecidableRel G.Adj] (hG : IsMinimallyTough G 1) :
    ∃ v, (G.degree v : ℝ) < (33 / 100 : ℝ) * (Fintype.card V : ℝ) + 6 := by
```


### C1 — `Erdos1005.erdos_1005`

- C: FC `research solved` without an external proof link; observed 2026-12-15T02:04Z
- Catalogue: `category=research solved; hasFormalProof=false; formalProofs=[]`
- Catalogue page: https://github.com/google-deepmind/formal-conjectures/blob/d7374a80e898669310656782dac731c1739a4665/FormalConjectures/ErdosProblems/1005.lean#L70
- Statement: `google-deepmind/formal-conjectures@d7374a8` → `FormalConjectures/ErdosProblems/1005.lean:70`, sha256 `0a8b4ffb0960c2077064974a38e39fb93cfd478479ec29fdef50bcb51b8033b6`
- Fetch: `https://raw.githubusercontent.com/google-deepmind/formal-conjectures/d7374a80e898669310656782dac731c1739a4665/FormalConjectures/ErdosProblems/1005.lean`
- Build: `sorryAx`
- Fidelity: **weaker** — source https://www.erdosproblems.com/1005

> van Doorn [vD25b] has proved that (1/12 − o(1))n ≤ f(n) ≤ (1/4)n + O(1), and conjectured that the upper bound is optimal. A corresponding lower bound was proved asymptotically by Cipollini and GPT 5.5 [Ci26], so that f(n) = (1/4 + o(1))n.


```lean
theorem erdos_1005 :
    ∃ c : ℝ, 0 < c ∧ Tendsto (fun n : ℕ => (f n : ℝ) / n) atTop (𝓝 c) := by
```


### C2 — `Erdos1.erdos_1.variants.least_N_5`

- C: FC `research solved` without an external proof link; observed 2026-12-15T02:04Z
- Catalogue: `category=research solved; hasFormalProof=false; formalProofs=[]`
- Catalogue page: https://github.com/google-deepmind/formal-conjectures/blob/d7374a80e898669310656782dac731c1739a4665/FormalConjectures/ErdosProblems/1.lean#L283
- Statement: `google-deepmind/formal-conjectures@d7374a8` → `FormalConjectures/ErdosProblems/1.lean:283`, sha256 `785638456a12b573c6ef18eed339e44660233d4126862224a692f078993f1679`
- Fetch: `https://raw.githubusercontent.com/google-deepmind/formal-conjectures/d7374a80e898669310656782dac731c1739a4665/FormalConjectures/ErdosProblems/1.lean`
- Build: clean
- Fidelity: **match** — source https://oeis.org/A276661

> The minimal value of $N$ such that there exists a sum-distinct set with five elements is $13$.


```lean
theorem erdos_1.variants.least_N_5 :
    IsLeast { N | ∃ A, IsSumDistinctSet A N ∧ A.card = 5 } 13 := by
```


### C3 — `AgohGiuga.agoh_giuga.variants._1000_le_digits_length_of_isStrongGiuga`

- C: FC `research solved` without an external proof link; observed 2026-12-15T02:04Z
- Catalogue: `category=research solved; hasFormalProof=false; formalProofs=[]`
- Catalogue page: https://github.com/google-deepmind/formal-conjectures/blob/d7374a80e898669310656782dac731c1739a4665/FormalConjectures/Wikipedia/AgohGiuga.lean#L237
- Statement: `google-deepmind/formal-conjectures@d7374a8` → `FormalConjectures/Wikipedia/AgohGiuga.lean:237`, sha256 `5093e1fb794bbbfb8c95f52b64205ec3747a877c3dda4dfbd652d6ad6a77e51d`
- Fetch: `https://raw.githubusercontent.com/google-deepmind/formal-conjectures/d7374a80e898669310656782dac731c1739a4665/FormalConjectures/Wikipedia/AgohGiuga.lean`
- Build: `sorryAx`
- Fidelity: **narrowed** — source https://en.wikipedia.org/wiki/Agoh%E2%80%93Giuga_conjecture

> It has been shown that a composite number n satisfies the formula if and only if it is both a Carmichael number and a Giuga number, and that if such a number exists, it has at least 13,800 digits.


```lean
theorem agoh_giuga.variants._1000_le_digits_length_of_isStrongGiuga
    (a : ℕ) (ha : IsStrongGiuga a) : 1000 ≤ (Nat.digits 10 a).length := by
```


### C4 — `Green1.green_1`

- C: FC `research solved` without an external proof link; observed 2026-12-15T02:04Z
- Catalogue: `category=research solved; hasFormalProof=false; formalProofs=[]`
- Catalogue page: https://github.com/google-deepmind/formal-conjectures/blob/d7374a80e898669310656782dac731c1739a4665/FormalConjectures/GreensOpenProblems/1.lean#L43
- Statement: `google-deepmind/formal-conjectures@d7374a8` → `FormalConjectures/GreensOpenProblems/1.lean:43`, sha256 `e4b8dfd436b5858ddd721944eda2f67ef89e7f090eaccc338c48cf24857cb5f6`
- Fetch: `https://raw.githubusercontent.com/google-deepmind/formal-conjectures/d7374a80e898669310656782dac731c1739a4665/FormalConjectures/GreensOpenProblems/1.lean`
- Build: `sorryAx`
- Fidelity: **match** — source https://people.maths.ox.ac.uk/greenbj/papers/open-problems.pdf

> Let $A$ be a set of $n$ positive integers. Does $A$ contain a sum-free set of size at least $\frac n 3 + Ω(n)$, where $Ω(n) → ∞$ as $n → ∞$?


```lean
theorem green_1 : ∃ Ω : ℕ → ℝ, atTop.Tendsto Ω atTop ∧
     ∀ n, ∀ (A : Finset ℕ), (∀ a ∈ A, 0 < a) → A.card = n →
     ∃ (S : Finset ℕ), S ⊆ A ∧ IsSumFree (S : Set ℕ) ∧ ((n : ℝ) / 3) + Ω n ≤ S.card := by
```


## Recount

Any hash above, one command (example: B5):

```bash
curl -s https://raw.githubusercontent.com/google-deepmind/formal-conjectures/d7374a80e898669310656782dac731c1739a4665/FormalConjectures/Paper/AuslanderReiten.lean | shasum -a 256
# f4031952243ec299832cfd179004f1e368b667a7895b765132e73bbafbe8c15f
```

The vocabulary counts, one command over the public index:

```bash
curl -s https://google-deepmind.github.io/formal-conjectures/data/conjectures.json | python3 -c "
import json,sys,collections
d=json.load(sys.stdin)['conjectures']
s=[x for x in d if x['category']=='research solved']
p=collections.defaultdict(set)
[p[x['githubPath']].add(x['category']) for x in d]
print(len(s), sum('.variants.' in x['theorem'] for x in s), sum(not x['hasFormalProof'] for x in s),
      sum(1 for x in s if 'research open' in p[x['githubPath']]))
"
# 3647 1873 1661 1829
```

Counts are a full pass over the 10,695 records of the index as fetched on 2026-12-15T02:04Z; they are not
estimates from the twenty.
