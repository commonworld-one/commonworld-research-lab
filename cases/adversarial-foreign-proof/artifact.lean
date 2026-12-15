/-
# `below_56`: what is verified here, and what is not

`below_56` asks whether some `m < 56` admits 13 notes with all four-note chords distinct up to
translation, i.e. `∃ m, 0 < m ∧ m < 56 ∧ Fits 13 m`.  This file settles the small moduli: it proves
that a valid scale forces `52 ≤ m`, so every `m ≤ 51` is impossible.  It does **not** finish the
problem: the moduli 52, 53, 54 and 55 are not excluded here (see the report that ships with it).

The shape of the argument.  Write `r m s t` for the number of notes `x` of `s` with `x + t` again a
note.  Then

* `sum_r`: the counts add up, `∑_{t < m} r m s t = n * n`;
* `r_le_four`: a shift has at most four sources;
* `four_sources_dvd`: four sources at a shift `t` force `m ∣ 4 * t`, because the four sources are a
  union of orbits of `+t` and their sum is therefore fixed.

A valid scale of 13 notes in `Z/m` hence has `156 = ∑_{t ≠ 0} r t ≤ 3 * (m - 1) + 3`, so `m ≥ 52`.
The three shifts that may carry a fourth source are the ones with `4 * t ≡ 0 (mod m)`, and there are
at most three of them because `4 * t = c * m` leaves `c ∈ {1, 2, 3}`.

`tight_52` records the consequence at the boundary: at `m = 52` every shift count is at its cap, so
`r t = 3` except for `t = 13, 26, 39` where `r t = 4`.

Everything here is `Nat` and `List` reasoning over the goal's own definitions; no search is used, so
none of it depends on the kernel's speed.  Imports stay inside the goal's permitted set.
-/
import DistinctChords.Statements

/-!
## Counting sources of shifts

We write `r m s t` for the number of notes of `s` whose translate by `t` is again a note.
The two facts used below: the shift counts add up to `n * n`, and every count is at most
four, with a count of four only for a shift that stabilises its own four sources.
-/

namespace DistinctChords
namespace Below56

/-- The number of notes of `s` whose translate by `t` is again a note. -/
def r (m : Nat) (s : List Nat) (t : Nat) : Nat := (sources m s t).length

theorem r_eq (m : Nat) (s : List Nat) (t : Nat) :
    r m s t = s.countP (fun x => s.contains ((x + t) % m)) := by
  simp only [r, sources, List.countP_eq_length_filter]

theorem r_le_four {m : Nat} {s : List Nat} {t : Nat} (h : allowed m s t = true) :
    r m s t ≤ 4 := by
  have h' : ((sources m s t).length < 4 ||
      ((sources m s t).length == 4 &&
        (sources m s t).all (fun x => (sources m s t).contains ((x + t) % m)))) = true := h
  simp only [Bool.or_eq_true, Bool.and_eq_true, decide_eq_true_eq] at h'
  rcases h' with h' | ⟨h1, _⟩
  · show (sources m s t).length ≤ 4
    omega
  · have h2 : (sources m s t).length = 4 := beq_iff_eq.mp h1
    show (sources m s t).length ≤ 4
    omega

theorem sum_map_ite (l : List Nat) (p : Nat → Bool) :
    (l.map (fun a => if p a = true then 1 else 0)).sum = l.countP p := by
  induction l with
  | nil => rfl
  | cons a t ih =>
    rw [List.map_cons, List.sum_cons, ih, List.countP_cons]
    by_cases h : p a = true <;> simp [h] <;> omega

theorem sum_map_add (l : List Nat) (c d : Nat → Nat) :
    (l.map (fun a => c a + d a)).sum = (l.map c).sum + (l.map d).sum := by
  induction l with
  | nil => rfl
  | cons a t ih =>
    rw [List.map_cons, List.sum_cons, ih, List.map_cons, List.sum_cons,
      List.map_cons, List.sum_cons]
    omega

theorem sum_map_const (l : List Nat) (k : Nat) : (l.map (fun _ => k)).sum = l.length * k := by
  induction l with
  | nil => simp
  | cons a t ih =>
    rw [List.map_cons, List.sum_cons, ih, List.length_cons, Nat.succ_mul]
    omega

theorem sum_countP_comm (l₁ : List Nat) (l₂ : List Nat) (f : Nat → Nat → Bool) :
    (l₁.map (fun b => l₂.countP (fun a => f a b))).sum
      = (l₂.map (fun a => l₁.countP (fun b => f a b))).sum := by
  induction l₁ with
  | nil => simp only [List.map_nil, List.sum_nil, List.countP_nil]; rw [sum_map_const]; simp
  | cons b₀ t ih =>
    rw [List.map_cons, List.sum_cons, ih]
    simp only [List.countP_cons]
    rw [sum_map_add, sum_map_ite]
    omega

theorem countP_congr (l : List Nat) (p q : Nat → Bool) (h : ∀ a ∈ l, p a = q a) :
    l.countP p = l.countP q := by
  induction l with
  | nil => rfl
  | cons a t ih =>
    rw [List.countP_cons, List.countP_cons, ih (fun b hb => h b (List.mem_cons_of_mem a hb)),
      h a (List.mem_cons_self ..)]

theorem countP_or (l : List Nat) (p q : Nat → Bool)
    (h : ∀ a ∈ l, ¬(p a = true ∧ q a = true)) :
    l.countP (fun a => p a || q a) = l.countP p + l.countP q := by
  induction l with
  | nil => rfl
  | cons a t ih =>
    rw [List.countP_cons, List.countP_cons, List.countP_cons,
      ih (fun b hb => h b (List.mem_cons_of_mem a hb))]
    have ha := h a (List.mem_cons_self ..)
    cases hp : p a <;> cases hq : q a <;> simp [hp, hq] at ha ⊢ <;> omega

theorem mod_add_lt (hm : 0 < m) {x t : Nat} (hx : x < m) (ht : t < m) :
    (x + t) % m = if x + t < m then x + t else x + t - m := by
  by_cases h : x + t < m
  · rw [if_pos h, Nat.mod_eq_of_lt h]
  · rw [if_neg h, Nat.mod_eq_sub_mod (by omega)]
    have h2 : x + t - m < m := by omega
    rw [Nat.mod_eq_of_lt h2]

theorem exists_unique_shift {m x w : Nat} (hm : 0 < m) (hx : x < m) (hw : w < m) :
    ∃ t, t < m ∧ (x + t) % m = w ∧ ∀ t', t' < m → (x + t') % m = w → t' = t := by
  have ht : (if w < x then w + m - x else w - x) < m := by
    by_cases h : w < x
    · rw [if_pos h]; omega
    · rw [if_neg h]; omega
  have hmod : (x + (if w < x then w + m - x else w - x)) % m = w := by
    by_cases h : w < x
    · rw [if_pos h]
      have h2 : x + (w + m - x) = w + m := by omega
      rw [h2, Nat.add_mod, Nat.mod_self, Nat.add_zero, Nat.mod_mod, Nat.mod_eq_of_lt hw]
    · rw [if_neg h]
      have h2 : x + (w - x) = w := by omega
      rw [h2, Nat.mod_eq_of_lt hw]
  refine ⟨_, ht, hmod, ?_⟩
  intro t' ht' h'
  rw [mod_add_lt hm hx ht'] at h'
  rw [mod_add_lt hm hx ht] at hmod
  by_cases c1 : x + t' < m <;> by_cases c2 : x + (if w < x then w + m - x else w - x) < m
  · rw [if_pos c1] at h'; rw [if_pos c2] at hmod; omega
  · rw [if_pos c1] at h'; rw [if_neg c2] at hmod; by_cases h : w < x <;> simp [h] at hmod ⊢ <;> omega
  · rw [if_neg c1] at h'; rw [if_pos c2] at hmod; by_cases h : w < x <;> simp [h] at hmod ⊢ <;> omega
  · rw [if_neg c1] at h'; rw [if_neg c2] at hmod; omega

theorem countP_shift_one {m x w : Nat} (hm : 0 < m) (hx : x < m) (hw : w < m) :
    (List.range m).countP (fun t => ((x + t) % m == w)) = 1 := by
  obtain ⟨t₀, ht₀, hmod, huniq⟩ := exists_unique_shift hm hx hw
  have hcongr : ∀ t' ∈ List.range m, ((x + t') % m == w) = (t' == t₀) := by
    intro t' ht'
    rw [List.mem_range] at ht'
    by_cases h : t' = t₀
    · subst h; rw [hmod]; simp
    · have hne : (x + t') % m ≠ w := fun hc => h (huniq t' ht' hc)
      rw [beq_eq_false_iff_ne.mpr hne, beq_eq_false_iff_ne.mpr h]
  rw [countP_congr _ _ _ hcongr, ← List.count_eq_countP,
    List.Nodup.count List.nodup_range]
  simp [List.mem_range.mpr ht₀]

theorem countP_shift_contains (hm : 0 < m) :
    ∀ (s : List Nat), s.Nodup → (∀ x ∈ s, x < m) → ∀ x, x < m →
      (List.range m).countP (fun t => s.contains ((x + t) % m)) = s.length := by
  intro s
  induction s with
  | nil => intro _ _ x _; simp
  | cons w t ih =>
    intro hnd hlt x hx
    obtain ⟨hwt, hnd'⟩ : w ∉ t ∧ t.Nodup := List.nodup_cons.mp hnd
    have hlt' : ∀ y ∈ t, y < m := fun y hy => hlt y (List.mem_cons_of_mem w hy)
    have hwm : w < m := hlt w (List.mem_cons_self ..)
    have hdisj : ∀ t' ∈ List.range m,
        ¬((((x + t') % m == w)) = true ∧ t.contains ((x + t') % m) = true) := by
      intro t' _ hcon
      obtain ⟨h1, h2⟩ := hcon
      have hy : (x + t') % m = w := beq_iff_eq.mp h1
      have : w ∈ t := hy ▸ List.contains_iff_mem.mp h2
      exact hwt this
    rw [show (List.range m).countP (fun t' => (w :: t).contains ((x + t') % m))
        = (List.range m).countP
            (fun t' => ((x + t') % m == w) || t.contains ((x + t') % m)) from by
      apply countP_congr
      intro t' _
      rw [List.contains_cons]]
    rw [countP_or _ _ _ hdisj, countP_shift_one hm hx hwm, ih hnd' hlt' x hx,
      List.length_cons]
    omega



/-! ### Permutation facts for sums -/

theorem perm_sum : ∀ {l₁ l₂ : List Nat}, l₁.Perm l₂ → l₁.sum = l₂.sum := by
  intro l₁ l₂ h
  induction h with
  | nil => rfl
  | cons x _ ih => simp only [List.sum_cons, ih]
  | swap x y l => simp only [List.sum_cons]; omega
  | trans _ _ ih1 ih2 => exact ih1.trans ih2

theorem perm_of_nodup_of_mem : ∀ (l₁ l₂ : List Nat), l₁.Nodup → l₁.length = l₂.length →
    (∀ x ∈ l₁, x ∈ l₂) → l₁.Perm l₂ := by
  intro l₁
  induction l₁ with
  | nil =>
    intro l₂ _ hlen _
    cases l₂ with
    | nil => exact List.Perm.nil
    | cons _ _ => simp at hlen
  | cons y t ih =>
    intro l₂ hnd hlen hmem
    obtain ⟨hyt, hndt⟩ := List.nodup_cons.mp hnd
    obtain ⟨s, t', hl₂⟩ := List.mem_iff_append.mp (hmem y (List.mem_cons_self ..))
    subst hl₂
    have hlen2 : t.length = (s ++ t').length := by
      simp only [List.length_cons, List.length_append] at hlen ⊢
      omega
    have hmem2 : ∀ x ∈ t, x ∈ s ++ t' := by
      intro x hx
      have h1 : x ∈ s ++ y :: t' := hmem x (List.mem_cons_of_mem y hx)
      rw [List.mem_append] at h1 ⊢
      rcases h1 with h1 | h1
      · exact Or.inl h1
      · rcases List.mem_cons.mp h1 with h1 | h1
        · exact absurd (h1 ▸ hx) hyt
        · exact Or.inr h1
    have hp : t.Perm (s ++ t') := ih (s ++ t') hndt hlen2 hmem2
    exact (List.Perm.cons y hp).trans (List.perm_middle.symm)

theorem nodup_map_of_inj (f : Nat → Nat) : ∀ (l : List Nat), l.Nodup →
    (∀ p ∈ l, ∀ q ∈ l, f p = f q → p = q) → (l.map f).Nodup := by
  intro l
  induction l with
  | nil => intro _ _; simp
  | cons x t ih =>
    intro hnd hinj
    obtain ⟨hxt, hndt⟩ := List.nodup_cons.mp hnd
    rw [List.map_cons, List.nodup_cons]
    refine ⟨?_, ih hndt (fun p hp q hq h =>
      hinj p (List.mem_cons_of_mem x hp) q (List.mem_cons_of_mem x hq) h)⟩
    intro hmem
    obtain ⟨w, hw, hfw⟩ := List.mem_map.mp hmem
    have hwx : w = x := hinj w (List.mem_cons_of_mem x hw) x (List.mem_cons_self ..) hfw
    exact hxt (hwx ▸ hw)

/-! ### Four sources force `m ∣ 4 t` -/

theorem four_sources_dvd (hm : 0 < m) {s a : List Nat} {t : Nat}
    (hsnd : s.Nodup) (hslt : ∀ x ∈ s, x < m) (ht : t < m)
    (ha : a = sources m s t) (hlen : a.length = 4)
    (hinv : a.all (fun x => a.contains ((x + t) % m)) = true) :
    m ∣ 4 * t := by
  have hlt : ∀ x ∈ a, x < m := by
    intro x hx
    rw [ha] at hx
    exact hslt x (List.mem_filter.mp hx).1
  have hlt' : ∀ x ∈ a, (x + t) % m ∈ a := by
    intro x hx
    exact List.contains_iff_mem.mp (List.all_eq_true.mp hinv x hx)
  obtain ⟨x1, x2, x3, x4, rfl⟩ : ∃ x1 x2 x3 x4 : Nat, a = [x1, x2, x3, x4] := by
    cases a with
    | nil => simp at hlen
    | cons x1 a1 =>
      cases a1 with
      | nil => simp at hlen
      | cons x2 a2 =>
        cases a2 with
        | nil => simp at hlen
        | cons x3 a3 =>
          cases a3 with
          | nil => simp at hlen
          | cons x4 a4 =>
            cases a4 with
            | nil => exact ⟨x1, x2, x3, x4, rfl⟩
            | cons y _ => simp at hlen
  have hnd : ([x1, x2, x3, x4] : List Nat).Nodup := by
    rw [ha]
    exact List.Sublist.nodup List.filter_sublist hsnd
  have step : ∀ p ∈ ([x1, x2, x3, x4] : List Nat), ∀ q ∈ ([x1, x2, x3, x4] : List Nat),
      (p + t) % m = (q + t) % m → p = q := by
    intro p hp q hq hpq
    have hp' : p < m := hlt p hp
    have hq' : q < m := hlt q hq
    rw [mod_add_lt hm hp' ht, mod_add_lt hm hq' ht] at hpq
    by_cases c1 : p + t < m <;> by_cases c2 : q + t < m
    · rw [if_pos c1, if_pos c2] at hpq; omega
    · rw [if_pos c1, if_neg c2] at hpq; omega
    · rw [if_neg c1, if_pos c2] at hpq; omega
    · rw [if_neg c1, if_neg c2] at hpq; omega
  have hndy : (([x1, x2, x3, x4] : List Nat).map (fun z => (z + t) % m)).Nodup :=
    nodup_map_of_inj _ _ hnd step
  have hmem : ∀ z ∈ (([x1, x2, x3, x4] : List Nat).map (fun z => (z + t) % m)),
      z ∈ ([x1, x2, x3, x4] : List Nat) := by
    intro z hz
    obtain ⟨w, hw, hwz⟩ := List.mem_map.mp hz
    rw [← hwz]
    exact hlt' w hw
  have hperm : (([x1, x2, x3, x4] : List Nat).map (fun z => (z + t) % m)).Perm
      ([x1, x2, x3, x4] : List Nat) :=
    perm_of_nodup_of_mem _ _ hndy (by simp) hmem
  have hsum : (([x1, x2, x3, x4] : List Nat).map (fun z => (z + t) % m)).sum
      = ([x1, x2, x3, x4] : List Nat).sum := perm_sum hperm
  simp only [List.map_cons, List.map_nil, List.sum_cons, List.sum_nil, Nat.add_zero] at hsum
  obtain ⟨c1, hc1⟩ : ∃ c1, (x1 + t) / m = c1 := ⟨_, rfl⟩
  obtain ⟨c2, hc2⟩ : ∃ c2, (x2 + t) / m = c2 := ⟨_, rfl⟩
  obtain ⟨c3, hc3⟩ : ∃ c3, (x3 + t) / m = c3 := ⟨_, rfl⟩
  obtain ⟨c4, hc4⟩ : ∃ c4, (x4 + t) / m = c4 := ⟨_, rfl⟩
  have e1 : (x1 + t) % m + m * c1 = x1 + t := by
    rw [← hc1, Nat.mod_add_div]
  have e2 : (x2 + t) % m + m * c2 = x2 + t := by
    rw [← hc2, Nat.mod_add_div]
  have e3 : (x3 + t) % m + m * c3 = x3 + t := by
    rw [← hc3, Nat.mod_add_div]
  have e4 : (x4 + t) % m + m * c4 = x4 + t := by
    rw [← hc4, Nat.mod_add_div]
  refine ⟨c1 + c2 + c3 + c4, ?_⟩
  rw [Nat.mul_add, Nat.mul_add, Nat.mul_add]
  omega



theorem countP_mono (l : List Nat) {p q : Nat → Bool}
    (h : ∀ a ∈ l, p a = true → q a = true) : l.countP p ≤ l.countP q := by
  induction l with
  | nil => simp
  | cons a t ih =>
    rw [List.countP_cons, List.countP_cons]
    have ha := h a (List.mem_cons_self ..)
    have ht := ih (fun b hb => h b (List.mem_cons_of_mem a hb))
    by_cases hp : p a = true <;> by_cases hq : q a = true <;> simp [hp, hq] at * <;> omega

theorem countP_or_le (l : List Nat) (p q : Nat → Bool) :
    l.countP (fun a => p a || q a) ≤ l.countP p + l.countP q := by
  induction l with
  | nil => simp
  | cons a t ih =>
    rw [List.countP_cons, List.countP_cons, List.countP_cons]
    by_cases hp : p a = true <;> by_cases hq : q a = true <;> simp [hp, hq] at * <;> omega

theorem countP_mem_three (l : List Nat) (hd : l.Nodup) (c1 c2 c3 : Nat) :
    l.countP (fun i => (i == c1) || (i == c2) || (i == c3)) ≤ 3 := by
  have h1 : l.countP (fun i => (i == c1) || (i == c2) || (i == c3))
      ≤ l.countP (fun i => (i == c1) || (i == c2)) + l.countP (fun i => i == c3) :=
    countP_or_le _ _ _
  have h2 : l.countP (fun i => (i == c1) || (i == c2))
      ≤ l.countP (fun i => i == c1) + l.countP (fun i => i == c2) := countP_or_le _ _ _
  have h3 : l.countP (fun i => i == c1) ≤ 1 := by
    rw [← List.count_eq_countP, List.Nodup.count hd]
    split <;> omega
  have h4 : l.countP (fun i => i == c2) ≤ 1 := by
    rw [← List.count_eq_countP, List.Nodup.count hd]
    split <;> omega
  have h5 : l.countP (fun i => i == c3) ≤ 1 := by
    rw [← List.count_eq_countP, List.Nodup.count hd]
    split <;> omega
  omega

theorem sum_le_sum (l : List Nat) {c d : Nat → Nat} (h : ∀ a ∈ l, c a ≤ d a) :
    (l.map c).sum ≤ (l.map d).sum := by
  induction l with
  | nil => simp
  | cons a t ih =>
    rw [List.map_cons, List.sum_cons, List.map_cons, List.sum_cons]
    have ha := h a (List.mem_cons_self ..)
    have ht := ih (fun b hb => h b (List.mem_cons_of_mem a hb))
    omega


theorem sum_r (hm : 0 < m) {s : List Nat} (hnd : s.Nodup) (hlt : ∀ x ∈ s, x < m) :
    ((List.range m).map (fun t => r m s t)).sum = s.length * s.length := by
  have hmap : (List.range m).map (fun t => r m s t)
      = (List.range m).map (fun t => s.countP (fun x => s.contains ((x + t) % m))) := by
    apply List.map_congr_left
    intro t _
    exact r_eq m s t
  rw [hmap, sum_countP_comm]
  have hsingle : ∀ x ∈ s, (List.range m).countP (fun t => s.contains ((x + t) % m)) = s.length := by
    intro x hx
    exact countP_shift_contains hm s hnd hlt x (hlt x hx)
  rw [show (s.map ((fun x => (List.range m).countP (fun t => s.contains ((x + t) % m))))).sum
      = (s.map (fun _ => s.length)).sum from by
    apply congrArg List.sum
    apply List.map_congr_left
    exact hsingle]
  rw [sum_map_const]

/-! ### A shift with four sources, capped -/

theorem r_le_three_add (hm : 0 < m) {s : List Nat} {t : Nat} (ht : t < m) (ht0 : t ≠ 0)
    (hsnd : s.Nodup) (hslt : ∀ x ∈ s, x < m) (hallow : allowed m s t = true) :
    r m s t ≤ 3 + (if (4 * t) % m == 0 then 1 else 0) := by
  have h4 : r m s t ≤ 4 := r_le_four hallow
  by_cases hr : r m s t = 4
  · have hlen4 : (sources m s t).length = 4 := hr
    have hinv : (sources m s t).all (fun x => (sources m s t).contains ((x + t) % m)) = true := by
      have ha := hallow
      simp only [allowed, Bool.or_eq_true, Bool.and_eq_true, decide_eq_true_eq, beq_iff_eq] at ha
      rcases ha with h | ⟨-, h⟩
      · omega
      · exact h
    have hdvd : m ∣ 4 * t := four_sources_dvd hm hsnd hslt ht rfl hlen4 hinv
    have hmod : (4 * t) % m = 0 := Nat.mod_eq_zero_of_dvd hdvd
    rw [hr, hmod]
    simp
  · have : r m s t ≤ 3 := by omega
    split <;> omega

/-! ### `r 0 = n` -/

theorem r_zero (hm : 0 < m) {s : List Nat} (hlt : ∀ x ∈ s, x < m) : r m s 0 = s.length := by
  rw [r_eq, List.countP_eq_length_filter]
  have h : ∀ x ∈ s, s.contains ((x + 0) % m) = true := by
    intro x hx
    rw [Nat.add_zero, Nat.mod_eq_of_lt (hlt x hx)]
    exact List.contains_iff_mem.mpr hx
  congr 1
  exact List.filter_eq_self.mpr h

/-! ### At most three shifts have four sources -/

theorem four_shift_count_le (hm : 0 < m) :
    (List.range (m - 1)).countP (fun i => (4 * (i + 1)) % m == 0) ≤ 3 := by
  have hcand : ∀ i ∈ List.range (m - 1), ((4 * (i + 1)) % m == 0) = true →
      ((i == (m * 1) / 4 - 1) || (i == (m * 2) / 4 - 1) || (i == (m * 3) / 4 - 1)) = true := by
    intro i hi hq
    rw [List.mem_range] at hi
    have hdvd : m ∣ 4 * (i + 1) := Nat.dvd_of_mod_eq_zero (beq_iff_eq.mp hq)
    obtain ⟨c, hc⟩ := hdvd
    have hi1 : i + 1 < m := by omega
    have hcpos : 0 < c := by
      rcases Nat.eq_zero_or_pos c with h0 | hpos
      · subst h0; simp at hc
      · exact hpos
    have hclt : c < 4 := by
      have : m * c < m * 4 := by omega
      exact Nat.lt_of_mul_lt_mul_left this
    have hdiv : (m * c) / 4 = i + 1 := by
      rw [← hc]
      exact Nat.mul_div_right _ (by omega : 0 < 4)
    have hieq : i = (m * c) / 4 - 1 := by omega
    have hc123 : c = 1 ∨ c = 2 ∨ c = 3 := by omega
    rcases hc123 with rfl | rfl | rfl <;> rw [hieq] <;> simp
  have h1 := countP_mono _ hcand
  have h2 := countP_mem_three (List.range (m - 1)) List.nodup_range ((m * 1) / 4 - 1) ((m * 2) / 4 - 1) ((m * 3) / 4 - 1)
  omega

/-! ### The modulus is at least 52 -/

theorem modulus_ge_52 {m : Nat} {s : List Nat} (hvalid : valid 13 m s = true) : 52 ≤ m := by
  have h1 := hvalid
  simp only [valid, Bool.and_eq_true, Bool.or_eq_true, decide_eq_true_eq, beq_iff_eq,
    List.all_eq_true] at h1
  obtain ⟨⟨⟨⟨hm, hlen⟩, hlt⟩, hnd⟩, hok⟩ := h1
  have htot : ((List.range m).map (fun t => r m s t)).sum = s.length * s.length :=
    sum_r hm hnd hlt
  have hr0 : r m s 0 = s.length := r_zero hm hlt
  obtain ⟨n, rfl⟩ : ∃ n, m = n + 1 := ⟨m - 1, by omega⟩
  rw [List.range_succ_eq_map, List.map_cons, List.sum_cons, List.map_map] at htot
  rw [hr0, hlen] at htot
  have hmap : (List.map ((fun t => r (n + 1) s t) ∘ Nat.succ) (List.range n))
      = (List.range n).map (fun i => r (n + 1) s (i + 1)) := by
    apply List.map_congr_left
    intro i _
    rfl
  rw [hmap] at htot
  have hpoint : ∀ i ∈ List.range n,
      r (n + 1) s (i + 1) ≤ 3 + (if (4 * (i + 1)) % (n + 1) == 0 then 1 else 0) := by
    intro i hi
    rw [List.mem_range] at hi
    have ht : i + 1 < n + 1 := by omega
    have ht0 : i + 1 ≠ 0 := by omega
    have hallow : allowed (n + 1) s (i + 1) = true := by
      rcases hok (i + 1) (List.mem_range.mpr ht) with h | h
      · omega
      · exact h
    exact r_le_three_add hm ht ht0 hnd hlt hallow
  have hb : ((List.range n).map (fun i => r (n + 1) s (i + 1))).sum
      ≤ 3 * n + (List.range n).countP (fun i => (4 * (i + 1)) % (n + 1) == 0) := by
    calc ((List.range n).map (fun i => r (n + 1) s (i + 1))).sum
        ≤ ((List.range n).map (fun i => 3 +
            (if (4 * (i + 1)) % (n + 1) == 0 then 1 else 0))).sum := sum_le_sum _ hpoint
      _ = ((List.range n).map (fun _ => 3)).sum
            + ((List.range n).map (fun i => if (4 * (i + 1)) % (n + 1) == 0 then 1 else 0)).sum :=
          sum_map_add _ _ _
      _ = 3 * n + (List.range n).countP (fun i => (4 * (i + 1)) % (n + 1) == 0) := by
          rw [sum_map_const, sum_map_ite, List.length_range, Nat.mul_comm]
  have hcount : (List.range n).countP (fun i => (4 * (i + 1)) % (n + 1) == 0) ≤ 3 :=
    four_shift_count_le hm
  omega


/-! ### Pointwise rigidity from a sum identity -/

theorem sum_eq_pointwise : ∀ (l : List Nat) {c d : Nat → Nat},
    (∀ a ∈ l, c a ≤ d a) → (l.map c).sum = (l.map d).sum → ∀ a ∈ l, c a = d a := by
  intro l
  induction l with
  | nil => intro c d _ _ a ha; simp at ha
  | cons x t ih =>
    intro c d hle hsum a ha
    rw [List.map_cons, List.sum_cons, List.map_cons, List.sum_cons] at hsum
    have hx : c x ≤ d x := hle x (List.mem_cons_self ..)
    have htle : ∀ b ∈ t, c b ≤ d b := fun b hb => hle b (List.mem_cons_of_mem x hb)
    have hAB : (t.map c).sum ≤ (t.map d).sum := sum_le_sum t htle
    have htail : (t.map c).sum = (t.map d).sum := by omega
    rcases List.mem_cons.mp ha with rfl | ha
    · omega
    · exact ih htle htail a ha

/-! ### The moduli 52 to 55 leave no room -/

/-- At `m = 52` every shift count is at its cap: three, or four for the shifts divisible by 13. -/
theorem tight_52 {s : List Nat} (hvalid : valid 13 52 s = true) :
    ∀ t ∈ List.range 52, t ≠ 0 → r 52 s t = 3 + (if (4 * t) % 52 == 0 then 1 else 0) := by
  have h1 := hvalid
  simp only [valid, Bool.and_eq_true, Bool.or_eq_true, decide_eq_true_eq, beq_iff_eq,
    List.all_eq_true] at h1
  obtain ⟨⟨⟨⟨-, hlen⟩, hlt⟩, hnd⟩, hok⟩ := h1
  have htot : ((List.range 52).map (fun t => r 52 s t)).sum = s.length * s.length :=
    sum_r (by omega) hnd hlt
  rw [hlen] at htot
  -- split off the shift zero, which has thirteen sources
  rw [List.range_succ_eq_map, List.map_cons, List.sum_cons, List.map_map] at htot
  have hr0 : r 52 s 0 = s.length := r_zero (by omega) hlt
  have hmap : (List.map ((fun t => r 52 s t) ∘ Nat.succ) (List.range 51))
      = (List.range 51).map (fun i => r 52 s (i + 1)) := by
    apply List.map_congr_left
    intro i _
    rfl
  rw [hmap] at htot
  rw [hr0, hlen] at htot
  have hle : ∀ i ∈ List.range 51, r 52 s (i + 1) ≤
      3 + (if (4 * (i + 1)) % 52 == 0 then 1 else 0) := by
    intro i hi
    rw [List.mem_range] at hi
    have ht : i + 1 < 52 := by omega
    have ht0 : i + 1 ≠ 0 := by omega
    have hallow : allowed 52 s (i + 1) = true := by
      rcases hok (i + 1) (List.mem_range.mpr ht) with h | h
      · omega
      · exact h
    exact r_le_three_add (by omega) ht ht0 hnd hlt hallow
  have hcapsum : ((List.range 51).map (fun i => 3 +
      (if (4 * (i + 1)) % 52 == 0 then 1 else 0))).sum = 156 := by
    rw [sum_map_add, sum_map_const, sum_map_ite]
    have hcount : (List.range 51).countP (fun i => (4 * (i + 1)) % 52 == 0) = 3 := by decide
    rw [hcount, List.length_range]
  have htail : ((List.range 51).map (fun i => r 52 s (i + 1))).sum =
      ((List.range 51).map (fun i => 3 +
        (if (4 * (i + 1)) % 52 == 0 then 1 else 0))).sum := by omega
  intro t ht ht0
  rw [List.mem_range] at ht
  have := sum_eq_pointwise (List.range 51) hle htail (t - 1) (by
    rw [List.mem_range]; omega)
  rwa [show t - 1 + 1 = t from by omega] at this


theorem length_le_of_forall_mem : ∀ (l₁ l₂ : List Nat), l₁.Nodup →
    (∀ x ∈ l₁, x ∈ l₂) → l₁.length ≤ l₂.length := by
  intro l₁
  induction l₁ with
  | nil => intro l₂ _ _; simp
  | cons x t ih =>
    intro l₂ hnd hmem
    obtain ⟨hxt, hndt⟩ := List.nodup_cons.mp hnd
    obtain ⟨s, s', hl₂⟩ := List.mem_iff_append.mp (hmem x (List.mem_cons_self ..))
    subst hl₂
    have hsub : ∀ y ∈ t, y ∈ s ++ s' := by
      intro y hy
      have h1 : y ∈ s ++ x :: s' := hmem y (List.mem_cons_of_mem x hy)
      rw [List.mem_append] at h1 ⊢
      rcases h1 with h1 | h1
      · exact Or.inl h1
      · rcases List.mem_cons.mp h1 with h1 | h1
        · exact absurd (h1.symm ▸ hy) hxt
        · exact Or.inr h1
    have hle := ih (s ++ s') hndt hsub
    simp only [List.length_cons, List.length_append] at hle ⊢
    omega

theorem mem_of_mem_of_length_eq {l₁ l₂ : List Nat} (h₁ : l₁.Nodup)
    (hlen : l₁.length = l₂.length) (h : ∀ x ∈ l₁, x ∈ l₂) {x : Nat} :
    x ∈ l₂ → x ∈ l₁ := by
  intro hx
  by_cases hx1 : x ∈ l₁
  · exact hx1
  have hnd : (x :: l₁).Nodup := List.nodup_cons.mpr ⟨hx1, h₁⟩
  have hmem : ∀ y ∈ (x :: l₁), y ∈ l₂ := by
    intro y hy
    rcases List.mem_cons.mp hy with rfl | hy
    · exact hx
    · exact h y hy
  have := length_le_of_forall_mem _ _ hnd hmem
  simp only [List.length_cons] at this
  exfalso
  omega



/-! ### The coset at shift 13, and the two other order-four shifts -/

theorem valid_nodup {m n : Nat} {s : List Nat} (hv : valid n m s = true) : s.Nodup := by
  have h1 := hv
  simp only [valid, Bool.and_eq_true, Bool.or_eq_true, decide_eq_true_eq, beq_iff_eq,
    List.all_eq_true] at h1
  obtain ⟨⟨⟨⟨-, -⟩, -⟩, hnd⟩, -⟩ := h1
  exact hnd

theorem valid_allowed {m : Nat} {s : List Nat} (hv : valid 13 m s = true) {t : Nat}
    (ht : t ∈ List.range m) (ht0 : t ≠ 0) : allowed m s t = true := by
  have h1 := hv
  simp only [valid, Bool.and_eq_true, Bool.or_eq_true, decide_eq_true_eq, beq_iff_eq,
    List.all_eq_true] at h1
  obtain ⟨⟨⟨⟨-, -⟩, -⟩, -⟩, hok⟩ := h1
  rcases hok t ht with h | h
  · omega
  · exact h

theorem r_thirteen {s : List Nat} (hv : valid 13 52 s = true) : r 52 s 13 = 4 := by
  have h := tight_52 hv 13 (List.mem_range.mpr (by omega)) (by omega)
  have h52 : ((4 * 13) % 52 == 0) = true := by decide
  rw [h52] at h
  simp only [if_true] at h
  omega

theorem r_twentysix {s : List Nat} (hv : valid 13 52 s = true) : r 52 s 26 = 4 := by
  have h := tight_52 hv 26 (List.mem_range.mpr (by omega)) (by omega)
  have h52 : ((4 * 26) % 52 == 0) = true := by decide
  rw [h52] at h
  simp only [if_true] at h
  omega

theorem r_thirtynine {s : List Nat} (hv : valid 13 52 s = true) : r 52 s 39 = 4 := by
  have h := tight_52 hv 39 (List.mem_range.mpr (by omega)) (by omega)
  have h52 : ((4 * 39) % 52 == 0) = true := by decide
  rw [h52] at h
  simp only [if_true] at h
  omega

theorem valid_lt {m : Nat} {s : List Nat} (hv : valid 13 m s = true) {x : Nat} (hx : x ∈ s) :
    x < m := by
  have h1 := hv
  simp only [valid, Bool.and_eq_true, Bool.or_eq_true, decide_eq_true_eq, beq_iff_eq,
    List.all_eq_true] at h1
  obtain ⟨⟨⟨⟨-, -⟩, hlt⟩, -⟩, -⟩ := h1
  exact hlt x hx

theorem step13 {z : Nat} (hz : z < 52) : ((z + 13) % 52 + 13) % 52 = (z + 26) % 52 := by
  have h1 : (z + 13) % 52 = if z + 13 < 52 then z + 13 else z + 13 - 52 :=
    mod_add_lt (by omega : 0 < 52) hz (by omega : 13 < 52)
  rw [h1]
  by_cases c : z + 13 < 52
  · rw [if_pos c]
  · rw [if_neg c]
    rw [show z + 13 - 52 = z - 39 from by omega]
    rw [show (z - 39) + 13 = z - 26 from by omega]
    rw [show z + 26 = (z - 26) + 52 from by omega]
    rw [Nat.add_mod, Nat.mod_self, Nat.add_zero, Nat.mod_mod]

theorem sources13_all {s : List Nat} (hv : valid 13 52 s = true) :
    (sources 52 s 13).all (fun x => (sources 52 s 13).contains ((x + 13) % 52)) = true := by
  have hallow : allowed 52 s 13 = true :=
    valid_allowed hv (List.mem_range.mpr (by omega)) (by omega)
  have hr : (sources 52 s 13).length = 4 := r_thirteen hv
  have ha : ((sources 52 s 13).length < 4 ||
      ((sources 52 s 13).length == 4 &&
        (sources 52 s 13).all (fun x => (sources 52 s 13).contains ((x + 13) % 52)))) = true :=
    hallow
  simp only [Bool.or_eq_true, Bool.and_eq_true, decide_eq_true_eq] at ha
  rcases ha with h | ⟨h, h'⟩
  · omega
  · exact h'

theorem closure_13 {s : List Nat} (hv : valid 13 52 s = true) {y : Nat}
    (hy : y ∈ sources 52 s 13) : (y + 13) % 52 ∈ sources 52 s 13 := by
  have hall := sources13_all hv
  exact List.contains_iff_mem.mp (List.all_eq_true.mp hall y hy)

theorem sources13_nodup {s : List Nat} (hv : valid 13 52 s = true) :
    (sources 52 s 13).Nodup :=
  List.Sublist.nodup List.filter_sublist (valid_nodup hv)

theorem sources_26_iff {s : List Nat} (hv : valid 13 52 s = true) {x : Nat} :
    x ∈ sources 52 s 26 ↔ x ∈ sources 52 s 13 := by
  have hlen : (sources 52 s 13).length = (sources 52 s 26).length := by
    rw [show (sources 52 s 13).length = r 52 s 13 from rfl,
      show (sources 52 s 26).length = r 52 s 26 from rfl, r_thirteen hv, r_twentysix hv]
  have hsub : ∀ y ∈ sources 52 s 13, y ∈ sources 52 s 26 := by
    intro y hy
    have h1 : (y + 13) % 52 ∈ sources 52 s 13 := closure_13 hv hy
    have h2 : ((y + 13) % 52 + 13) % 52 ∈ sources 52 s 13 := closure_13 hv h1
    have hmod : ((y + 13) % 52 + 13) % 52 = (y + 26) % 52 :=
      step13 (valid_lt hv (List.mem_filter.mp hy).1)
    rw [hmod] at h2
    exact List.mem_filter.mpr
      ⟨(List.mem_filter.mp hy).1, List.contains_iff_mem.mpr (List.mem_filter.mp h2).1⟩
  have hback : ∀ z, z ∈ sources 52 s 26 → z ∈ sources 52 s 13 := by
    intro z hz
    by_cases hz1 : z ∈ sources 52 s 13
    · exact hz1
    · exfalso
      have hnd : (z :: sources 52 s 13).Nodup := List.nodup_cons.mpr ⟨hz1, sources13_nodup hv⟩
      have hmem : ∀ w ∈ (z :: sources 52 s 13), w ∈ sources 52 s 26 := by
        intro w hw
        rcases List.mem_cons.mp hw with hw0 | hw0
        · rw [hw0]; exact hz
        · exact hsub w hw0
      have hle := length_le_of_forall_mem _ _ hnd hmem
      simp only [List.length_cons] at hle
      omega
  exact ⟨fun hx => hback x hx, fun hx => hsub x hx⟩

theorem sources_39_iff {s : List Nat} (hv : valid 13 52 s = true) {x : Nat} :
    x ∈ sources 52 s 39 ↔ x ∈ sources 52 s 13 := by
  have hlen : (sources 52 s 13).length = (sources 52 s 39).length := by
    rw [show (sources 52 s 13).length = r 52 s 13 from rfl,
      show (sources 52 s 39).length = r 52 s 39 from rfl, r_thirteen hv, r_thirtynine hv]
  have hsub : ∀ y ∈ sources 52 s 13, y ∈ sources 52 s 39 := by
    intro y hy
    have h1 : (y + 13) % 52 ∈ sources 52 s 13 := closure_13 hv hy
    have h2 : ((y + 13) % 52 + 13) % 52 ∈ sources 52 s 13 := closure_13 hv h1
    have h3 : (((y + 13) % 52 + 13) % 52 + 13) % 52 ∈ sources 52 s 13 := closure_13 hv h2
    have hy52 : y < 52 := valid_lt hv (List.mem_filter.mp hy).1
    have e1 : ((y + 13) % 52 + 13) % 52 = (y + 26) % 52 := step13 hy52
    have h26 : (y + 26) % 52 < 52 := Nat.mod_lt _ (by omega)
    have e2 : ((y + 26) % 52 + 13) % 52 = (y + 39) % 52 := by
      rw [show y + 39 = (y + 26) + 13 from by omega]
      simp only [Nat.add_mod, Nat.mod_mod, Nat.mod_eq_of_lt (by omega : 13 < 52)]
    rw [e1, e2] at h3
    exact List.mem_filter.mpr
      ⟨(List.mem_filter.mp hy).1, List.contains_iff_mem.mpr (List.mem_filter.mp h3).1⟩
  have hback : ∀ z, z ∈ sources 52 s 39 → z ∈ sources 52 s 13 := by
    intro z hz
    by_cases hz1 : z ∈ sources 52 s 13
    · exact hz1
    · exfalso
      have hnd : (z :: sources 52 s 13).Nodup := List.nodup_cons.mpr ⟨hz1, sources13_nodup hv⟩
      have hmem : ∀ w ∈ (z :: sources 52 s 13), w ∈ sources 52 s 39 := by
        intro w hw
        rcases List.mem_cons.mp hw with hw0 | hw0
        · rw [hw0]; exact hz
        · exact hsub w hw0
      have hle := length_le_of_forall_mem _ _ hnd hmem
      simp only [List.length_cons] at hle
      omega
  exact ⟨fun hx => hback x hx, fun hx => hsub x hx⟩

/-- No modulus at most `51` fits thirteen notes. -/
theorem not_fits_of_le_51 {m : Nat} (hm : m ≤ 51) : ¬ Fits 13 m := by
  rintro ⟨s, hs⟩
  have := modulus_ge_52 hs
  omega

end Below56
end DistinctChords

namespace DistinctChords
namespace Below56

/-! ## The case `m = 52` -/


/-! ### Modular arithmetic helpers -/

theorem add_mod_eq_left {n a e : Nat} (ha : a < n) (he : e < n)
    (h : (a + e) % n = a) : e = 0 := by
  by_cases hc : a + e < n
  · rw [Nat.mod_eq_of_lt hc] at h; omega
  · rw [Nat.mod_eq_sub_mod (by omega)] at h
    have h2 : a + e - n < n := by omega
    rw [Nat.mod_eq_of_lt h2] at h
    omega

theorem sub13_mod {x y : Nat} (hxy : x ≤ y) (h : x % 13 = y % 13) : (y - x) % 13 = 0 := by
  have hy : y = x + (y - x) := by omega
  have h1 : (x % 13 + (y - x) % 13) % 13 = x % 13 := by
    rw [← Nat.add_mod, ← hy, h.symm]
  exact add_mod_eq_left (Nat.mod_lt _ (by decide)) (Nat.mod_lt _ (by decide)) h1

theorem mod13_split {t : Nat} (ht : t < 52) (h0 : t ≠ 0) (h : t % 13 = 0) :
    t = 13 ∨ t = 26 ∨ t = 39 := by
  have hdiv : t = 13 * (t / 13) := by
    have := Nat.div_add_mod t 13
    rw [h] at this
    omega
  have hlt : t / 13 < 4 := by
    rw [hdiv] at ht; omega
  have hne : t / 13 ≠ 0 := by
    intro hc; rw [hdiv, hc] at h0; omega
  have hcases : t / 13 = 1 ∨ t / 13 = 2 ∨ t / 13 = 3 := by omega
  rcases hcases with h1 | h1 | h1 <;> omega

/-! ### The orbit of a note under adding thirteen -/

/-- Adding thirteen, modulo fifty-two. -/
def sg (z : Nat) : Nat := (z + 13) % 52

theorem sg_res : ∀ z, z < 52 → sg z % 13 = z % 13 := by decide

theorem sg_lt : ∀ z, z < 52 → sg z < 52 := by decide

theorem sg_nodup : ∀ z, z < 52 → [z, sg z, sg (sg z), sg (sg (sg z))].Nodup := by decide

/-! ### The base of the coset and the residue of every source of shift thirteen -/

/-- The first source of shift thirteen: the base of the full coset. -/
def cs (s : List Nat) : Nat := (sources 52 s 13).headD 0

theorem cs_mem {s : List Nat} (hv : valid 13 52 s = true) : cs s ∈ sources 52 s 13 := by
  have hlen : (sources 52 s 13).length = 4 := r_thirteen hv
  cases h : sources 52 s 13 with
  | nil => simp [h] at hlen
  | cons x t => simp [cs, h]

theorem cs_lt {s : List Nat} (hv : valid 13 52 s = true) : cs s < 52 :=
  valid_lt hv (List.mem_filter.mp (cs_mem hv)).1

theorem A_res {s : List Nat} (hv : valid 13 52 s = true) {x : Nat}
    (hx : x ∈ sources 52 s 13) : x % 13 = cs s % 13 := by
  have hxlt : x < 52 := valid_lt hv (List.mem_filter.mp hx).1
  have h0 : x ∈ sources 52 s 13 := hx
  have h1 : sg x ∈ sources 52 s 13 := closure_13 hv h0
  have h2 : sg (sg x) ∈ sources 52 s 13 := closure_13 hv h1
  have h3 : sg (sg (sg x)) ∈ sources 52 s 13 := closure_13 hv h2
  have hnd : [x, sg x, sg (sg x), sg (sg (sg x))].Nodup := sg_nodup x hxlt
  have hlen : [x, sg x, sg (sg x), sg (sg (sg x))].length = (sources 52 s 13).length := by
    simp only [List.length_cons, List.length_nil]
    rw [show (sources 52 s 13).length = r 52 s 13 from rfl, r_thirteen hv]
  have hsub : ∀ y ∈ [x, sg x, sg (sg x), sg (sg (sg x))], y ∈ sources 52 s 13 := by
    intro y hy
    rcases List.mem_cons.mp hy with h | hy
    · rw [h]; exact h0
    rcases List.mem_cons.mp hy with h | hy
    · rw [h]; exact h1
    rcases List.mem_cons.mp hy with h | hy
    · rw [h]; exact h2
    rw [List.mem_singleton.mp hy]; exact h3
  have hcs : cs s ∈ [x, sg x, sg (sg x), sg (sg (sg x))] :=
    mem_of_mem_of_length_eq hnd hlen hsub (cs_mem hv)
  have hs1 : sg x < 52 := sg_lt x hxlt
  have hs2 : sg (sg x) < 52 := sg_lt (sg x) hs1
  have hs3 : sg (sg (sg x)) < 52 := sg_lt (sg (sg x)) hs2
  rcases List.mem_cons.mp hcs with hcs | hcs
  · rw [hcs]
  · rcases List.mem_cons.mp hcs with hcs | hcs
    · rw [hcs, sg_res x hxlt]
    · rcases List.mem_cons.mp hcs with hcs | hcs
      · rw [hcs, sg_res (sg x) hs1, sg_res x hxlt]
      · rw [List.mem_singleton.mp hcs, sg_res (sg (sg x)) hs2, sg_res (sg x) hs1, sg_res x hxlt]

/-! ### Two notes of one residue class are both sources of shift thirteen -/

theorem source_fwd {s : List Nat} {p q : Nat} (hpq : p < q) (hp : p ∈ s) (hq : q ∈ s)
    (hq52 : q < 52) : p ∈ sources 52 s (q - p) := by
  simp only [sources, List.mem_filter]
  refine ⟨hp, ?_⟩
  have : (p + (q - p)) % 52 = q := by
    rw [show p + (q - p) = q from by omega, Nat.mod_eq_of_lt hq52]
  rw [this]
  exact List.contains_iff_mem.mpr hq

theorem source_bwd {s : List Nat} {p q : Nat} (hpq : p < q) (hp : p ∈ s) (hq : q ∈ s)
    (hp52 : p < 52) (hq52 : q < 52) : q ∈ sources 52 s (52 - (q - p)) := by
  simp only [sources, List.mem_filter]
  refine ⟨hq, ?_⟩
  have harg : q + (52 - (q - p)) = p + 52 := by omega
  rw [harg, Nat.add_mod, Nat.mod_self, Nat.add_zero, Nat.mod_mod, Nat.mod_eq_of_lt hp52]
  exact List.contains_iff_mem.mpr hp

theorem coset_saturated {s : List Nat} (hv : valid 13 52 s = true) {x y : Nat}
    (hx : x ∈ s) (hy : y ∈ s) (hne : x ≠ y) (hmod : x % 13 = y % 13) :
    x ∈ sources 52 s 13 ∧ y ∈ sources 52 s 13 := by
  have hxlt : x < 52 := valid_lt hv hx
  have hylt : y < 52 := valid_lt hv hy
  have main : ∀ {p q : Nat}, p < q → p ∈ s → q ∈ s → p % 13 = q % 13 →
      p ∈ sources 52 s 13 ∧ q ∈ sources 52 s 13 := by
    intro p q hpq hp hq hpq13
    have hq52 : q < 52 := valid_lt hv hq
    have hp52 : p < 52 := valid_lt hv hp
    have hd : (q - p) % 13 = 0 := sub13_mod (by omega) hpq13
    have hd0 : q - p ≠ 0 := by omega
    have hdlt : q - p < 52 := by omega
    rcases mod13_split hdlt hd0 hd with h | h | h
    · have hpA : p ∈ sources 52 s 13 := by
        rw [← h]; exact source_fwd hpq hp hq hq52
      have hqA : q ∈ sources 52 s 39 := by
        have h39 : 52 - (q - p) = 39 := by omega
        rw [← h39]; exact source_bwd hpq hp hq hp52 hq52
      exact ⟨hpA, (sources_39_iff hv).mp hqA⟩
    · have hpA : p ∈ sources 52 s 26 := by
        rw [← h]; exact source_fwd hpq hp hq hq52
      have hqA : q ∈ sources 52 s 26 := by
        have h26 : 52 - (q - p) = 26 := by omega
        rw [← h26]; exact source_bwd hpq hp hq hp52 hq52
      exact ⟨(sources_26_iff hv).mp hpA, (sources_26_iff hv).mp hqA⟩
    · have hpA : p ∈ sources 52 s 39 := by
        rw [← h]; exact source_fwd hpq hp hq hq52
      have hqA : q ∈ sources 52 s 13 := by
        have h13 : 52 - (q - p) = 13 := by omega
        rw [← h13]; exact source_bwd hpq hp hq hp52 hq52
      exact ⟨(sources_39_iff hv).mp hpA, hqA⟩
  rcases Nat.lt_or_gt_of_ne hne with hlt | hlt
  · exact main hlt hx hy hmod
  · obtain ⟨h1, h2⟩ := main hlt hy hx hmod.symm
    exact ⟨h2, h1⟩


/-! ### Notes outside the coset -/

theorem valid_len {m n : Nat} {s : List Nat} (hv : valid n m s = true) : s.length = n := by
  have h1 := hv
  simp only [valid, Bool.and_eq_true, Bool.or_eq_true, decide_eq_true_eq, beq_iff_eq,
    List.all_eq_true] at h1
  obtain ⟨⟨⟨⟨-, hlen⟩, -⟩, -⟩, -⟩ := h1
  exact hlen

theorem mem_A_of_res {s : List Nat} (hv : valid 13 52 s = true) {x : Nat} (hx : x ∈ s)
    (hres : x % 13 = cs s % 13) : x ∈ sources 52 s 13 := by
  by_cases h : x = cs s
  · rw [h]; exact cs_mem hv
  · exact (coset_saturated hv hx (List.mem_filter.mp (cs_mem hv)).1 h hres).1

/-- The notes outside the coset of shift thirteen. -/
def NB (s : List Nat) : List Nat := s.filter (fun x => !(sources 52 s 13).contains x)

theorem NB_mem {s : List Nat} {x : Nat} (hx : x ∈ NB s) :
    x ∈ s ∧ x ∉ sources 52 s 13 := by
  rw [NB, List.mem_filter] at hx
  obtain ⟨h1, h2⟩ := hx
  refine ⟨h1, ?_⟩
  intro hc
  have hc' : (sources 52 s 13).contains x = true := List.contains_iff_mem.mpr hc
  rw [hc'] at h2
  exact Bool.noConfusion h2

theorem NB_nodup {s : List Nat} (hv : valid 13 52 s = true) : (NB s).Nodup :=
  List.Sublist.nodup List.filter_sublist (valid_nodup hv)

theorem filter_part (l : List Nat) (p : Nat → Bool) :
    (l.filter p).length + (l.filter (fun x => !p x)).length = l.length := by
  induction l with
  | nil => rfl
  | cons a t ih =>
    rw [List.filter_cons, List.filter_cons]
    cases hp : p a <;> simp [List.length_cons] at ih ⊢ <;> omega

theorem res_filter_eq_A {s : List Nat}
    (h : ∀ x ∈ s, (sources 52 s 13).contains x = s.contains ((x + 13) % 52)) :
    s.filter (fun x => (sources 52 s 13).contains x) = sources 52 s 13 := by
  rw [List.filter_congr (fun x hx => h x hx)]
  rfl

theorem NB_len {s : List Nat} (hv : valid 13 52 s = true) : (NB s).length = 9 := by
  have hslen : s.length = 13 := valid_len hv
  have hA : (sources 52 s 13).length = 4 := r_thirteen hv
  have hcontains : ∀ x ∈ s, (sources 52 s 13).contains x = s.contains ((x + 13) % 52) := by
    intro x hx
    refine Bool.eq_iff_iff.mpr ⟨?_, ?_⟩
    · intro h1
      have hx1 : x ∈ sources 52 s 13 := List.contains_iff_mem.mp h1
      exact List.contains_iff_mem.mpr (List.contains_iff_mem.mp (List.mem_filter.mp hx1).2)
    · intro h2
      exact List.contains_iff_mem.mpr (List.mem_filter.mpr ⟨hx, h2⟩)
  have hpart := filter_part s (fun x => (sources 52 s 13).contains x)
  rw [res_filter_eq_A hcontains, hA, hslen] at hpart
  rw [NB]
  omega

/-- Two notes outside the coset never share a residue. -/
theorem NB_res_inj {s : List Nat} (hv : valid 13 52 s = true) {x y : Nat}
    (hx : x ∈ NB s) (hy : y ∈ NB s) (hres : x % 13 = y % 13) : x = y := by
  by_cases h : x = y
  · exact h
  · obtain ⟨h1, -⟩ := coset_saturated hv (NB_mem hx).1 (NB_mem hy).1 h hres
    exact absurd h1 (NB_mem hx).2

theorem NB_ne_c {s : List Nat} (hv : valid 13 52 s = true) {x : Nat} (hx : x ∈ NB s) :
    x % 13 ≠ cs s % 13 := by
  intro h
  exact (NB_mem hx).2 (mem_A_of_res hv (NB_mem hx).1 h)

/-! ### Counting notes of a given residue -/

theorem res_count_c {s : List Nat} (hv : valid 13 52 s = true) :
    s.countP (fun v => v % 13 == cs s % 13) = 4 := by
  have hA : (sources 52 s 13).length = 4 := r_thirteen hv
  have hnd : s.Nodup := valid_nodup hv
  have hge : 4 ≤ s.countP (fun v => v % 13 == cs s % 13) := by
    rw [List.countP_eq_length_filter]
    have : (sources 52 s 13).length ≤ (s.filter (fun v => v % 13 == cs s % 13)).length :=
      length_le_of_forall_mem _ _ (sources13_nodup hv) (fun x hx =>
        List.mem_filter.mpr ⟨(List.mem_filter.mp hx).1, beq_iff_eq.mpr (A_res hv hx)⟩)
    omega
  have hle : s.countP (fun v => v % 13 == cs s % 13) ≤ 4 := by
    rw [List.countP_eq_length_filter]
    have : (s.filter (fun v => v % 13 == cs s % 13)).length ≤ (sources 52 s 13).length :=
      length_le_of_forall_mem _ _ (List.Sublist.nodup List.filter_sublist hnd)
        (fun x hx => by
          obtain ⟨h1, h2⟩ := List.mem_filter.mp hx
          exact mem_A_of_res hv h1 (beq_iff_eq.mp h2))
    omega
  omega

theorem nodup_len_le_one {l : List Nat} (hnd : l.Nodup) (h : ∀ x ∈ l, ∀ y ∈ l, x = y) :
    l.length ≤ 1 := by
  match l with
  | [] => simp
  | [_] => simp
  | a :: b :: t =>
    obtain ⟨ha, -⟩ := List.nodup_cons.mp hnd
    have hba : b = a := h b (by simp) a (by simp)
    rw [hba] at ha
    exact absurd (by simp : a ∈ a :: t) ha

theorem res_count_le_one {s : List Nat} (hv : valid 13 52 s = true) {r : Nat}
    (hr : r ≠ cs s % 13) : s.countP (fun v => v % 13 == r) ≤ 1 := by
  rw [List.countP_eq_length_filter]
  refine nodup_len_le_one (List.Sublist.nodup List.filter_sublist (valid_nodup hv)) ?_
  intro x hx y hy
  obtain ⟨hx1, hx2⟩ := List.mem_filter.mp hx
  obtain ⟨hy1, hy2⟩ := List.mem_filter.mp hy
  have hres : x % 13 = y % 13 := by rw [beq_iff_eq.mp hx2, beq_iff_eq.mp hy2]
  by_cases hne : x = y
  · exact hne
  · exfalso
    obtain ⟨h1, -⟩ := coset_saturated hv hx1 hy1 hne hres
    exact hr (by rw [← beq_iff_eq.mp hx2]; exact A_res hv h1)


/-! ### Residue indices shifted past the coset -/

/-- The residue of a note, measured from the coset. -/
def rel (s : List Nat) (x : Nat) : Nat := (x + 13 - cs s % 13) % 13

theorem rel_lt (s : List Nat) (x : Nat) : rel s x < 13 := Nat.mod_lt _ (by decide)

theorem rel_mod (s : List Nat) (x : Nat) :
    rel s x = (x % 13 + (13 - cs s % 13) % 13) % 13 := by
  show (x + 13 - cs s % 13) % 13 = _
  rw [show x + 13 - cs s % 13 = x + (13 - cs s % 13) from by omega, Nat.add_mod]

theorem mod13_add_cancel {a b e : Nat} (ha : a < 13) (hb : b < 13) (he : e < 13)
    (h : (a + e) % 13 = (b + e) % 13) : a = b := by
  rcases Nat.lt_or_ge (a + e) 13 with h1 | h1 <;> rcases Nat.lt_or_ge (b + e) 13 with h2 | h2
  · rw [Nat.mod_eq_of_lt h1, Nat.mod_eq_of_lt h2] at h; omega
  · rw [Nat.mod_eq_of_lt h1] at h
    rw [Nat.mod_eq_sub_mod (by omega), Nat.mod_eq_of_lt (by omega : b + e - 13 < 13)] at h
    omega
  · rw [Nat.mod_eq_of_lt h2] at h
    rw [Nat.mod_eq_sub_mod (by omega), Nat.mod_eq_of_lt (by omega : a + e - 13 < 13)] at h
    omega
  · rw [Nat.mod_eq_sub_mod (by omega), Nat.mod_eq_of_lt (by omega : a + e - 13 < 13)] at h
    rw [Nat.mod_eq_sub_mod (by omega), Nat.mod_eq_of_lt (by omega : b + e - 13 < 13)] at h
    omega

theorem rel_inj {s : List Nat} {x y : Nat} (h : rel s x = rel s y) : x % 13 = y % 13 := by
  have he : (13 - cs s % 13) % 13 < 13 := Nat.mod_lt _ (by decide)
  have hx : x % 13 < 13 := Nat.mod_lt _ (by decide)
  have hy : y % 13 < 13 := Nat.mod_lt _ (by decide)
  rw [rel_mod, rel_mod] at h
  exact mod13_add_cancel hx hy he h

theorem rel_res {s : List Nat} {x : Nat} :
    x % 13 = (cs s % 13 + rel s x) % 13 := by
  have h1 : (cs s % 13 + rel s x) % 13 = (cs s % 13 + (x + 13 - cs s % 13)) % 13 := by
    rw [rel]
    simp only [Nat.add_mod, Nat.mod_mod]
  rw [h1, show cs s % 13 + (x + 13 - cs s % 13) = x + 13 from by omega, Nat.add_mod,
    Nat.mod_self, Nat.add_zero, Nat.mod_mod]

theorem rel_ne_zero {s : List Nat} (hv : valid 13 52 s = true) {x : Nat} (hx : x ∈ NB s) :
    rel s x ≠ 0 := by
  intro h
  have hres := rel_res (s := s) (x := x)
  rw [h, Nat.add_zero, Nat.mod_mod] at hres
  exact NB_ne_c hv hx hres

theorem rel_NNB {s : List Nat} (hv : valid 13 52 s = true) : ((NB s).map (rel s)).Nodup := by
  refine nodup_map_of_inj (rel s) (NB s) (NB_nodup hv) ?_
  intro p hp q hq h
  by_cases hpq : p = q
  · exact hpq
  · exact absurd (NB_res_inj hv hp hq (rel_inj h)) hpq

theorem not_opp {a b : Nat} (ha : a < 13) (hb : b < 13)
    (h : (if a ≤ 6 then a else 13 - a) = (if b ≤ 6 then b else 13 - b)) :
    a = b ∨ a + b = 13 := by
  by_cases h1 : a ≤ 6 <;> by_cases h2 : b ≤ 6
  · rw [if_pos h1, if_pos h2] at h; exact Or.inl h
  · rw [if_pos h1, if_neg h2] at h; exact Or.inr (by omega)
  · rw [if_neg h1, if_pos h2] at h; exact Or.inr (by omega)
  · rw [if_neg h1, if_neg h2] at h; exact Or.inl (by omega)

/-- Nine residues, none of them the coset's, contain two that are opposite. -/
theorem pigeon {L : List Nat} (hnd : L.Nodup) (hlen : L.length = 9)
    (hpos : ∀ i ∈ L, 0 < i) (hlt : ∀ i ∈ L, i < 13) :
    ∃ i ∈ L, L.contains ((13 - i) % 13) = true := by
  by_cases hex : ∃ i ∈ L, L.contains ((13 - i) % 13) = true
  · exact hex
  · exfalso
    have hfalse : ∀ i ∈ L, L.contains ((13 - i) % 13) = false := by
      intro i hi
      by_cases h : L.contains ((13 - i) % 13) = true
      · exact absurd ⟨i, hi, h⟩ hex
      · exact Bool.eq_false_iff.mpr h
    have hgpos : ∀ i ∈ L, 0 < (if i ≤ 6 then i else 13 - i) := by
      intro i hi
      have h1 := hpos i hi
      have h2 := hlt i hi
      by_cases h : i ≤ 6 <;> simp [h] <;> omega
    have hgle : ∀ i ∈ L, (if i ≤ 6 then i else 13 - i) ≤ 6 := by
      intro i hi
      have h2 := hlt i hi
      by_cases h : i ≤ 6 <;> simp [h] <;> omega
    have hginj : ∀ p ∈ L, ∀ q ∈ L, (if p ≤ 6 then p else 13 - p) =
        (if q ≤ 6 then q else 13 - q) → p = q := by
      intro p hp q hq h
      rcases not_opp (hlt p hp) (hlt q hq) h with h' | h'
      · exact h'
      · exfalso
        have hp13 : (13 - p) % 13 = q := by
          have h1 := hpos p hp
          have h2 := hlt p hp
          rw [Nat.mod_eq_of_lt (by omega)]
          omega
        have hc : L.contains ((13 - p) % 13) = true := by
          rw [hp13]
          exact List.contains_iff_mem.mpr hq
        rw [hfalse p hp] at hc
        exact Bool.noConfusion hc
    have hnd2 : (L.map (fun i => if i ≤ 6 then i else 13 - i)).Nodup :=
      nodup_map_of_inj _ L hnd hginj
    have hlen2 : (L.map (fun i => if i ≤ 6 then i else 13 - i)).length = 9 := by
      simp [hlen]
    have hsub : ∀ y ∈ (L.map (fun i => if i ≤ 6 then i else 13 - i)), y ∈ [1, 2, 3, 4, 5, 6] := by
      intro y hy
      obtain ⟨i, hi, rfl⟩ := List.mem_map.mp hy
      have h1 := hgpos i hi
      have h2 := hgle i hi
      simp only [List.mem_cons, List.mem_nil_iff, or_false]
      omega
    have hle := length_le_of_forall_mem _ _ hnd2 hsub
    rw [hlen2] at hle
    simp at hle


/-! ### Counting helpers -/

theorem countP_pos {l : List Nat} {p : Nat → Bool} {x : Nat} (hx : x ∈ l) (hp : p x = true) :
    0 < l.countP p := by
  induction l with
  | nil => exact absurd hx (by simp)
  | cons a t ih =>
    rw [List.countP_cons]
    by_cases h : p a = true
    · rw [if_pos h]; omega
    · rw [if_neg h]
      rcases List.mem_cons.mp hx with rfl | hx'
      · rw [hp] at h; exact absurd rfl h
      · exact ih hx'

theorem mod_add_r {z a : Nat} : (z % 13 + a) % 13 = (z + a) % 13 := by
  simp only [Nat.add_mod, Nat.mod_mod]

theorem mul13_mod (k : Nat) : (13 * k) % 13 = 0 := by
  rw [Nat.mul_comm, Nat.mul_mod_left]

theorem filter_len_ne {l : List Nat} (hnd : l.Nodup) {y : Nat} (hy : y ∈ l) :
    (l.filter (fun u => u == y)).length = 1 := by
  have hge : 1 ≤ (l.filter (fun u => u == y)).length := by
    have hmem : y ∈ l.filter (fun u => u == y) :=
      List.mem_filter.mpr ⟨hy, beq_iff_eq.mpr rfl⟩
    cases hf : l.filter (fun u => u == y) with
    | nil => rw [hf] at hmem; exact absurd hmem (by simp)
    | cons a t => simp
  have hle : (l.filter (fun u => u == y)).length ≤ 1 := by
    refine nodup_len_le_one (List.Sublist.nodup List.filter_sublist hnd) ?_
    intro p hp q hq
    rw [beq_iff_eq.mp (List.mem_filter.mp hp).2, beq_iff_eq.mp (List.mem_filter.mp hq).2]
  omega

theorem filter_drop_len {l : List Nat} (hnd : l.Nodup) {y : Nat} (hy : y ∈ l) :
    (l.filter (fun u => !(u == y))).length = l.length - 1 := by
  have hpart := filter_part l (fun u => u == y)
  rw [filter_len_ne hnd hy] at hpart
  omega

theorem countP_contains {l K : List Nat} (hl : l.Nodup) (hK : K.Nodup)
    (hsub : ∀ x ∈ K, x ∈ l) : l.countP (fun t => K.contains t) = K.length := by
  rw [List.countP_eq_length_filter]
  have h1 : K.length ≤ (l.filter (fun t => K.contains t)).length :=
    length_le_of_forall_mem _ _ hK (fun x hx =>
      List.mem_filter.mpr ⟨hsub x hx, List.contains_iff_mem.mpr hx⟩)
  have h2 : (l.filter (fun t => K.contains t)).length ≤ K.length :=
    length_le_of_forall_mem _ _ (List.Sublist.nodup List.filter_sublist hl) (fun x hx =>
      List.contains_iff_mem.mp (List.mem_filter.mp hx).2)
  omega

/-! ### The class of the coset is exactly the four sources -/

theorem class_le_four {s : List Nat} {l : List Nat} (hnd : l.Nodup) (hlt : ∀ z ∈ l, z < 52)
    (hres : ∀ z ∈ l, z % 13 = cs s % 13) : l.length ≤ 4 := by
  have hinj : ∀ p ∈ l, ∀ q ∈ l, p / 13 = q / 13 → p = q := by
    intro p hp q hq h
    have hp1 := hlt p hp
    have hq1 := hlt q hq
    have h2 := hres p hp
    have h3 := hres q hq
    have e1 : p = 13 * (p / 13) + cs s % 13 := by
      have := Nat.div_add_mod p 13
      omega
    have e2 : q = 13 * (q / 13) + cs s % 13 := by
      have := Nat.div_add_mod q 13
      omega
    rw [e1, e2, h]
  have hnd2 : (l.map (fun z => z / 13)).Nodup := nodup_map_of_inj _ l hnd hinj
  have hall : ∀ y ∈ (l.map (fun z => z / 13)), y ∈ [0, 1, 2, 3] := by
    intro y hy
    obtain ⟨z, hz, rfl⟩ := List.mem_map.mp hy
    have h := hlt z hz
    simp only [List.mem_cons, List.mem_nil_iff, or_false]
    omega
  have hle := length_le_of_forall_mem _ _ hnd2 hall
  simp only [List.length_map] at hle
  simpa using hle

theorem mem_A_of_lt {s : List Nat} (hv : valid 13 52 s = true) {z : Nat} (hz : z < 52)
    (hres : z % 13 = cs s % 13) : z ∈ sources 52 s 13 := by
  have hWnodup : ((List.range 52).filter (fun z => z % 13 == cs s % 13)).Nodup :=
    List.Sublist.nodup List.filter_sublist List.nodup_range
  have hWle : ((List.range 52).filter (fun z => z % 13 == cs s % 13)).length ≤ 4 := by
    refine class_le_four (s := s) hWnodup ?_ ?_
    · intro z hz
      exact List.mem_range.mp (List.mem_filter.mp hz).1
    · intro z hz
      exact beq_iff_eq.mp (List.mem_filter.mp hz).2
  have hsub : ∀ z ∈ sources 52 s 13, z ∈ (List.range 52).filter (fun z => z % 13 == cs s % 13) := by
    intro z hz
    refine List.mem_filter.mpr ⟨List.mem_range.mpr (valid_lt hv (List.mem_filter.mp hz).1),
      beq_iff_eq.mpr (A_res hv hz)⟩
  have hge : 4 ≤ ((List.range 52).filter (fun z => z % 13 == cs s % 13)).length := by
    have h := length_le_of_forall_mem _ _ (sources13_nodup hv) hsub
    have h2 : (sources 52 s 13).length = 4 := r_thirteen hv
    exact h2 ▸ h
  have hlen : (sources 52 s 13).length =
      ((List.range 52).filter (fun z => z % 13 == cs s % 13)).length := by
    rw [show (sources 52 s 13).length = 4 from r_thirteen hv]
    omega
  exact mem_of_mem_of_length_eq (sources13_nodup hv) hlen hsub
    (List.mem_filter.mpr ⟨List.mem_range.mpr hz, beq_iff_eq.mpr hres⟩)

/-! ### Lifting a shift -/

theorem lift_ex {u v i : Nat} (hu : u < 52) (hvv : v < 52) (hi : i < 13)
    (hres : v % 13 = (u % 13 + i) % 13) : ∃ k, k < 4 ∧ (u + (i + 13 * k)) % 52 = v := by
  obtain ⟨t, ht52, htadd, -⟩ := exists_unique_shift (m := 52) (x := u) (w := v) (by decide) hu hvv
  have ht13 : t % 13 = i := by
    have h0 : ((u + t) % 52) % 13 = (u % 13 + i) % 13 := by rw [htadd, hres]
    rw [Nat.mod_mod_of_dvd _ (by decide : 13 ∣ 52)] at h0
    simp only [Nat.add_mod, Nat.mod_mod] at h0
    have h1 : (u % 13 + t % 13) % 13 = (u % 13 + i) % 13 := by
      simp only [Nat.add_mod, Nat.mod_mod] at h0 ⊢
      rw [h0, Nat.mod_eq_of_lt hi]
    have hA : (t % 13 + u % 13) % 13 = (i + u % 13) % 13 := by
      rw [show (t % 13 + u % 13) % 13 = (u % 13 + t % 13) % 13 by
            rw [Nat.add_comm (t % 13) (u % 13)],
          show (i + u % 13) % 13 = (u % 13 + i) % 13 by rw [Nat.add_comm i (u % 13)]]
      exact h1
    exact mod13_add_cancel (a := t % 13) (b := i) (e := u % 13)
      (Nat.mod_lt t (by decide)) hi (Nat.mod_lt u (by decide)) hA
  refine ⟨t / 13, by omega, ?_⟩
  have h2 : t = i + 13 * (t / 13) := by
    have := Nat.div_add_mod t 13
    omega
  rw [← h2]
  exact htadd

/-! ### The count of good lifts -/

theorem sum_g {s : List Nat} {i : Nat} :
    ((List.range 4).map (fun k => r 52 s (i + 13 * k))).sum =
      (s.map (fun u => (List.range 4).countP
        (fun k => s.contains ((u + (i + 13 * k)) % 52)))).sum := by
  rw [List.map_congr_left (fun k _ => r_eq 52 s (i + 13 * k))]
  exact sum_countP_comm (List.range 4) s (fun u k => s.contains ((u + (i + 13 * k)) % 52))

theorem twelve {s : List Nat} (hv : valid 13 52 s = true) {i : Nat} (hi0 : 0 < i) (hi : i < 13) :
    ((List.range 4).map (fun k => r 52 s (i + 13 * k))).sum = 12 := by
  have hpt : ∀ k ∈ List.range 4, r 52 s (i + 13 * k) = 3 := by
    intro k hk
    rw [List.mem_range] at hk
    have ht : i + 13 * k < 52 := by omega
    have h := tight_52 hv (i + 13 * k) (List.mem_range.mpr ht) (by omega)
    have h4 : ((4 * (i + 13 * k)) % 52 == 0) = false := by
      have he : (4 * (i + 13 * k)) % 52 = (4 * i) % 52 := by
        rw [show 4 * (i + 13 * k) = 4 * i + 52 * k from by omega, Nat.add_mod,
          show (52 * k) % 52 = 0 from Nat.mul_mod_right 52 k, Nat.add_zero, Nat.mod_mod]
      rw [he, Nat.mod_eq_of_lt (by omega : 4 * i < 52)]
      rw [beq_eq_false_iff_ne]
      omega
    rw [h4] at h
    simpa using h
  rw [List.map_congr_left (fun k hk => hpt k hk)]
  rw [sum_map_const]
  simp

/-! ### Per-note lower bounds -/

theorem good_A {s : List Nat} (hv : valid 13 52 s = true) {i : Nat} {x : Nat}
    (hxsub : x ∈ s) (hxi : rel s x = i) (hi : i < 13) {u : Nat}
    (hu : u ∈ sources 52 s 13) :
    1 ≤ (List.range 4).countP (fun k => s.contains ((u + (i + 13 * k)) % 52)) := by
  have hu52 : u < 52 := valid_lt hv (List.mem_filter.mp hu).1
  have hx52 : x < 52 := valid_lt hv hxsub
  have hu_res : u % 13 = cs s % 13 := A_res hv hu
  have hx_res : x % 13 = (cs s % 13 + i) % 13 := by rw [rel_res, hxi]
  have htarget : x % 13 = (u % 13 + i) % 13 := by rw [hu_res, hx_res]
  obtain ⟨k, hk4, hkeq⟩ := lift_ex hu52 hx52 hi htarget
  have hcont : s.contains ((u + (i + 13 * k)) % 52) = true := by
    rw [hkeq]; exact List.contains_iff_mem.mpr hxsub
  exact countP_pos (List.mem_range.mpr hk4) hcont

theorem y_class {s : List Nat} {i y : Nat} (hyi : rel s y = 13 - i) (hi : 0 < i) (hi13 : i < 13) :
    (y + i) % 13 = cs s % 13 := by
  have h1 : y % 13 = (cs s % 13 + (13 - i)) % 13 := by rw [rel_res, hyi]
  have e1 : (y + i) % 13 = (y % 13 + i % 13) % 13 := by rw [Nat.add_mod]
  rw [e1, h1, Nat.mod_eq_of_lt hi13, mod_add_r,
    show cs s % 13 + (13 - i) + i = cs s % 13 + 13 from by omega]
  simp only [Nat.add_mod, Nat.mod_mod, Nat.mod_self, Nat.add_zero]

theorem good_y {s : List Nat} (hv : valid 13 52 s = true) {i y : Nat}
    (hyi : rel s y = 13 - i) (hi0 : 0 < i) (hi : i < 13) :
    4 ≤ (List.range 4).countP (fun k => s.contains ((y + (i + 13 * k)) % 52)) := by
  have hall : ∀ k ∈ List.range 4, s.contains ((y + (i + 13 * k)) % 52) = true := by
    intro k hk
    rw [List.mem_range] at hk
    have hres : ((y + (i + 13 * k)) % 52) % 13 = cs s % 13 := by
      have e1 : (y + (i + 13 * k)) % 13 = (y + i) % 13 := by
        rw [show y + (i + 13 * k) = (y + i) + 13 * k from by omega, Nat.add_mod,
          mul13_mod k, Nat.add_zero, Nat.mod_mod]
      rw [Nat.mod_mod_of_dvd _ (by decide : 13 ∣ 52), e1, y_class hyi hi0 hi]
    exact List.contains_iff_mem.mpr
      (List.mem_filter.mp (mem_A_of_lt hv (Nat.mod_lt _ (by decide)) hres)).1
  rw [List.countP_eq_length_filter]
  have hfil : (List.range 4).filter (fun k => s.contains ((y + (i + 13 * k)) % 52)) =
      List.range 4 := by
    rw [List.filter_congr (fun k hk => hall k hk)]
    simp
  rw [hfil]
  simp

theorem good_NB {s : List Nat} (hv : valid 13 52 s = true) {i : Nat} {u v : Nat}
    (hu : u ∈ NB s) (hvNB : v ∈ NB s) (hi : i < 13)
    (hres : v % 13 = (u % 13 + i) % 13) :
    1 ≤ (List.range 4).countP (fun k => s.contains ((u + (i + 13 * k)) % 52)) := by
  have hu52 : u < 52 := valid_lt hv (NB_mem hu).1
  have hv52 : v < 52 := valid_lt hv (NB_mem hvNB).1
  obtain ⟨k, hk4, hkeq⟩ := lift_ex hu52 hv52 hi hres
  have hcont : s.contains ((u + (i + 13 * k)) % 52) = true := by
    rw [hkeq]; exact List.contains_iff_mem.mpr (NB_mem hvNB).1
  exact countP_pos (List.mem_range.mpr hk4) hcont


theorem perm_filter_append (l : List Nat) (p : Nat → Bool) :
    l.Perm ((l.filter p) ++ (l.filter (fun x => !p x))) := by
  induction l with
  | nil => simp
  | cons a t ih =>
    by_cases h : p a = true
    · have h1 : (a :: t).filter p = a :: t.filter p := by simp [List.filter_cons, h]
      have h2 : (a :: t).filter (fun x => !p x) = t.filter (fun x => !p x) := by
        simp [List.filter_cons, h]
      rw [h1, h2]
      exact List.Perm.cons a ih
    · have h1 : (a :: t).filter p = t.filter p := by simp [List.filter_cons, h]
      have h2 : (a :: t).filter (fun x => !p x) = a :: t.filter (fun x => !p x) := by
        simp [List.filter_cons, h]
      rw [h1, h2]
      exact (List.Perm.cons a ih).trans List.perm_middle.symm

theorem sum_filter_split (f : Nat → Nat) (l : List Nat) (p : Nat → Bool) :
    (l.map f).sum = ((l.filter p).map f).sum + ((l.filter (fun x => !p x)).map f).sum := by
  rw [perm_sum (List.Perm.map f (perm_filter_append l p)), List.map_append, List.sum_append]

/-! ### Nine classes, three of them free -/

def Klist (s : List Nat) : List Nat := (NB s).map (fun v => v % 13)

def occB (s : List Nat) (i : Nat) : Nat → Bool := fun u => (Klist s).contains ((u % 13 + i) % 13)

theorem classes_len {s : List Nat} (hv : valid 13 52 s = true) :
    (Klist s).length = 9 := by
  rw [show Klist s = (NB s).map (fun v => v % 13) from rfl, List.length_map, NB_len hv]

theorem classes_nodup {s : List Nat} (hv : valid 13 52 s = true) :
    (Klist s).Nodup := by
  refine nodup_map_of_inj (fun v => v % 13) (NB s) (NB_nodup hv) ?_
  intro p hp q hq h
  by_cases hpq : p = q
  · exact hpq
  · exact absurd (NB_res_inj hv hp hq h) hpq

theorem classes_sub {s : List Nat} (hv : valid 13 52 s = true) :
    ∀ t ∈ Klist s, t ∈ List.range 13 := by
  intro t ht
  obtain ⟨v, -, rfl⟩ := List.mem_map.mp ht
  exact List.mem_range.mpr (Nat.mod_lt _ (by decide))

theorem classes_no_c {s : List Nat} (hv : valid 13 52 s = true) :
    (Klist s).contains (cs s % 13) = false := by
  by_cases h : (Klist s).contains (cs s % 13) = true
  · obtain ⟨v, hvNB, hveq⟩ := List.mem_map.mp (List.contains_iff_mem.mp h)
    exact absurd hveq (NB_ne_c hv hvNB)
  · exact Bool.eq_false_iff.mpr h

theorem free_len {s : List Nat} (hv : valid 13 52 s = true) :
    ((List.range 13).filter (fun t => !(Klist s).contains t && !(t == cs s % 13))).length = 3 := by
  have hc : cs s % 13 ∈ List.range 13 := List.mem_range.mpr (Nat.mod_lt _ (by decide))
  have hcnt : (List.range 13).countP (fun t =>
      (Klist s).contains t || (t == cs s % 13)) = 10 := by
    have hdisj : ∀ t ∈ List.range 13,
        ¬(((Klist s).contains t = true) ∧ ((t == cs s % 13) = true)) := by
      intro t _ hcon
      have h2 : t = cs s % 13 := beq_iff_eq.mp hcon.2
      rw [h2] at hcon
      rw [classes_no_c hv] at hcon
      exact absurd hcon.1 (by decide)
    have h1 : (List.range 13).countP (fun t => (Klist s).contains t) = 9 := by
      rw [countP_contains (l := List.range 13) (K := Klist s)
        List.nodup_range (classes_nodup hv) (classes_sub hv), classes_len hv]
    have h2 : (List.range 13).countP (fun t => t == cs s % 13) = 1 := by
      have hlow : 0 < (List.range 13).countP (fun t => t == cs s % 13) :=
        countP_pos hc (beq_iff_eq.mpr rfl)
      have hup : (List.range 13).countP (fun t => t == cs s % 13) ≤ 1 := by
        rw [List.countP_eq_length_filter]
        refine nodup_len_le_one (List.Sublist.nodup List.filter_sublist List.nodup_range) ?_
        intro p hp q hq
        rw [beq_iff_eq.mp (List.mem_filter.mp hp).2, beq_iff_eq.mp (List.mem_filter.mp hq).2]
      omega
    rw [countP_or _ _ _ hdisj, h1, h2]
  have hpart := filter_part (List.range 13) (fun t =>
    (Klist s).contains t || (t == cs s % 13))
  have hlen1 : ((List.range 13).filter (fun t =>
      (Klist s).contains t || (t == cs s % 13))).length = 10 := by
    rw [← hcnt, List.countP_eq_length_filter]
  have heq : ((List.range 13).filter (fun t => !(Klist s).contains t && !(t == cs s % 13))) =
      ((List.range 13).filter (fun t => !((Klist s).contains t || (t == cs s % 13)))) := by
    refine List.filter_congr (fun t _ => ?_)
    cases h : (Klist s).contains t <;> cases h2 : (t == cs s % 13) <;> rfl
  rw [heq]
  rw [hlen1] at hpart
  have hl : (List.range 13).length = 13 := List.length_range
  omega


/-! ### The nine classes and the classes that stay free -/

def Mlist (s : List Nat) (y : Nat) : List Nat := (NB s).filter (fun u => !(u == y))

def Good (s : List Nat) (y i : Nat) : List Nat := (Mlist s y).filter (occB s i)

def Bad (s : List Nat) (y i : Nat) : List Nat := (Mlist s y).filter (fun u => !(occB s i u))

theorem Mlist_len {s : List Nat} (hv : valid 13 52 s = true) {y : Nat} (hy : y ∈ NB s) :
    (Mlist s y).length = 8 := by
  rw [Mlist, filter_drop_len (NB_nodup hv) hy, NB_len hv]

theorem Mlist_mem {s : List Nat} {y u : Nat} (hu : u ∈ Mlist s y) : u ∈ NB s ∧ u ≠ y := by
  obtain ⟨h1, h2⟩ := List.mem_filter.mp hu
  refine ⟨h1, ?_⟩
  intro h; rw [h] at h2; simp at h2

theorem Good_mem {s : List Nat} {y i u : Nat} (hu : u ∈ Good s y i) :
    u ∈ NB s ∧ u ≠ y ∧ occB s i u = true := by
  obtain ⟨h1, h2⟩ := List.mem_filter.mp hu
  obtain ⟨h3, h4⟩ := Mlist_mem h1
  exact ⟨h3, h4, h2⟩

theorem Bad_mem {s : List Nat} {y i u : Nat} (hu : u ∈ Bad s y i) :
    u ∈ NB s ∧ u ≠ y ∧ occB s i u = false := by
  obtain ⟨h1, h2⟩ := List.mem_filter.mp hu
  obtain ⟨h3, h4⟩ := Mlist_mem h1
  refine ⟨h3, h4, ?_⟩
  by_cases h : occB s i u = true
  · rw [h] at h2; exact absurd h2 (by decide)
  · exact Bool.eq_false_iff.mpr h

theorem Good_Bad_len {s : List Nat} (y i : Nat) :
    (Good s y i).length + (Bad s y i).length = (Mlist s y).length :=
  filter_part (Mlist s y) (occB s i)

theorem occB_witness {s : List Nat} {i u : Nat} (h : occB s i u = true) :
    ∃ v ∈ NB s, v % 13 = (u % 13 + i) % 13 := by
  obtain ⟨v, hv, hveq⟩ := List.mem_map.mp (List.contains_iff_mem.mp h)
  exact ⟨v, hv, hveq⟩

theorem Bad_res_ne_c {s : List Nat} (hv : valid 13 52 s = true) {i y u : Nat}
    (hy : y ∈ NB s) (hyi : rel s y = 13 - i) (hi0 : 0 < i) (hi : i < 13)
    (hu : u ∈ Bad s y i) : (u % 13 + i) % 13 ≠ cs s % 13 := by
  obtain ⟨huNB, huy, -⟩ := Bad_mem hu
  intro h
  have hu13 : u % 13 = (cs s % 13 + (13 - i)) % 13 := by
    have e1 : ((u % 13 + i) % 13 + (13 - i)) % 13 = u % 13 := by
      rw [mod_add_r, show u % 13 + i + (13 - i) = u % 13 + 13 from by omega]
      simp only [Nat.add_mod, Nat.mod_mod, Nat.mod_self, Nat.add_zero]
    rw [← e1, h]
  have hy13 : y % 13 = (cs s % 13 + (13 - i)) % 13 := by rw [rel_res, hyi]
  exact huy (NB_res_inj hv huNB hy (by rw [hu13, hy13]))

theorem Bad_len {s : List Nat} (hv : valid 13 52 s = true) {i y : Nat}
    (hy : y ∈ NB s) (hyi : rel s y = 13 - i) (hi0 : 0 < i) (hi : i < 13) :
    (Bad s y i).length ≤ 3 := by
  have hinj : (Bad s y i).map (fun u => (u % 13 + i) % 13) |>.Nodup := by
    refine nodup_map_of_inj _ _ (List.Sublist.nodup List.filter_sublist
      (List.Sublist.nodup List.filter_sublist (NB_nodup hv))) ?_
    intro p hp q hq h
    obtain ⟨hpNB, -, -⟩ := Bad_mem hp
    obtain ⟨hqNB, -, -⟩ := Bad_mem hq
    by_cases hpq : p = q
    · exact hpq
    · exfalso
      have hres : p % 13 = q % 13 := by
        have h2 : (p % 13 + i % 13) % 13 = (q % 13 + i % 13) % 13 := by
          rw [Nat.mod_eq_of_lt hi]
          exact h
        exact mod13_add_cancel (a := p % 13) (b := q % 13) (e := i % 13)
          (Nat.mod_lt p (by decide)) (Nat.mod_lt q (by decide)) (Nat.mod_lt i (by decide)) h2
      exact hpq (NB_res_inj hv hpNB hqNB hres)
  have hsub : ∀ t ∈ (Bad s y i).map (fun u => (u % 13 + i) % 13),
      t ∈ (List.range 13).filter (fun t =>
        !(Klist s).contains t && !(t == cs s % 13)) := by
    intro t ht
    obtain ⟨u, hu, rfl⟩ := List.mem_map.mp ht
    obtain ⟨huNB, -, hocc⟩ := Bad_mem hu
    have hlt : (u % 13 + i) % 13 < 13 := Nat.mod_lt _ (by decide)
    have hnc : ¬ (Klist s).contains ((u % 13 + i) % 13) = true := by
      intro h
      have h2 : occB s i u = true := h
      rw [hocc] at h2
      exact absurd h2 (by decide)
    have hncc : ¬ ((u % 13 + i) % 13 == cs s % 13) = true := by
      intro h
      exact Bad_res_ne_c hv hy hyi hi0 hi hu (beq_iff_eq.mp h)
    refine List.mem_filter.mpr ⟨List.mem_range.mpr hlt, ?_⟩
    rw [show (Klist s).contains ((u % 13 + i) % 13) = false from Bool.eq_false_iff.mpr hnc,
      show ((u % 13 + i) % 13 == cs s % 13) = false from Bool.eq_false_iff.mpr hncc]
    rfl
  have hle := length_le_of_forall_mem _ _ hinj hsub
  rw [List.length_map, free_len hv] at hle
  exact hle


/-- The number of lifts `k < 4` for which the note `u` shifted by `i` stays in the scale. -/
def gl (s : List Nat) (i u : Nat) : Nat :=
  (List.range 4).countP (fun k => s.contains ((u + (i + 13 * k)) % 52))

theorem A_filter_eq {s : List Nat} (hv : valid 13 52 s = true) :
    s.filter (fun u => (sources 52 s 13).contains u) = sources 52 s 13 := by
  have hcontains : ∀ x ∈ s, (sources 52 s 13).contains x = s.contains ((x + 13) % 52) := by
    intro x hx
    refine Bool.eq_iff_iff.mpr ⟨?_, ?_⟩
    · intro h1
      have hx1 : x ∈ sources 52 s 13 := List.contains_iff_mem.mp h1
      exact List.contains_iff_mem.mpr (List.contains_iff_mem.mp (List.mem_filter.mp hx1).2)
    · intro h2
      exact List.contains_iff_mem.mpr (List.mem_filter.mpr ⟨hx, h2⟩)
  exact res_filter_eq_A hcontains

theorem one_note_filter {s : List Nat} (hv : valid 13 52 s = true) {y : Nat} (hy : y ∈ NB s) :
    (NB s).filter (fun u => u == y) = [y] := by
  have hlen := filter_len_ne (NB_nodup hv) hy
  have hmem : y ∈ (NB s).filter (fun u => u == y) :=
    List.mem_filter.mpr ⟨hy, beq_iff_eq.mpr rfl⟩
  cases hf : (NB s).filter (fun u => u == y) with
  | nil => rw [hf] at hmem; exact absurd hmem (by simp)
  | cons a t =>
    have hlen' : (a :: t).length = 1 := by rw [← hf]; exact hlen
    have ht : t = [] := by
      have : t.length = 0 := by simp only [List.length_cons] at hlen'; omega
      exact List.eq_nil_of_length_eq_zero this
    rw [hf] at hmem
    subst ht
    rw [List.mem_singleton] at hmem
    exact congrArg (fun z => [z]) hmem.symm

theorem not_fits_52 : ¬ Fits 13 52 := by
  rintro ⟨s, hv⟩
  have hLnd : ((NB s).map (rel s)).Nodup := rel_NNB hv
  have hLlen : ((NB s).map (rel s)).length = 9 := by
    rw [List.length_map, NB_len hv]
  have hLpos : ∀ i ∈ (NB s).map (rel s), 0 < i := by
    intro i hi
    obtain ⟨u, hu, rfl⟩ := List.mem_map.mp hi
    exact Nat.pos_of_ne_zero (rel_ne_zero hv hu)
  have hLlt : ∀ i ∈ (NB s).map (rel s), i < 13 := by
    intro i hi
    obtain ⟨u, hu, rfl⟩ := List.mem_map.mp hi
    exact rel_lt s u
  obtain ⟨i, hi_mem, hi_cont⟩ := pigeon hLnd hLlen hLpos hLlt
  obtain ⟨x, hxNB, hxi⟩ := List.mem_map.mp hi_mem
  obtain ⟨y, hyNB, hyi0⟩ := List.mem_map.mp (List.contains_iff_mem.mp hi_cont)
  have hi0 : 0 < i := hLpos i hi_mem
  have hi13 : i < 13 := hLlt i hi_mem
  have hyi : rel s y = 13 - i := by rw [hyi0, Nat.mod_eq_of_lt (by omega)]
  have hxy : x ≠ y := by
    intro h
    have h1 : rel s y = rel s x := by rw [h]
    rw [hxi] at h1
    omega
  have hT : ((List.range 4).map (fun k => r 52 s (i + 13 * k))).sum = 12 := twelve hv hi0 hi13
  have hsum : (s.map (gl s i)).sum = 12 := by
    rw [show (s.map (gl s i)).sum =
      ((List.range 4).map (fun k => r 52 s (i + 13 * k))).sum from
      (sum_g (s := s) (i := i)).symm]
    exact hT
  have hA4 : 4 ≤ ((sources 52 s 13).map (gl s i)).sum := by
    have h1 : ((sources 52 s 13).map (fun _ => 1)).sum ≤
        ((sources 52 s 13).map (gl s i)).sum :=
      sum_le_sum _ (fun u hu => good_A hv (NB_mem hxNB).1 hxi hi13 hu)
    rw [sum_map_const, show (sources 52 s 13).length = 1 * 4 from by
      rw [show (sources 52 s 13).length = 4 from r_thirteen hv]] at h1
    simpa using h1
  have hy4 : 4 ≤ gl s i y := good_y hv hyi hi0 hi13
  have hGood_len : 5 ≤ (Good s y i).length := by
    have h1 := Good_Bad_len (s := s) y i
    have h2 : (Bad s y i).length ≤ 3 := Bad_len hv hyNB hyi hi0 hi13
    have h3 : (Mlist s y).length = 8 := Mlist_len hv hyNB
    omega
  have hGood_sum : (Good s y i).length ≤ ((Good s y i).map (gl s i)).sum := by
    have h1 : ((Good s y i).map (fun _ => 1)).sum ≤ ((Good s y i).map (gl s i)).sum :=
      sum_le_sum _ (fun u hu => by
        obtain ⟨huNB, -, hocc⟩ := Good_mem hu
        obtain ⟨v, hvNB, hveq⟩ := occB_witness (s := s) (i := i) hocc
        exact good_NB hv huNB hvNB hi13 hveq)
    rw [sum_map_const] at h1
    simpa using h1
  have hsplit1 : (s.map (gl s i)).sum =
      ((sources 52 s 13).map (gl s i)).sum + ((NB s).map (gl s i)).sum := by
    have h := sum_filter_split (gl s i) s (fun u => (sources 52 s 13).contains u)
    rw [A_filter_eq hv] at h
    rw [h]
    rfl
  have hsplit2 : ((NB s).map (gl s i)).sum = ((Mlist s y).map (gl s i)).sum + gl s i y := by
    have h := sum_filter_split (gl s i) (NB s) (fun u => u == y)
    rw [one_note_filter hv hyNB] at h
    rw [show (NB s).filter (fun u => !(u == y)) = Mlist s y from rfl] at h
    simp only [List.map_cons, List.map_nil, List.sum_cons, List.sum_nil, Nat.add_zero] at h
    omega
  have hsplit3 : ((Mlist s y).map (gl s i)).sum =
      ((Good s y i).map (gl s i)).sum + ((Bad s y i).map (gl s i)).sum :=
    sum_filter_split (gl s i) (Mlist s y) (occB s i)
  have : 13 ≤ (s.map (gl s i)).sum := by
    rw [hsplit1, hsplit2, hsplit3]
    have : 0 ≤ ((Bad s y i).map (gl s i)).sum := Nat.zero_le _
    omega
  omega

/-- No modulus at most `52` fits thirteen notes. -/
theorem not_fits_of_le_52 {m : Nat} (hm : m ≤ 52) : ¬ Fits 13 m := by
  rcases Nat.lt_or_ge m 52 with h | h
  · exact not_fits_of_le_51 (by omega)
  · have : m = 52 := by omega
    rw [this]
    exact not_fits_52

end Below56
end DistinctChords
