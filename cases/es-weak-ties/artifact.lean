namespace ErdosSzekeresWeak

open Finset

variable {n : ℕ}

/-- A set of positions whose values never decrease. Ties are allowed here, which is the whole
difference from the strict version of the theorem. -/
def NondecSet (f : Fin n → ℤ) (S : Finset (Fin n)) : Prop :=
  ∀ x ∈ S, ∀ y ∈ S, x < y → f x ≤ f y

/-- A set of positions whose values strictly decrease. -/
def DecrSet (f : Fin n → ℤ) (S : Finset (Fin n)) : Prop :=
  ∀ x ∈ S, ∀ y ∈ S, x < y → f y < f x

/-- `f` has a non-decreasing subsequence of length `r`. -/
def HasNondec (f : Fin n → ℤ) (r : ℕ) : Prop :=
  ∃ S : Finset (Fin n), S.card = r ∧ NondecSet f S

/-- `f` has a decreasing subsequence of length `s`. -/
def HasDecr (f : Fin n → ℤ) (s : ℕ) : Prop :=
  ∃ S : Finset (Fin n), S.card = s ∧ DecrSet f S

/-- The candidate sets for "longest non-decreasing block ending at `i`". -/
noncomputable def upCand (f : Fin n → ℤ) (i : Fin n) : Finset (Finset (Fin n)) := by
  classical
  exact (univ : Finset (Finset (Fin n))).filter (fun S => i ∈ S ∧ (∀ x ∈ S, x ≤ i) ∧ NondecSet f S)

/-- The candidate sets for "longest decreasing block starting at `i`". -/
noncomputable def downCand (f : Fin n → ℤ) (i : Fin n) : Finset (Finset (Fin n)) := by
  classical
  exact (univ : Finset (Finset (Fin n))).filter (fun S => i ∈ S ∧ (∀ x ∈ S, i ≤ x) ∧ DecrSet f S)

/-- Longest non-decreasing block whose last position is `i`, as a cardinality. -/
noncomputable def up (f : Fin n → ℤ) (i : Fin n) : ℕ := (upCand f i).sup Finset.card

/-- Longest decreasing block whose first position is `i`, as a cardinality. -/
noncomputable def down (f : Fin n → ℤ) (i : Fin n) : ℕ := (downCand f i).sup Finset.card

lemma mem_upCand {f : Fin n → ℤ} {i : Fin n} {S : Finset (Fin n)} :
    S ∈ upCand f i ↔ i ∈ S ∧ (∀ x ∈ S, x ≤ i) ∧ NondecSet f S := by
  classical
  simp [upCand]

lemma mem_downCand {f : Fin n → ℤ} {i : Fin n} {S : Finset (Fin n)} :
    S ∈ downCand f i ↔ i ∈ S ∧ (∀ x ∈ S, i ≤ x) ∧ DecrSet f S := by
  classical
  simp [downCand]

lemma singleton_mem_up (f : Fin n → ℤ) (i : Fin n) : ({i} : Finset (Fin n)) ∈ upCand f i := by
  classical
  refine mem_upCand.mpr ⟨by simp, ?_, ?_⟩
  · intro x hx
    rw [Finset.mem_singleton] at hx
    exact hx.le
  · intro x hx y hy hxy
    rw [Finset.mem_singleton] at hx hy
    rw [hx, hy] at hxy
    exact absurd hxy (lt_irrefl i)

lemma singleton_mem_down (f : Fin n → ℤ) (i : Fin n) : ({i} : Finset (Fin n)) ∈ downCand f i := by
  classical
  refine mem_downCand.mpr ⟨by simp, ?_, ?_⟩
  · intro x hx
    rw [Finset.mem_singleton] at hx
    exact hx.ge
  · intro x hx y hy hxy
    rw [Finset.mem_singleton] at hx hy
    rw [hx, hy] at hxy
    exact absurd hxy (lt_irrefl i)

lemma up_pos (f : Fin n → ℤ) (i : Fin n) : 0 < up f i := by
  classical
  have h : (1 : ℕ) ≤ (upCand f i).sup (fun t : Finset (Fin n) => t.card) := by
    simpa using Finset.le_sup (f := fun t : Finset (Fin n) => t.card) (singleton_mem_up f i)
  have h2 : (1 : ℕ) ≤ up f i := h
  omega

lemma down_pos (f : Fin n → ℤ) (i : Fin n) : 0 < down f i := by
  classical
  have h : (1 : ℕ) ≤ (downCand f i).sup (fun t : Finset (Fin n) => t.card) := by
    simpa using Finset.le_sup (f := fun t : Finset (Fin n) => t.card) (singleton_mem_down f i)
  have h2 : (1 : ℕ) ≤ down f i := h
  omega

lemma exists_up (f : Fin n → ℤ) (i : Fin n) :
    ∃ S : Finset (Fin n), i ∈ S ∧ (∀ x ∈ S, x ≤ i) ∧ NondecSet f S ∧ S.card = up f i := by
  classical
  obtain ⟨S, hS, hcard⟩ :=
    Finset.exists_mem_eq_sup (upCand f i) ⟨{i}, singleton_mem_up f i⟩ (f := Finset.card)
  obtain ⟨h1, h2, h3⟩ := mem_upCand.mp hS
  exact ⟨S, h1, h2, h3, hcard.symm⟩

lemma exists_down (f : Fin n → ℤ) (i : Fin n) :
    ∃ S : Finset (Fin n), i ∈ S ∧ (∀ x ∈ S, i ≤ x) ∧ DecrSet f S ∧ S.card = down f i := by
  classical
  obtain ⟨S, hS, hcard⟩ :=
    Finset.exists_mem_eq_sup (downCand f i) ⟨{i}, singleton_mem_down f i⟩ (f := Finset.card)
  obtain ⟨h1, h2, h3⟩ := mem_downCand.mp hS
  exact ⟨S, h1, h2, h3, hcard.symm⟩

/-- Appending a new maximal position keeps a non-decreasing block non-decreasing. -/
lemma nondec_insert (f : Fin n → ℤ) {S : Finset (Fin n)} {i : Fin n}
    (hle : ∀ x ∈ S, x ≤ i) (lower : ∀ x ∈ S, f x ≤ f i) (hS : NondecSet f S) :
    NondecSet f (insert i S) := by
  intro x hx y hy hxy
  rw [Finset.mem_insert] at hx hy
  rcases hx with hxi | hxS
  · rcases hy with hyi | hyS
    · rw [hxi, hyi] at hxy
      exact absurd hxy (lt_irrefl i)
    · rw [hxi] at hxy
      exact absurd hxy (by have := hle y hyS; omega)
  · rcases hy with hyi | hyS
    · rw [hyi]
      exact lower x hxS
    · exact hS x hxS y hyS hxy

/-- Prepending a new minimal position keeps a decreasing block decreasing. -/
lemma decr_insert (f : Fin n → ℤ) {S : Finset (Fin n)} {i : Fin n}
    (hge : ∀ x ∈ S, i ≤ x) (upper : ∀ x ∈ S, f x < f i) (hS : DecrSet f S) :
    DecrSet f (insert i S) := by
  intro x hx y hy hxy
  rw [Finset.mem_insert] at hx hy
  rcases hx with hxi | hxS
  · rcases hy with hyi | hyS
    · rw [hxi, hyi] at hxy
      exact absurd hxy (lt_irrefl i)
    · rw [hxi]
      exact upper y hyS
  · rcases hy with hyi | hyS
    · rw [hyi] at hxy
      exact absurd hxy (by have := hge x hxS; omega)
    · exact hS x hxS y hyS hxy

lemma up_step (f : Fin n → ℤ) {i j : Fin n} (hij : j < i) (hval : f j ≤ f i) :
    up f j < up f i := by
  classical
  obtain ⟨S, hjS, hle, hinc, hcard⟩ := exists_up f j
  have hiS : i ∉ S := by
    intro hi
    have := hle i hi
    omega
  have lower : ∀ x ∈ S, f x ≤ f i := by
    intro x hxS
    rcases eq_or_lt_of_le (hle x hxS) with hxj | hxj
    · exact hxj ▸ hval
    · exact le_trans (hinc x hxS j hjS hxj) hval
  have hmem' : insert i S ∈ upCand f i := by
    refine mem_upCand.mpr ⟨by simp, ?_, ?_⟩
    · intro x hx
      rw [Finset.mem_insert] at hx
      rcases hx with hx | hx
      · subst hx
        exact le_rfl
      · have := hle x hx
        omega
    · refine nondec_insert f ?_ lower hinc
      intro x hx
      have hxj := hle x hx
      omega
  have hsup : (insert i S).card ≤ up f i :=
    Finset.le_sup (f := fun t : Finset (Fin n) => t.card) hmem'
  have hcard' : (insert i S).card = S.card + 1 := Finset.card_insert_of_notMem hiS
  omega

lemma down_step (f : Fin n → ℤ) {i j : Fin n} (hij : i < j) (hval : f j < f i) :
    down f j < down f i := by
  classical
  obtain ⟨S, hjS, hge, hdec, hcard⟩ := exists_down f j
  have hiS : i ∉ S := by
    intro hi
    have := hge i hi
    omega
  have upper : ∀ x ∈ S, f x < f i := by
    intro x hxS
    rcases eq_or_lt_of_le (hge x hxS) with hxj | hxj
    · exact hxj.symm ▸ hval
    · exact lt_trans (hdec j hjS x hxS hxj) hval
  have hmem' : insert i S ∈ downCand f i := by
    refine mem_downCand.mpr ⟨by simp, ?_, ?_⟩
    · intro x hx
      rw [Finset.mem_insert] at hx
      rcases hx with hx | hx
      · subst hx
        exact le_rfl
      · have := hge x hx
        omega
    · refine decr_insert f ?_ upper hdec
      intro x hx
      have hxj := hge x hx
      omega
  have hsup : (insert i S).card ≤ down f i :=
    Finset.le_sup (f := fun t : Finset (Fin n) => t.card) hmem'
  have hcard' : (insert i S).card = S.card + 1 := Finset.card_insert_of_notMem hiS
  omega

lemma up_le_of_no_nondec (f : Fin n → ℤ) {r : ℕ} (h : ¬ HasNondec f r) (i : Fin n) :
    up f i ≤ r - 1 := by
  classical
  by_contra hcon
  push_neg at hcon
  obtain ⟨S, hiS, hle, hinc, hcard⟩ := exists_up f i
  have hrcard : r ≤ S.card := by omega
  obtain ⟨T, hTS, hTcard⟩ := Finset.exists_subset_card_eq (s := S) (n := r) hrcard
  exact h ⟨T, hTcard, fun x hx y hy hxy => hinc x (hTS hx) y (hTS hy) hxy⟩

lemma down_le_of_no_decr (f : Fin n → ℤ) {s : ℕ} (h : ¬ HasDecr f s) (i : Fin n) :
    down f i ≤ s - 1 := by
  classical
  by_contra hcon
  push_neg at hcon
  obtain ⟨S, hiS, hge, hdec, hcard⟩ := exists_down f i
  have hscard : s ≤ S.card := by omega
  obtain ⟨T, hTS, hTcard⟩ := Finset.exists_subset_card_eq (s := S) (n := s) hscard
  exact h ⟨T, hTcard, fun x hx y hy hxy => hdec x (hTS hx) y (hTS hy) hxy⟩

/-- **Erdős–Szekeres without the distinctness hypothesis.** Any sequence of `(r-1)*(s-1)+1`
integers — ties allowed, values in any total order — has a non-decreasing subsequence of length `r`
or a strictly decreasing subsequence of length `s`. The strict/strict statement is false without
distinctness: a constant sequence has neither. -/
theorem erdos_szekeres_weak (f : Fin n → ℤ) {r s : ℕ}
    (hr : 2 ≤ r) (hs : 2 ≤ s) (hn : (r - 1) * (s - 1) < n) :
    HasNondec f r ∨ HasDecr f s := by
  classical
  by_contra hcon
  push_neg at hcon
  obtain ⟨hni, hnd⟩ := hcon
  have hup : ∀ i, up f i ≤ r - 1 := fun i => up_le_of_no_nondec f hni i
  have hdown : ∀ i, down f i ≤ s - 1 := fun i => down_le_of_no_decr f hnd i
  have key : ∀ i j : Fin n, i < j → (up f i, down f i) ≠ (up f j, down f j) := by
    intro i j hij hEq
    have hupEq : up f i = up f j := congrArg Prod.fst hEq
    have hdownEq : down f i = down f j := congrArg Prod.snd hEq
    by_cases hle : f i ≤ f j
    · have hstep := up_step f hij hle
      omega
    · have hlt : f j < f i := by omega
      have hstep := down_step f hij hlt
      omega
  have hpair : Function.Injective (fun i : Fin n => (up f i, down f i)) := by
    intro i j hEq
    by_contra hne
    rcases lt_or_gt_of_ne hne with hlt | hgt
    · exact key i j hlt hEq
    · exact key j i hgt hEq.symm
  have ginj : Function.Injective
      (fun i : Fin n =>
        ((⟨up f i - 1, by have h1 := hup i; have h2 := up_pos f i; omega⟩ : Fin (r - 1)),
         (⟨down f i - 1, by have h1 := hdown i; have h2 := down_pos f i; omega⟩ : Fin (s - 1)))) := by
    intro i j hij
    apply hpair
    have h1 : up f i = up f j := by
      have hval := congrArg (fun p : Fin (r - 1) × Fin (s - 1) => (p.1 : ℕ)) hij
      have hi := up_pos f i
      have hj := up_pos f j
      simp only [Fin.val_mk] at hval
      omega
    have h2 : down f i = down f j := by
      have hval := congrArg (fun p : Fin (r - 1) × Fin (s - 1) => (p.2 : ℕ)) hij
      have hi := down_pos f i
      have hj := down_pos f j
      simp only [Fin.val_mk] at hval
      omega
    show (up f i, down f i) = (up f j, down f j)
    rw [h1, h2]
  have hcard := Fintype.card_le_of_injective _ ginj
  simp only [Fintype.card_prod, Fintype.card_fin] at hcard
  omega

end ErdosSzekeresWeak

theorem target : ∀ (n : ℕ) (f : Fin n → ℤ), ∀ r s : ℕ, 2 ≤ r → 2 ≤ s → (r - 1) * (s - 1) < n →
    (∃ S : Finset (Fin n), S.card = r ∧ ∀ x ∈ S, ∀ y ∈ S, x < y → f x ≤ f y) ∨
    (∃ S : Finset (Fin n), S.card = s ∧ ∀ x ∈ S, ∀ y ∈ S, x < y → f y < f x) := by
  intro n f r s hr hs hn
  exact ErdosSzekeresWeak.erdos_szekeres_weak f hr hs hn
