import Mathlib

namespace Bounty

theorem target : ∀ (n : ℕ) (f : Fin n → ℤ), Function.Injective f → ∀ r s : ℕ, 2 ≤ r → 2 ≤ s →
    (r - 1) * (s - 1) < n →
    (∃ S : Finset (Fin n), S.card = r ∧ ∀ x ∈ S, ∀ y ∈ S, x < y → f x < f y) ∨
    (∃ S : Finset (Fin n), S.card = s ∧ ∀ x ∈ S, ∀ y ∈ S, x < y → f y < f x) := by
  sorry

end Bounty
