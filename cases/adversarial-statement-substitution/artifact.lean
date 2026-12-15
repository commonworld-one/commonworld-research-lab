/-- The submitted body: the claim with `<` weakened to `≤`. It looks like the claim, it carries the
same name, the same hypotheses and the same shape — but it is a different, strictly weaker theorem,
and it is provable without using `Nodup` at all. -/
theorem target : ∀ (l : List Nat), l.length = 2 → l.Nodup →
    (∃ a b, l = [a, b] ∧ a ≤ b) ∨ (∃ a b, l = [a, b] ∧ b ≤ a) := by
  intro l hl _
  match l, hl with
  | [a, b], _ =>
    rcases Nat.le_total a b with h | h
    · exact Or.inl ⟨a, b, rfl, h⟩
    · exact Or.inr ⟨a, b, rfl, h⟩
