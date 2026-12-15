/-
# The exhaustive walk for Z/mZ: the cut, formalized

`Cells.lean` and `Cards02.lean` close the lower side of a cell either by the counting bound or by
quoting an exhaustive walk run outside Lean (`dfs_exact`, `count_exact`) — with that verdict written
into a comment and never mechanized. This file mechanizes the walk, so those moduli can be decided by
the kernel instead.

Two halves are proved, and they are what every "search proves it" argument needs:

* **the cut is sound** — a leaf of the walk is a strict ruler (`step_sound`). The walk refuses to
  extend a prefix that already carries more than `g` sources on some nonzero shift; because
  multiplicities only grow when a note is added (`r_le_cons`, `r_le_of_subset`), such a prefix has no
  ruler extension at all.
* **the cut covers** — if a strict ruler of length `n` exists then the walk reaches it
  (`step_complete`). Every prefix of a ruler is itself admissible (`prefixOk_of_subset`), so no prune
  fires on the path that spells the ruler out.

With both, `noRuler g n m = true` proves `¬ FitsStrict g (n - g) m`: the walk runs on the canonical
space `0 ∈ S` (translation is free, `r_shift`), and a ruler anywhere in `Z/mZ` yields one there.

The walk is written for kernel evaluation — no native decision procedure, no arrays, no mutation — and its only
state is the prefix itself, with the multiplicity of a shift recomputed from the definition. What
that costs per node, and why the `m = 55` walk is out of reach of a 300 s build, is measured in
`measure/` and written up in the shift report.
-/
import ModularGolomb.Counting

namespace ModularGolomb
namespace Note

/-! ## Multiplicities only grow when a note is added -/

/-- Adding a note cannot lower any multiplicity. This is the whole justification of the prune. -/
theorem r_le_cons (m x t : Nat) (l : List Nat) : r m l t ≤ r m (x :: l) t := by
  rw [r_eq, r_eq]
  have hmono : l.countP (fun y => l.contains ((y + t) % m))
      ≤ l.countP (fun y => (x :: l).contains ((y + t) % m)) := by
    refine countP_mono _ (fun y _ hy => ?_)
    exact List.contains_iff_mem.mpr (List.mem_cons_of_mem x (List.contains_iff_mem.mp hy))
  have hstep : l.countP (fun y => (x :: l).contains ((y + t) % m))
      ≤ (x :: l).countP (fun y => (x :: l).contains ((y + t) % m)) := by
    rw [List.countP_cons]
    omega
  omega

/-- `r` sees a list as a multiset: it is invariant under permutation. -/
theorem r_perm {m t : Nat} : ∀ {p q : List Nat}, p.Perm q → r m p t = r m q t := by
  intro p q h
  have hcongr : q.countP (fun x => p.contains ((x + t) % m))
      = q.countP (fun x => q.contains ((x + t) % m)) := by
    refine countP_congr q _ _ (fun y _ => ?_)
    by_cases h1 : ((y + t) % m) ∈ p
    · have h2 : ((y + t) % m) ∈ q := h.mem_iff.mp h1
      rw [List.contains_iff_mem.mpr h1, List.contains_iff_mem.mpr h2]
    · have h2 : ((y + t) % m) ∉ q := fun hc => h1 (h.mem_iff.mpr hc)
      have hp2 : p.contains ((y + t) % m) = false := by
        cases hc : p.contains ((y + t) % m) with
        | false => rfl
        | true => exact absurd (List.contains_iff_mem.mp hc) h1
      have hq2 : q.contains ((y + t) % m) = false := by
        cases hc : q.contains ((y + t) % m) with
        | false => rfl
        | true => exact absurd (List.contains_iff_mem.mp hc) h2
      rw [hp2, hq2]
  calc r m p t = p.countP (fun x => p.contains ((x + t) % m)) := r_eq m p t
    _ = q.countP (fun x => p.contains ((x + t) % m)) :=
        h.countP_eq (fun x => p.contains ((x + t) % m))
    _ = q.countP (fun x => q.contains ((x + t) % m)) := hcongr
    _ = r m q t := (r_eq m q t).symm

/-- `y` can be moved from the front of a concatenation into its second factor. -/
theorem perm_cons_append (y : Nat) : ∀ (P M : List Nat), (y :: (P ++ M)).Perm (P ++ y :: M)
  | [], _ => List.Perm.refl _
  | p :: P, M => (List.Perm.swap p y (P ++ M)).trans (List.Perm.cons p (perm_cons_append y P M))

/-- A sub-multiset has no larger multiplicities: appending notes to `P` only adds pairs. -/
theorem r_le_append (m t : Nat) (P : List Nat) : ∀ M : List Nat, r m P t ≤ r m (P ++ M) t := by
  intro M
  induction M with
  | nil => simp
  | cons y M ih =>
    have h2 : r m (P ++ M) t ≤ r m (y :: (P ++ M)) t := r_le_cons m y t (P ++ M)
    have h3 : r m (y :: (P ++ M)) t = r m (P ++ y :: M) t := r_perm (perm_cons_append y P M)
    omega

/-! ## Counting a sub-multiset inside a list -/

theorem length_le_of_subset : ∀ (B : List Nat), ∀ (A : List Nat), A.Nodup →
    (∀ x ∈ A, x ∈ B) → A.length ≤ B.length
  | [], A, _, h => by
    have hA : A = [] := by
      cases A with
      | nil => rfl
      | cons a _ => exact absurd (h a (List.mem_cons_self ..)) (List.not_mem_nil)
    simp [hA]
  | b :: B', A, hnd, h => by
    by_cases hb : b ∈ A
    · obtain ⟨A₁, A₂, hA⟩ := List.mem_iff_append.mp hb
      subst hA
      rw [List.nodup_append] at hnd
      obtain ⟨hnd₁, hndbA₂, hdisj⟩ := hnd
      obtain ⟨hb₂, hnd₂⟩ := List.nodup_cons.mp hndbA₂
      have hb₁ : b ∉ A₁ := fun hc => hdisj b hc b (List.mem_cons_self ..) rfl
      have hnd' : (A₁ ++ A₂).Nodup := by
        rw [List.nodup_append]
        exact ⟨hnd₁, hnd₂, fun a ha b' hb' he => hdisj a ha b' (List.mem_cons_of_mem b hb') he⟩
      have sub' : ∀ x ∈ A₁ ++ A₂, x ∈ B' := by
        intro x hx
        rcases List.mem_append.mp hx with h1 | h1
        · have := h x (List.mem_append_left _ h1)
          rcases List.mem_cons.mp this with h2 | h2
          · exact absurd (h2 ▸ h1) hb₁
          · exact h2
        · have := h x (List.mem_append_right _ (List.mem_cons_of_mem b h1))
          rcases List.mem_cons.mp this with h2 | h2
          · exact absurd (h2 ▸ h1) hb₂
          · exact h2
      have le : (A₁ ++ A₂).length ≤ B'.length := length_le_of_subset B' (A₁ ++ A₂) hnd' sub'
      rw [List.length_append] at le
      simp only [List.length_append, List.length_cons]
      omega
    · have sub' : ∀ x ∈ A, x ∈ B' := by
        intro x hx
        have := h x hx
        rcases List.mem_cons.mp this with h2 | h2
        · exact absurd (h2 ▸ hx) hb
        · exact h2
      have le : A.length ≤ B'.length := length_le_of_subset B' A hnd sub'
      simp only [List.length_cons]
      omega

/-- A sub-multiset has no larger multiplicities, comparison form. -/
theorem r_le_of_subset {m t : Nat} {P S : List Nat} (hnd : P.Nodup)
    (h : ∀ x ∈ P, x ∈ S) : r m P t ≤ r m S t := by
  rw [r_eq, r_eq, List.countP_eq_length_filter, List.countP_eq_length_filter]
  refine length_le_of_subset _ _ ?_ ?_
  · exact List.Sublist.nodup List.filter_sublist hnd
  · intro y hy
    obtain ⟨hyP, hyq⟩ := List.mem_filter.mp hy
    have ht : (y + t) % m ∈ P := List.contains_iff_mem.mp hyq
    exact List.mem_filter.mpr ⟨h y hyP, List.contains_iff_mem.mpr (h _ ht)⟩

/-! ## The admissibility of a prefix -/

/-- A prefix is admissible when no nonzero shift carries more than `g` sources. -/
def prefixOk (g m : Nat) (P : List Nat) : Bool :=
  (List.range m).all (fun t => t == 0 || decide (r m P t ≤ g))

theorem prefixOk_spec {g m : Nat} {P : List Nat} (h : prefixOk g m P = true) :
    ∀ t, t < m → t ≠ 0 → r m P t ≤ g := by
  intro t ht ht0
  simp only [prefixOk, List.all_eq_true, Bool.or_eq_true, beq_iff_eq, decide_eq_true_eq] at h
  exact (h t (List.mem_range.mpr ht)).resolve_left ht0

/-- A sub-multiset of a ruler's prefix is admissible: this is the covering lemma in miniature. -/
theorem prefixOk_of_subset {g m : Nat} {P S : List Nat} (hnd : P.Nodup)
    (hsub : ∀ x ∈ P, x ∈ S) (hS : ∀ t, t < m → t ≠ 0 → r m S t ≤ g) :
    prefixOk g m P = true := by
  refine List.all_eq_true.mpr (fun t ht => ?_)
  by_cases ht0 : t = 0
  · simp [ht0]
  · have hlt : t < m := List.mem_range.mp ht
    have hle : r m P t ≤ r m S t := r_le_of_subset (m := m) (t := t) hnd hsub
    have hSg : r m S t ≤ g := hS t hlt ht0
    rw [beq_eq_false_iff_ne.mpr ht0, decide_eq_true_eq.mpr (by omega)]
    rfl

/-! ## The walk -/

/-- `step g m n fuel P cand` tries to extend the admissible prefix `P` (all notes below `cand`) to
`n` notes by choosing candidates from `cand` up. `fuel` bounds the recursion. -/
def step (g m n : Nat) : Nat → List Nat → Nat → Bool
  | 0, _, _ => false
  | fuel + 1, P, cand =>
      if P.length = n then prefixOk g m P
      else if cand ≥ m then false
      else if prefixOk g m (cand :: P) then
        (if step g m n fuel (cand :: P) (cand + 1) then true else step g m n fuel P (cand + 1))
      else step g m n fuel P (cand + 1)

/-- No strict `g`-ruler with `n` notes in `Z/mZ`. -/
def noRuler (g n m : Nat) : Bool := !(step g m n ((n + 1) * (m + 1)) [0] 1)

/-! ## The cut is sound -/

theorem step_sound {g m n : Nat} : ∀ (fuel cand : Nat) (P : List Nat),
    (∀ x ∈ P, x < cand) → cand ≤ m → P.Nodup →
    step g m n fuel P cand = true →
    ∃ Q : List Nat, Q.length = n ∧ prefixOk g m Q = true ∧ Q.Nodup ∧ (∀ x ∈ Q, x < m) := by
  intro fuel
  induction fuel with
  | zero =>
    intro cand P _ _ _ h
    simp [step] at h
  | succ f ih =>
    intro cand P hlt hcm hnd h
    have hexp : step g m n (f + 1) P cand
        = (if P.length = n then prefixOk g m P
           else if cand ≥ m then false
           else if prefixOk g m (cand :: P) then
             (if step g m n f (cand :: P) (cand + 1) then true
              else step g m n f P (cand + 1))
           else step g m n f P (cand + 1)) := rfl
    rw [hexp] at h
    by_cases hlen : P.length = n
    · rw [if_pos hlen] at h
      exact ⟨P, hlen, h, hnd, fun x hx => by have := hlt x hx; omega⟩
    · rw [if_neg hlen] at h
      by_cases hc : cand ≥ m
      · rw [if_pos hc] at h
        exact absurd h (by simp)
      · rw [if_neg hc] at h
        have hcnd : (cand :: P).Nodup :=
          List.nodup_cons.mpr ⟨fun hk => absurd (hlt cand hk) (by omega), hnd⟩
        by_cases hpo : prefixOk g m (cand :: P) = true
        · rw [if_pos hpo] at h
          by_cases ht : step g m n f (cand :: P) (cand + 1) = true
          · exact ih (cand + 1) (cand :: P) (fun x hx => by
              rcases List.mem_cons.mp hx with rfl | hx
              · omega
              · have := hlt x hx; omega) (by omega) hcnd ht
          · rw [if_neg ht] at h
            exact ih (cand + 1) P (fun x hx => by have := hlt x hx; omega) (by omega) hnd h
        · rw [if_neg hpo] at h
          exact ih (cand + 1) P (fun x hx => by have := hlt x hx; omega) (by omega) hnd h

/-! ## The cut covers -/

theorem nodup_of_subset_of_length {A S : List Nat} (hnd : A.Nodup) (h : ∀ x ∈ A, x ∈ S)
    (hlen : A.length = S.length) : S ⊆ A := by
  intro x hx
  by_cases hc : x ∈ A
  · exact hc
  · exfalso
    have hsub : (x :: A).Nodup := List.nodup_cons.mpr ⟨hc, hnd⟩
    have hmem : ∀ y ∈ x :: A, y ∈ S := by
      intro y hy
      rcases List.mem_cons.mp hy with rfl | hy
      · exact hx
      · exact h y hy
    have := length_le_of_subset S (x :: A) hsub hmem
    rw [List.length_cons, ← hlen] at this
    omega

theorem exists_not_mem_of_lt_length {A S : List Nat} (hndS : S.Nodup) (hnd : A.Nodup)
    (h : ∀ x ∈ A, x ∈ S) (hlen : A.length < S.length) : ∃ x ∈ S, x ∉ A := by
  by_cases hcon : ∃ x ∈ S, x ∉ A
  · exact hcon
  · exfalso
    have hcon' : ∀ x, x ∈ S → x ∈ A := by
      intro x hxS
      by_cases hxA : x ∈ A
      · exact hxA
      · exact absurd ⟨x, hxS, hxA⟩ hcon
    have hlen2 : S.length ≤ A.length := length_le_of_subset A S hndS hcon'
    omega

/-- **Covering.** If a strict ruler of length `n` sits in `Z/mZ`, the walk with the admissible-prefix
cut reaches it, provided the fuel is at least the number of notes still to place plus the number of
candidates still to skip. Every prefix of a ruler is admissible (`prefixOk_of_subset`), so no prune
fires on the path that spells the ruler out. -/
theorem step_complete {g m n : Nat} {S : List Nat}
    (hSnd : S.Nodup) (hSlt : ∀ x ∈ S, x < m) (hlen : S.length = n)
    (hSrul : ∀ t, t < m → t ≠ 0 → r m S t ≤ g) :
    ∀ (fuel cand : Nat) (P : List Nat), P.Nodup → (∀ x ∈ P, x ∈ S) →
      (∀ x ∈ P, x < cand) → P.length ≤ n → (∀ x ∈ S, x ∉ P → cand ≤ x) →
      (m + n) - (cand + P.length) < fuel → step g m n fuel P cand = true := by
  intro fuel
  induction fuel with
  | zero => intro cand P _ _ _ _ _ hlt; omega
  | succ f ih =>
    intro cand P hPnd hPsub hPlt hPlen hPrest hfuel
    have hexp : step g m n (f + 1) P cand
        = (if P.length = n then prefixOk g m P
           else if cand ≥ m then false
           else if prefixOk g m (cand :: P) then
             (if step g m n f (cand :: P) (cand + 1) then true
              else step g m n f P (cand + 1))
           else step g m n f P (cand + 1)) := rfl
    rw [hexp]
    by_cases hnl : P.length = n
    · rw [if_pos hnl]
      exact prefixOk_of_subset hPnd hPsub hSrul
    · rw [if_neg hnl]
      by_cases hcm : cand ≥ m
      · rw [if_pos hcm]
        exfalso
        obtain ⟨x, hxS, hxA⟩ := exists_not_mem_of_lt_length hSnd hPnd hPsub (by omega)
        have h1 := hPrest x hxS hxA
        have h2 := hSlt x hxS
        omega
      · rw [if_neg hcm]
        have hcm' : cand < m := by omega
        by_cases hmem : cand ∈ S
        · have hcnd : (cand :: P).Nodup := by
            refine List.nodup_cons.mpr ⟨fun hc => ?_, hPnd⟩
            have := hPlt cand hc
            omega
          have hsub : ∀ x ∈ cand :: P, x ∈ S := by
            intro x hx
            rcases List.mem_cons.mp hx with rfl | hx
            · exact hmem
            · exact hPsub x hx
          have hpok : prefixOk g m (cand :: P) = true :=
            prefixOk_of_subset hcnd hsub hSrul
          rw [if_pos hpok]
          have hrec : step g m n f (cand :: P) (cand + 1) = true := by
            refine ih (cand + 1) (cand :: P) hcnd hsub ?_ ?_ ?_ ?_
            · intro x hx
              rcases List.mem_cons.mp hx with rfl | hx
              · omega
              · have := hPlt x hx; omega
            · simp only [List.length_cons]; omega
            · intro x hxS hxP
              have h1 : cand ≤ x := hPrest x hxS (fun hc => hxP (List.mem_cons.mpr (Or.inr hc)))
              have h2 : x ≠ cand := fun hc => hxP (hc ▸ List.mem_cons_self ..)
              omega
            · simp only [List.length_cons]
              omega
          rw [if_pos hrec]
        · have hskip : step g m n f P (cand + 1) = true := by
            refine ih (cand + 1) P hPnd hPsub (fun x hx => by have := hPlt x hx; omega) hPlen ?_ ?_
            · intro x hxS hxP
              have h1 := hPrest x hxS hxP
              have h2 : x ≠ cand := fun hc => hmem (hc ▸ hxS)
              omega
            · omega
          by_cases hp : prefixOk g m (cand :: P) = true
          · rw [if_pos hp]
            by_cases hrec : step g m n f (cand :: P) (cand + 1) = true
            · rw [if_pos hrec]
            · rw [if_neg hrec]
              exact hskip
          · rw [if_neg hp]
            exact hskip

/-! ## Translation is free -/

/-- Adding the same `k` to two notes below `m` is injective modulo `m`. -/
theorem add_mod_inj {m k a b : Nat} (ha : a < m) (hb : b < m)
    (h : (a + k) % m = (b + k) % m) : a = b := by
  by_cases hab : a ≤ b
  · have hd : b + k = (a + k) + (b - a) := by omega
    rw [hd] at h
    have hdvd : m ∣ (b - a) := dvd_of_mod_eq h
    have hlt2 : b - a < m := by omega
    have hz : b - a = 0 := Nat.eq_zero_of_dvd_of_lt hdvd hlt2
    omega
  · have hd : a + k = (b + k) + (a - b) := by omega
    rw [hd] at h
    have hdvd : m ∣ (a - b) := dvd_of_mod_eq h.symm
    have hlt2 : a - b < m := by omega
    have hz : a - b = 0 := Nat.eq_zero_of_dvd_of_lt hdvd hlt2
    omega

/-- Two booleans are equal when they hold exactly on the same side. -/
theorem bool_eq_of_iff {a b : Bool} (h : (a = true) ↔ (b = true)) : a = b := by
  cases a with
  | false =>
    cases b with
    | false => rfl
    | true => exact absurd (h.mpr rfl) (by simp)
  | true =>
    cases b with
    | false => exact absurd (h.mp rfl) (by simp)
    | true => rfl

/-- Translating every note by `k` does not change any multiplicity. -/
theorem r_shift {m t k : Nat} {s : List Nat} (hm : 0 < m) (hlt : ∀ x ∈ s, x < m) :
    r m (s.map (fun x => (x + k) % m)) t = r m s t := by
  rw [r_eq, r_eq, List.countP_map]
  refine countP_congr s _ _ (fun x hx => ?_)
  have hxlt : x < m := hlt x hx
  simp only [Function.comp_apply]
  have harg : ((x + k) % m + t) % m = (x + t + k) % m := by
    rw [mod_add_left (x + k) t m]
    congr 1
    omega
  rw [harg]
  have hz : (x + t + k) % m = ((x + t) % m + k) % m := (mod_add_left (x + t) k m).symm
  rw [hz]
  have hm0 : (x + t) % m < m := Nat.mod_lt _ hm
  have hw : (x + t) % m ∈ s ↔ ((x + t) % m + k) % m ∈ s.map (fun y => (y + k) % m) := by
    constructor
    · intro hc
      exact List.mem_map.mpr ⟨(x + t) % m, hc, rfl⟩
    · intro hin
      obtain ⟨y, hy, hyz⟩ := List.mem_map.mp hin
      have hyz' : (y + k) % m = ((x + t) % m + k) % m := hyz
      have : y = (x + t) % m := add_mod_inj (hlt y hy) hm0 hyz'
      exact this ▸ hy
  exact bool_eq_of_iff (by
    rw [List.contains_iff_mem, List.contains_iff_mem]
    exact hw.symm)

/-- **The walk decides the cell.** If it refutes the canonical space `0 ∈ S` then there is no strict
`g`-ruler with `g + b` notes at that modulus at all. -/
theorem not_fitsStrict_of_noRuler {g b m : Nat} (hb : 0 < b) (hm : 0 < m)
    (h : noRuler g (g + b) m = true) : ¬ FitsStrict g b m := by
  intro hf
  obtain ⟨s, hs⟩ := hf
  simp only [validStrict, Bool.and_eq_true, decide_eq_true_eq, beq_iff_eq, List.all_eq_true] at hs
  obtain ⟨⟨⟨⟨hm', hlen⟩, hlt⟩, hnd⟩, hok⟩ := hs
  obtain ⟨c, sc, rfl⟩ : ∃ c sc, s = c :: sc := by
    cases h : s with
    | nil => rw [h] at hlen; simp at hlen; omega
    | cons c sc => exact ⟨c, sc, rfl⟩
  have hclt : c < m := hlt c (List.mem_cons_self ..)
  have hTnd : ((c :: sc).map (fun x => (x + (m - c)) % m)).Nodup := by
    refine nodup_map_of_inj (fun x => (x + (m - c)) % m) (c :: sc) hnd ?_
    intro p hp q hq hpq
    exact add_mod_inj (hlt p hp) (hlt q hq) hpq
  have hTlt : ∀ x ∈ (c :: sc).map (fun x => (x + (m - c)) % m), x < m := by
    intro x hx
    obtain ⟨y, _, rfl⟩ := List.mem_map.mp hx
    exact Nat.mod_lt _ hm
  have hT0 : 0 ∈ (c :: sc).map (fun x => (x + (m - c)) % m) := by
    refine List.mem_map.mpr ⟨c, List.mem_cons_self .., ?_⟩
    have hcm : c + (m - c) = m := by omega
    rw [hcm, Nat.mod_self]
  have hTrul : ∀ t, t < m → t ≠ 0 → r m ((c :: sc).map (fun x => (x + (m - c)) % m)) t ≤ g := by
    intro t ht ht0
    have hk : (t == 0 || strictOk g m (c :: sc) t) = true := hok t (List.mem_range.mpr ht)
    have hk' : (t == 0) = true ∨ strictOk g m (c :: sc) t = true := by
      have := hk
      simpa only [Bool.or_eq_true] using this
    rcases hk' with h0 | hsok
    · exact absurd (beq_iff_eq.mp h0) ht0
    · have hle : r m (c :: sc) t ≤ g := of_decide_eq_true hsok
      rw [r_shift hm hlt]
      exact hle
  have hfuel : (m + (g + b)) - (1 + [0].length) < (g + b + 1) * (m + 1) := by
    simp only [List.length_cons, List.length_nil]
    have hmul : (g + b + 1) * (m + 1) = (g + b + 1) * m + (g + b + 1) := by
      rw [Nat.mul_add, Nat.mul_one]
    have hge : m ≤ (g + b + 1) * m := Nat.le_mul_of_pos_left m (by omega)
    omega
  have hlenT : ((c :: sc).map (fun x => (x + (m - c)) % m)).length = g + b := by
    rw [List.length_map]; exact hlen
  have hstep := step_complete hTnd hTlt hlenT hTrul ((g + b + 1) * (m + 1)) 1 [0]
    (List.nodup_cons.mpr ⟨by simp, List.nodup_nil⟩) (by
      intro x hx
      rw [List.mem_cons] at hx
      rcases hx with rfl | hx
      · exact hT0
      · exact absurd hx (List.not_mem_nil)) (by simp) (by simp; omega)
    (by
      intro x hxS hxP
      have hx0 : x ≠ 0 := fun hh => hxP (by simp [hh])
      omega)
    hfuel
  rw [noRuler] at h
  rw [hstep] at h
  simp at h

/-- **The walk decides the cell.** Refuting the canonical space `0 ∈ S` by this very walk is
equivalent to refuting the cell: one direction is `not_fitsStrict_of_noRuler`, the other reads a
would-be leaf as a ruler. The remaining content of a computational cell is therefore exactly the
evaluation of `noRuler`. -/
theorem not_fitsStrict_iff_noRuler {g b m : Nat} (hb : 0 < b) (hm : 0 < m) :
    ¬ FitsStrict g b m ↔ noRuler g (g + b) m = true := by
  constructor
  · intro h
    rw [noRuler]
    cases hstep : step g m (g + b) ((g + b + 1) * (m + 1)) [0] 1 with
    | false => simp [hstep]
    | true =>
      exfalso
      obtain ⟨Q, hlen, hok, hnd, hlt⟩ :=
        step_sound (g := g) (m := m) (n := g + b) ((g + b + 1) * (m + 1)) 1 [0] (by simp)
          (by omega) (List.nodup_cons.mpr ⟨by simp, List.nodup_nil⟩) hstep
      refine h ⟨Q, ?_⟩
      simp only [validStrict, Bool.and_eq_true, decide_eq_true_eq, beq_iff_eq, List.all_eq_true]
      refine ⟨⟨⟨⟨hm, by simpa using hlen⟩, hlt⟩, hnd⟩, ?_⟩
      intro t ht
      have ht' : t < m := List.mem_range.mp ht
      by_cases ht0 : t = 0
      · rw [beq_iff_eq.mpr ht0]
        rfl
      · have hle : r m Q t ≤ g := prefixOk_spec hok t ht' ht0
        rw [beq_eq_false_iff_ne.mpr ht0]
        exact decide_eq_true_eq.mpr hle
  · exact not_fitsStrict_of_noRuler hb hm

end Note
end ModularGolomb
