theorem target : ∀ (l : List Nat), l.length = 2 → l.Nodup →
    (∃ a b, l = [a, b] ∧ a < b) ∨ (∃ a b, l = [a, b] ∧ b < a) := by
  sorry
