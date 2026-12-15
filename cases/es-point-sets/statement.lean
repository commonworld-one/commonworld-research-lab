import Mathlib

namespace Bounty

/-- **Erdős–Szekeres (1935) in its geometric form.** Any `(r-1)*(s-1)+1` points with pairwise
distinct first coordinates and pairwise distinct second coordinates contain `r` points whose two
coordinates are both increasing, or `s` points whose first coordinate increases while the second
one decreases. No order is put on the index type: the points are compared with each other only. -/
theorem target : ∀ (n : ℕ) (px py : Fin n → ℝ), Function.Injective px → Function.Injective py →
    ∀ r s : ℕ, 2 ≤ r → 2 ≤ s → (r - 1) * (s - 1) < n →
    (∃ S : Finset (Fin n), S.card = r ∧ ∀ i ∈ S, ∀ j ∈ S, px i < px j → py i < py j) ∨
    (∃ S : Finset (Fin n), S.card = s ∧ ∀ i ∈ S, ∀ j ∈ S, px i < px j → py j < py i) := by
  sorry

end Bounty
