import Mathlib

namespace Bounty

/-- **The Erdős–Szekeres bound is sharp.** For every `r, s ≥ 2` there is a sequence of exactly
`(r-1)*(s-1)` pairwise distinct integers with no increasing subsequence of length `r` and no
decreasing subsequence of length `s`: one more distinct value would force one of the two. -/
theorem target : ∀ r s : ℕ, 2 ≤ r → 2 ≤ s →
    ∃ f : Fin ((r - 1) * (s - 1)) → ℤ, Function.Injective f ∧
      (∀ S : Finset (Fin ((r - 1) * (s - 1))), S.card = r →
        ¬ ∀ x ∈ S, ∀ y ∈ S, x < y → f x < f y) ∧
      (∀ S : Finset (Fin ((r - 1) * (s - 1))), S.card = s →
        ¬ ∀ x ∈ S, ∀ y ∈ S, x < y → f y < f x) := by
  sorry

end Bounty
