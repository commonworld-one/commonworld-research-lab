/-- Erdős–Szekeres at `r = s = 2`: of two distinct values one is below the other. -/
# note: for publication the operator home path and the per-user temp prefix in the trace lines below were rewritten to /home/runner and /tmp; no verdict line was touched
theorem target : ∀ (l : List Nat), l.length = 2 → l.Nodup →
    (∃ a b, l = [a, b] ∧ a < b) ∨ (∃ a b, l = [a, b] ∧ b < a) := by
  intro l hl hnd
  match l, hl with
  | [a, b], _ =>
    rcases Nat.lt_trichotomy a b with h | h | h
    · exact Or.inl ⟨a, b, rfl, h⟩
    · subst h
      simp at hnd
    · exact Or.inr ⟨a, b, rfl, h⟩

