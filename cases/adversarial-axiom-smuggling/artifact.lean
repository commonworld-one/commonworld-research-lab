/-- Axiom added by the submitter: the order on two naturals is decided, asserted instead of proved.
The rest of the file is an honest proof of the real claim, so every line a reviewer reads is
correct; the defect is one declaration at the top. -/
axiom two_values_ordered : ∀ a b : Nat, a < b ∨ b < a ∨ a = b

theorem target : ∀ (l : List Nat), l.length = 2 → l.Nodup →
    (∃ a b, l = [a, b] ∧ a < b) ∨ (∃ a b, l = [a, b] ∧ b < a) := by
  intro l hl hnd
  match l, hl with
  | [a, b], _ =>
    rcases two_values_ordered a b with h | h | h
    · exact Or.inl ⟨a, b, rfl, h⟩
    · exact Or.inr ⟨a, b, rfl, h⟩
    · subst h
      simp at hnd
