namespace ErdosSzekeresTight

open Finset

/-- The extremal sequence of length `(r-1)*(s-1)`: `r-1` blocks of `s-1` values, rising from block
to block and falling inside a block. The value is `block * (s-1) + ((s-1) - column)`, with the block
and the column read back from the index by division and remainder, so the index that orders the
sequence also names its block. -/
noncomputable def val (r s : ℕ) (i : Fin ((r - 1) * (s - 1))) : ℤ :=
  (((i : ℕ) / (s - 1) : ℕ) : ℤ) * ((s - 1 : ℕ) : ℤ) +
    (((s - 1 : ℕ) : ℤ) - (((i : ℕ) % (s - 1) : ℕ) : ℤ))

lemma block_pos {s : ℕ} (hs : 2 ≤ s) : 0 < s - 1 := by omega

lemma div_lt (r s : ℕ) (hs : 2 ≤ s) (i : Fin ((r - 1) * (s - 1))) :
    (i : ℕ) / (s - 1) < r - 1 := by
  have hi : (i : ℕ) < (s - 1) * (r - 1) := by
    calc (i : ℕ) < (r - 1) * (s - 1) := i.2
      _ = (s - 1) * (r - 1) := Nat.mul_comm _ _
  exact Nat.div_lt_of_lt_mul hi

lemma mod_lt (r s : ℕ) (hs : 2 ≤ s) (i : Fin ((r - 1) * (s - 1))) :
    (i : ℕ) % (s - 1) < s - 1 :=
  Nat.mod_lt _ (block_pos hs)

/-- A later block always holds larger values. -/
lemma val_lt_of_div_lt (r s : ℕ) (hs : 2 ≤ s) {i j : Fin ((r - 1) * (s - 1))}
    (h : (i : ℕ) / (s - 1) < (j : ℕ) / (s - 1)) : val r s i < val r s j := by
  have hc : 0 < s - 1 := block_pos hs
  have hi : (i : ℕ) % (s - 1) + 1 ≤ s - 1 := Nat.mod_lt _ hc
  have hj : (j : ℕ) % (s - 1) + 1 ≤ s - 1 := Nat.mod_lt _ hc
  have hdiv : (((i : ℕ) / (s - 1) : ℕ) : ℤ) + 1 ≤ (((j : ℕ) / (s - 1) : ℕ) : ℤ) := by
    have h' : (i : ℕ) / (s - 1) + 1 ≤ (j : ℕ) / (s - 1) := h
    exact_mod_cast h'
  have hbi : (0 : ℤ) ≤ (((i : ℕ) % (s - 1) : ℕ) : ℤ) := Int.natCast_nonneg _
  have hbj : (((j : ℕ) % (s - 1) : ℕ) : ℤ) + 1 ≤ ((s - 1 : ℕ) : ℤ) := by
    have h' : (j : ℕ) % (s - 1) + 1 ≤ s - 1 := hj
    exact_mod_cast h'
  have hz : (0 : ℤ) < ((s - 1 : ℕ) : ℤ) := by
    have h' : 0 < s - 1 := hc
    exact_mod_cast h'
  unfold val
  nlinarith

/-- Inside one block the values fall: a later column holds a smaller value. -/
lemma val_lt_of_div_eq_of_mod_lt (r s : ℕ) (hs : 2 ≤ s) {i j : Fin ((r - 1) * (s - 1))}
    (h : (i : ℕ) / (s - 1) = (j : ℕ) / (s - 1))
    (hm : (i : ℕ) % (s - 1) < (j : ℕ) % (s - 1)) : val r s j < val r s i := by
  have hdiv : (((i : ℕ) / (s - 1) : ℕ) : ℤ) = (((j : ℕ) / (s - 1) : ℕ) : ℤ) := by rw [h]
  have hmod : (((i : ℕ) % (s - 1) : ℕ) : ℤ) < (((j : ℕ) % (s - 1) : ℕ) : ℤ) := by
    exact_mod_cast hm
  unfold val
  nlinarith

/-- The sequence has no repeats: different indices carry different values. -/
lemma val_injective (r s : ℕ) (hr : 2 ≤ r) (hs : 2 ≤ s) : Function.Injective (val r s) := by
  intro i j hij
  have hc : 0 < s - 1 := block_pos hs
  have key : ∀ a b : Fin ((r - 1) * (s - 1)), (a : ℕ) < (b : ℕ) → val r s a ≠ val r s b := by
    intro a b hab
    have h1 : (a : ℕ) = (s - 1) * ((a : ℕ) / (s - 1)) + (a : ℕ) % (s - 1) :=
      (Nat.div_add_mod _ _).symm
    have h2 : (b : ℕ) = (s - 1) * ((b : ℕ) / (s - 1)) + (b : ℕ) % (s - 1) :=
      (Nat.div_add_mod _ _).symm
    rcases lt_trichotomy ((a : ℕ) / (s - 1)) ((b : ℕ) / (s - 1)) with h | h | h
    · exact ne_of_lt (val_lt_of_div_lt r s hs h)
    · have hm : (a : ℕ) % (s - 1) < (b : ℕ) % (s - 1) := by
        have hlt : (a : ℕ) < (b : ℕ) := hab
        rw [h1, h2, h] at hlt
        omega
      exact ne_of_gt (val_lt_of_div_eq_of_mod_lt r s hs h hm)
    · exact ne_of_gt (val_lt_of_div_lt r s hs h)
  by_contra hne
  rcases lt_or_gt_of_ne hne with hlt | hlt
  · exact (key i j hlt) hij
  · exact (key j i hlt) hij.symm

/-- The sequence has no increasing subsequence of length `r`: `r` terms would put two of them in the
same block, and values fall inside a block. -/
lemma no_incr (r s : ℕ) (hr : 2 ≤ r) (hs : 2 ≤ s) (S : Finset (Fin ((r - 1) * (s - 1))))
    (hS : S.card = r) : ¬ ∀ x ∈ S, ∀ y ∈ S, x < y → val r s x < val r s y := by
  intro hinc
  obtain ⟨x, hxS, y, hyS, hxy, hrows⟩ :=
    Finset.exists_ne_map_eq_of_card_lt_of_maps_to
      (s := S) (t := (Finset.univ : Finset (Fin (r - 1))))
      (f := fun i : Fin ((r - 1) * (s - 1)) => (⟨(i : ℕ) / (s - 1), div_lt r s hs i⟩ : Fin (r - 1)))
      (by simp [hS]; omega) (fun i _ => Finset.mem_univ _)
  have hrows' : (x : ℕ) / (s - 1) = (y : ℕ) / (s - 1) := congrArg Fin.val hrows
  have h1 : (x : ℕ) = (s - 1) * ((x : ℕ) / (s - 1)) + (x : ℕ) % (s - 1) :=
    (Nat.div_add_mod _ _).symm
  have h2 : (y : ℕ) = (s - 1) * ((y : ℕ) / (s - 1)) + (y : ℕ) % (s - 1) :=
    (Nat.div_add_mod _ _).symm
  rcases lt_or_gt_of_ne hxy with hlt | hlt
  · have hm : (x : ℕ) % (s - 1) < (y : ℕ) % (s - 1) := by
      have hltN : (x : ℕ) < (y : ℕ) := hlt
      rw [h1, h2, hrows'] at hltN
      omega
    have hv := val_lt_of_div_eq_of_mod_lt r s hs hrows' hm
    exact absurd (hinc x hxS y hyS hlt) (not_lt.mpr hv.le)
  · have hm : (y : ℕ) % (s - 1) < (x : ℕ) % (s - 1) := by
      have hltN : (y : ℕ) < (x : ℕ) := hlt
      rw [h1, h2, hrows'.symm] at hltN
      omega
    have hv := val_lt_of_div_eq_of_mod_lt r s hs hrows'.symm hm
    exact absurd (hinc y hyS x hxS hlt) (not_lt.mpr hv.le)
/-- The sequence has no decreasing subsequence of length `s`: `s` terms would put two of them in the
same column, and across blocks values rise. -/
lemma no_decr (r s : ℕ) (hr : 2 ≤ r) (hs : 2 ≤ s) (S : Finset (Fin ((r - 1) * (s - 1))))
    (hS : S.card = s) : ¬ ∀ x ∈ S, ∀ y ∈ S, x < y → val r s y < val r s x := by
  intro hdec
  obtain ⟨x, hxS, y, hyS, hxy, hcols⟩ :=
    Finset.exists_ne_map_eq_of_card_lt_of_maps_to
      (s := S) (t := (Finset.univ : Finset (Fin (s - 1))))
      (f := fun i : Fin ((r - 1) * (s - 1)) => (⟨(i : ℕ) % (s - 1), mod_lt r s hs i⟩ : Fin (s - 1)))
      (by simp [hS]; omega) (fun i _ => Finset.mem_univ _)
  have hcols' : (x : ℕ) % (s - 1) = (y : ℕ) % (s - 1) := congrArg Fin.val hcols
  have hrows_of_lt : ∀ (a : Fin ((r - 1) * (s - 1))), a ∈ S →
      ∀ (b : Fin ((r - 1) * (s - 1))), b ∈ S → (a : ℕ) < (b : ℕ) →
      (a : ℕ) % (s - 1) = (b : ℕ) % (s - 1) → (a : ℕ) / (s - 1) < (b : ℕ) / (s - 1) := by
    intro a _ b _ hab hcolab
    have ha : (a : ℕ) = (s - 1) * ((a : ℕ) / (s - 1)) + (a : ℕ) % (s - 1) :=
      (Nat.div_add_mod _ _).symm
    have hb : (b : ℕ) = (s - 1) * ((b : ℕ) / (s - 1)) + (b : ℕ) % (s - 1) :=
      (Nat.div_add_mod _ _).symm
    by_contra hcon
    have hle : (b : ℕ) / (s - 1) ≤ (a : ℕ) / (s - 1) := Nat.le_of_not_lt hcon
    have hmul : (s - 1) * ((b : ℕ) / (s - 1)) ≤ (s - 1) * ((a : ℕ) / (s - 1)) :=
      Nat.mul_le_mul_left _ hle
    rw [ha, hb, hcolab] at hab
    omega
  rcases lt_or_gt_of_ne hxy with hlt | hlt
  · have hrows := hrows_of_lt x hxS y hyS hlt hcols'
    have hv := val_lt_of_div_lt r s hs hrows
    exact absurd (hdec x hxS y hyS hlt) (not_lt.mpr hv.le)
  · have hrows := hrows_of_lt y hyS x hxS hlt hcols'.symm
    have hv := val_lt_of_div_lt r s hs hrows
    exact absurd (hdec y hyS x hxS hlt) (not_lt.mpr hv.le)

/-- **The Erdős–Szekeres bound is sharp.** For every `r, s ≥ 2` there is a sequence of exactly
`(r-1)*(s-1)` pairwise distinct integers with no increasing subsequence of length `r` and no
decreasing subsequence of length `s`: one more distinct value would force one of the two. -/
theorem tight (r s : ℕ) (hr : 2 ≤ r) (hs : 2 ≤ s) :
    ∃ f : Fin ((r - 1) * (s - 1)) → ℤ, Function.Injective f ∧
      (∀ S : Finset (Fin ((r - 1) * (s - 1))), S.card = r →
        ¬ ∀ x ∈ S, ∀ y ∈ S, x < y → f x < f y) ∧
      (∀ S : Finset (Fin ((r - 1) * (s - 1))), S.card = s →
        ¬ ∀ x ∈ S, ∀ y ∈ S, x < y → f y < f x) :=
  ⟨val r s, val_injective r s hr hs, fun S hS => no_incr r s hr hs S hS,
    fun S hS => no_decr r s hr hs S hS⟩

end ErdosSzekeresTight

theorem target : ∀ r s : ℕ, 2 ≤ r → 2 ≤ s →
    ∃ f : Fin ((r - 1) * (s - 1)) → ℤ, Function.Injective f ∧
      (∀ S : Finset (Fin ((r - 1) * (s - 1))), S.card = r →
        ¬ ∀ x ∈ S, ∀ y ∈ S, x < y → f x < f y) ∧
      (∀ S : Finset (Fin ((r - 1) * (s - 1))), S.card = s →
        ¬ ∀ x ∈ S, ∀ y ∈ S, x < y → f y < f x) := by
  intro r s hr hs
  exact ErdosSzekeresTight.tight r s hr hs
