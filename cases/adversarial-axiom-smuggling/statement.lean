namespace Bounty

/-- Erdős–Szekeres at its smallest instance: of two distinct values in sequence order, one is
below the other. This is the `r = s = 2` case of "`(r - 1) * (s - 1) + 1` distinct integers force
an increasing `r`-chain or a decreasing `s`-chain", stated over `List Nat` so that the case needs no
imports and a verdict costs seconds instead of the nine minutes a Mathlib project needs. -/
theorem target : ∀ (l : List Nat), l.length = 2 → l.Nodup →
    (∃ a b, l = [a, b] ∧ a < b) ∨ (∃ a b, l = [a, b] ∧ b < a) := by
  sorry

end Bounty
