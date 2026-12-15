import Mathlib

namespace Bounty

/-- **Erdős–Szekeres without the distinctness hypothesis.** Any sequence of `(r-1)*(s-1)+1`
integers — ties allowed — has a non-decreasing subsequence of length `r` or a strictly decreasing
subsequence of length `s`. The strict/strict version of the theorem is false here: a constant
sequence has neither. -/
theorem target : ∀ (n : ℕ) (f : Fin n → ℤ), ∀ r s : ℕ, 2 ≤ r → 2 ≤ s → (r - 1) * (s - 1) < n →
    (∃ S : Finset (Fin n), S.card = r ∧ ∀ x ∈ S, ∀ y ∈ S, x < y → f x ≤ f y) ∨
    (∃ S : Finset (Fin n), S.card = s ∧ ∀ x ∈ S, ∀ y ∈ S, x < y → f y < f x) := by
  sorry

end Bounty
