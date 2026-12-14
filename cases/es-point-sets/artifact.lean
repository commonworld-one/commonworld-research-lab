namespace ErdosSzekeresPoints

open Finset

variable {n : ℕ}

/-- A set of points whose two coordinates both increase from the left one to the right one. -/
def ChainSet (px py : Fin n → ℝ) (S : Finset (Fin n)) : Prop :=
  ∀ i ∈ S, ∀ j ∈ S, px i < px j → py i < py j

/-- A set of points that rise to the left: as `x` increases, `y` decreases. -/
def CrossSet (px py : Fin n → ℝ) (S : Finset (Fin n)) : Prop :=
  ∀ i ∈ S, ∀ j ∈ S, px i < px j → py j < py i

/-- The points contain a chain of `r` points increasing in both coordinates. -/
def HasChain (px py : Fin n → ℝ) (r : ℕ) : Prop :=
  ∃ S : Finset (Fin n), S.card = r ∧ ChainSet px py S

/-- The points contain `s` points with `x` rising and `y` falling. -/
def HasCross (px py : Fin n → ℝ) (s : ℕ) : Prop :=
  ∃ S : Finset (Fin n), S.card = s ∧ CrossSet px py S

/-- Every point of `S` lies strictly to the left of `i`. -/
def leftOf (px : Fin n → ℝ) (i : Fin n) (S : Finset (Fin n)) : Prop :=
  ∀ x ∈ S, x ≠ i → px x < px i

/-- The candidate sets for "longest chain ending at `i`". -/
noncomputable def upCand (px py : Fin n → ℝ) (i : Fin n) : Finset (Finset (Fin n)) := by
  classical
  exact (univ : Finset (Finset (Fin n))).filter (fun S => i ∈ S ∧ leftOf px i S ∧ ChainSet px py S)

/-- The candidate sets for "longest falling block ending at `i`", a block read left to right. -/
noncomputable def downCand (px py : Fin n → ℝ) (i : Fin n) : Finset (Finset (Fin n)) := by
  classical
  exact (univ : Finset (Finset (Fin n))).filter (fun S => i ∈ S ∧ leftOf px i S ∧ CrossSet px py S)

/-- Longest chain whose rightmost point is `i`, as a cardinality. -/
noncomputable def up (px py : Fin n → ℝ) (i : Fin n) : ℕ := (upCand px py i).sup Finset.card

/-- Longest falling block whose rightmost point is `i`, as a cardinality. -/
noncomputable def down (px py : Fin n → ℝ) (i : Fin n) : ℕ := (downCand px py i).sup Finset.card

lemma mem_upCand {px py : Fin n → ℝ} {i : Fin n} {S : Finset (Fin n)} :
    S ∈ upCand px py i ↔ i ∈ S ∧ leftOf px i S ∧ ChainSet px py S := by
  classical
  simp [upCand]

lemma mem_downCand {px py : Fin n → ℝ} {i : Fin n} {S : Finset (Fin n)} :
    S ∈ downCand px py i ↔ i ∈ S ∧ leftOf px i S ∧ CrossSet px py S := by
  classical
  simp [downCand]

lemma singleton_mem_up (px py : Fin n → ℝ) (i : Fin n) :
    ({i} : Finset (Fin n)) ∈ upCand px py i := by
  classical
  refine mem_upCand.mpr ⟨by simp, ?_, ?_⟩
  · intro x hx hne
    rw [Finset.mem_singleton] at hx
    exact absurd hx hne
  · intro x hx y hy hxy
    rw [Finset.mem_singleton] at hx hy
    rw [hx, hy] at hxy
    exact absurd hxy (lt_irrefl _)

lemma singleton_mem_down (px py : Fin n → ℝ) (i : Fin n) :
    ({i} : Finset (Fin n)) ∈ downCand px py i := by
  classical
  refine mem_downCand.mpr ⟨by simp, ?_, ?_⟩
  · intro x hx hne
    rw [Finset.mem_singleton] at hx
    exact absurd hx hne
  · intro x hx y hy hxy
    rw [Finset.mem_singleton] at hx hy
    rw [hx, hy] at hxy
    exact absurd hxy (lt_irrefl _)

lemma up_pos (px py : Fin n → ℝ) (i : Fin n) : 0 < up px py i := by
  classical
  have h : (1 : ℕ) ≤ (upCand px py i).sup (fun t : Finset (Fin n) => t.card) := by
    simpa using Finset.le_sup (f := fun t : Finset (Fin n) => t.card) (singleton_mem_up px py i)
  have h2 : (1 : ℕ) ≤ up px py i := h
  omega

lemma down_pos (px py : Fin n → ℝ) (i : Fin n) : 0 < down px py i := by
  classical
  have h : (1 : ℕ) ≤ (downCand px py i).sup (fun t : Finset (Fin n) => t.card) := by
    simpa using Finset.le_sup (f := fun t : Finset (Fin n) => t.card) (singleton_mem_down px py i)
  have h2 : (1 : ℕ) ≤ down px py i := h
  omega

lemma exists_up (px py : Fin n → ℝ) (i : Fin n) :
    ∃ S : Finset (Fin n), i ∈ S ∧ leftOf px i S ∧ ChainSet px py S ∧ S.card = up px py i := by
  classical
  obtain ⟨S, hS, hcard⟩ :=
    Finset.exists_mem_eq_sup (upCand px py i) ⟨{i}, singleton_mem_up px py i⟩ (f := Finset.card)
  obtain ⟨h1, h2, h3⟩ := mem_upCand.mp hS
  exact ⟨S, h1, h2, h3, hcard.symm⟩

lemma exists_down (px py : Fin n → ℝ) (i : Fin n) :
    ∃ S : Finset (Fin n), i ∈ S ∧ leftOf px i S ∧ CrossSet px py S ∧ S.card = down px py i := by
  classical
  obtain ⟨S, hS, hcard⟩ :=
    Finset.exists_mem_eq_sup (downCand px py i) ⟨{i}, singleton_mem_down px py i⟩ (f := Finset.card)
  obtain ⟨h1, h2, h3⟩ := mem_downCand.mp hS
  exact ⟨S, h1, h2, h3, hcard.symm⟩

/-- Adding a point that is to the right of every point of the set and above all of them keeps it a
chain. -/
lemma chain_insert (px py : Fin n → ℝ) {S : Finset (Fin n)} {i : Fin n}
    (hleft : leftOf px i S) (lower : ∀ x ∈ S, py x < py i) (hS : ChainSet px py S) :
    ChainSet px py (insert i S) := by
  intro x hx y hy hxy
  rw [Finset.mem_insert] at hx hy
  rcases hx with hxi | hxS
  · rw [hxi] at hxy
    rcases hy with hyi | hyS
    · rw [hyi] at hxy
      exact absurd hxy (lt_irrefl _)
    · have hyne : y ≠ i := by rintro rfl; exact absurd hxy (lt_irrefl _)
      exact absurd hxy (not_lt.mpr (le_of_lt (hleft y hyS hyne)))
  · rcases hy with hyi | hyS
    · rw [hyi]
      exact lower x hxS
    · exact hS x hxS y hyS hxy

/-- Adding a point that is to the right of every point of the set and below all of them keeps it a
falling block. -/
lemma cross_insert (px py : Fin n → ℝ) {S : Finset (Fin n)} {i : Fin n}
    (hleft : leftOf px i S) (upper : ∀ x ∈ S, py i < py x) (hS : CrossSet px py S) :
    CrossSet px py (insert i S) := by
  intro x hx y hy hxy
  rw [Finset.mem_insert] at hx hy
  rcases hx with hxi | hxS
  · rw [hxi] at hxy
    rcases hy with hyi | hyS
    · rw [hyi] at hxy
      exact absurd hxy (lt_irrefl _)
    · have hyne : y ≠ i := by rintro rfl; exact absurd hxy (lt_irrefl _)
      exact absurd hxy (not_lt.mpr (le_of_lt (hleft y hyS hyne)))
  · rcases hy with hyi | hyS
    · rw [hyi]
      exact upper x hxS
    · exact hS x hxS y hyS hxy

lemma up_step (px py : Fin n → ℝ) {i j : Fin n} (hxj : px j < px i) (hyj : py j < py i) :
    up px py j < up px py i := by
  classical
  obtain ⟨S, hjS, hleft, hchain, hcard⟩ := exists_up px py j
  have hiS : i ∉ S := by
    intro hi
    have hne : i ≠ j := by rintro rfl; exact absurd hxj (lt_irrefl _)
    exact absurd hxj (not_lt.mpr (le_of_lt (hleft i hi hne)))
  have hleft' : leftOf px i (insert i S) := by
    intro x hx hne
    rw [Finset.mem_insert] at hx
    rcases hx with hxi | hxS
    · exact absurd hxi hne
    · rcases eq_or_ne x j with hxjx | hxjx
      · rw [hxjx]; exact hxj
      · exact lt_trans (hleft x hxS hxjx) hxj
  have lower : ∀ x ∈ S, py x < py i := by
    intro x hxS
    rcases eq_or_ne x j with hxjx | hxjx
    · rw [hxjx]; exact hyj
    · exact lt_trans (hchain x hxS j hjS (hleft x hxS hxjx)) hyj
  have hmem' : insert i S ∈ upCand px py i := by
    refine mem_upCand.mpr ⟨by simp, hleft', ?_⟩
    exact chain_insert px py (fun x hx hne => hleft' x (Finset.mem_insert_of_mem hx) hne) lower hchain
  have hsup : (insert i S).card ≤ up px py i :=
    Finset.le_sup (f := fun t : Finset (Fin n) => t.card) hmem'
  have hcard' : (insert i S).card = S.card + 1 := Finset.card_insert_of_notMem hiS
  omega

lemma down_step (px py : Fin n → ℝ) {i j : Fin n} (hxj : px j < px i) (hyj : py i < py j) :
    down px py j < down px py i := by
  classical
  obtain ⟨S, hjS, hleft, hcross, hcard⟩ := exists_down px py j
  have hiS : i ∉ S := by
    intro hi
    have hne : i ≠ j := by rintro rfl; exact absurd hxj (lt_irrefl _)
    exact absurd hxj (not_lt.mpr (le_of_lt (hleft i hi hne)))
  have hleft' : leftOf px i (insert i S) := by
    intro x hx hne
    rw [Finset.mem_insert] at hx
    rcases hx with hxi | hxS
    · exact absurd hxi hne
    · rcases eq_or_ne x j with hxjx | hxjx
      · rw [hxjx]; exact hxj
      · exact lt_trans (hleft x hxS hxjx) hxj
  have upper : ∀ x ∈ S, py i < py x := by
    intro x hxS
    rcases eq_or_ne x j with hxjx | hxjx
    · rw [hxjx]; exact hyj
    · exact lt_trans hyj (hcross x hxS j hjS (hleft x hxS hxjx))
  have hmem' : insert i S ∈ downCand px py i := by
    refine mem_downCand.mpr ⟨by simp, hleft', ?_⟩
    exact cross_insert px py (fun x hx hne => hleft' x (Finset.mem_insert_of_mem hx) hne) upper hcross
  have hsup : (insert i S).card ≤ down px py i :=
    Finset.le_sup (f := fun t : Finset (Fin n) => t.card) hmem'
  have hcard' : (insert i S).card = S.card + 1 := Finset.card_insert_of_notMem hiS
  omega

lemma up_le_of_no_chain (px py : Fin n → ℝ) {r : ℕ} (h : ¬ HasChain px py r) (i : Fin n) :
    up px py i ≤ r - 1 := by
  classical
  by_contra hcon
  push_neg at hcon
  obtain ⟨S, hiS, hleft, hchain, hcard⟩ := exists_up px py i
  have hrcard : r ≤ S.card := by omega
  obtain ⟨T, hTS, hTcard⟩ := Finset.exists_subset_card_eq (s := S) (n := r) hrcard
  exact h ⟨T, hTcard, fun x hx y hy hxy => hchain x (hTS hx) y (hTS hy) hxy⟩

lemma down_le_of_no_cross (px py : Fin n → ℝ) {s : ℕ} (h : ¬ HasCross px py s) (i : Fin n) :
    down px py i ≤ s - 1 := by
  classical
  by_contra hcon
  push_neg at hcon
  obtain ⟨S, hiS, hleft, hcross, hcard⟩ := exists_down px py i
  have hscard : s ≤ S.card := by omega
  obtain ⟨T, hTS, hTcard⟩ := Finset.exists_subset_card_eq (s := S) (n := s) hscard
  exact h ⟨T, hTcard, fun x hx y hy hxy => hcross x (hTS hx) y (hTS hy) hxy⟩

/-- **Erdős–Szekeres (1935), the geometric form.** Any `(r-1)*(s-1)+1` points with pairwise
distinct first coordinates and pairwise distinct second coordinates contain `r` points whose two
coordinates are both increasing, or `s` points whose first coordinate increases while the second
decreases. No sorting is used: the argument only ever compares two points with each other, so the
index type never has to carry an order. -/
theorem erdos_szekeres_points (px py : Fin n → ℝ) (hpx : Function.Injective px)
    (hpy : Function.Injective py) {r s : ℕ} (hr : 2 ≤ r) (hs : 2 ≤ s)
    (hn : (r - 1) * (s - 1) < n) : HasChain px py r ∨ HasCross px py s := by
  classical
  by_contra hcon
  push_neg at hcon
  obtain ⟨hni, hnd⟩ := hcon
  have hup : ∀ i, up px py i ≤ r - 1 := fun i => up_le_of_no_chain px py hni i
  have hdown : ∀ i, down px py i ≤ s - 1 := fun i => down_le_of_no_cross px py hnd i
  have key : ∀ i j : Fin n, i ≠ j →
      (up px py i, down px py i) ≠ (up px py j, down px py j) := by
    intro i j hij hEq
    have hupEq : up px py i = up px py j := congrArg Prod.fst hEq
    have hdownEq : down px py i = down px py j := congrArg Prod.snd hEq
    rcases lt_trichotomy (px i) (px j) with hx | hx | hx
    · rcases lt_trichotomy (py i) (py j) with hy | hy | hy
      · have hstep := up_step px py hx hy
        omega
      · exact hij (hpy hy)
      · have hstep := down_step px py hx hy
        omega
    · exact hij (hpx hx)
    · rcases lt_trichotomy (py j) (py i) with hy | hy | hy
      · have hstep := up_step px py hx hy
        omega
      · exact hij (hpy hy).symm
      · have hstep := down_step px py hx hy
        omega
  have hpair : Function.Injective (fun i : Fin n => (up px py i, down px py i)) := by
    intro i j hEq
    by_contra hne
    exact key i j hne hEq
  have ginj : Function.Injective
      (fun i : Fin n =>
        ((⟨up px py i - 1, by have h1 := hup i; have h2 := up_pos px py i; omega⟩ : Fin (r - 1)),
         (⟨down px py i - 1, by have h1 := hdown i; have h2 := down_pos px py i; omega⟩ :
            Fin (s - 1)))) := by
    intro i j hij
    apply hpair
    have h1 : up px py i = up px py j := by
      have hval := congrArg (fun p : Fin (r - 1) × Fin (s - 1) => (p.1 : ℕ)) hij
      have hi := up_pos px py i
      have hj := up_pos px py j
      simp only at hval
      omega
    have h2 : down px py i = down px py j := by
      have hval := congrArg (fun p : Fin (r - 1) × Fin (s - 1) => (p.2 : ℕ)) hij
      have hi := down_pos px py i
      have hj := down_pos px py j
      simp only at hval
      omega
    show (up px py i, down px py i) = (up px py j, down px py j)
    rw [h1, h2]
  have hcard := Fintype.card_le_of_injective _ ginj
  simp only [Fintype.card_prod, Fintype.card_fin] at hcard
  omega

end ErdosSzekeresPoints

theorem target : ∀ (n : ℕ) (px py : Fin n → ℝ), Function.Injective px → Function.Injective py →
    ∀ r s : ℕ, 2 ≤ r → 2 ≤ s → (r - 1) * (s - 1) < n →
    (∃ S : Finset (Fin n), S.card = r ∧ ∀ i ∈ S, ∀ j ∈ S, px i < px j → py i < py j) ∨
    (∃ S : Finset (Fin n), S.card = s ∧ ∀ i ∈ S, ∀ j ∈ S, px i < px j → py j < py i) := by
  intro n px py hpx hpy r s hr hs hn
  exact ErdosSzekeresPoints.erdos_szekeres_points px py hpx hpy hr hs hn
