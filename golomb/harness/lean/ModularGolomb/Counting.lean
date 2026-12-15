/-
# The counting bound, with `g` free

For a `g`-Golomb ruler with `n` notes in `Z/mZ`, let `r t` be the number of notes `x` with `x + t`
again a note.  Then

* `sum_r`          — `∑_{t < m} r t = n * n`;
* `r_le`           — `r t ≤ g + 1` for an admissible `t`;
* `r_le_g_add`     — `r t ≤ g + (if (g+1) * t % m == 0 then 1 else 0)`;
* `sources_dvd`    — an invariant `(g+1)`-set of sources forces `m ∣ (g+1) * t`;
* `shift_count_le` — at most `g` nonzero shifts of `Z/mZ` have `(g+1) * t ≡ 0`.

Hence the **average bound**

    n * (n - 1) ≤ g * (m - 1) + g        (`bound`)

and, with the exact number of exceptional shifts kept, the sharper

    n * (n - 1) ≤ g * (m - 1) + #{t ≠ 0 : (g+1) * t ≡ 0}    (`bound_exact`)

which is what closes the boundary moduli of a cell: the exceptional-shift count is a computable
natural number, so `decide` settles it for a concrete `m`.

Everything is Lean core: `Nat` and `List` only.  The development generalises `four_sources_dvd`,
`sum_r`, `r_le_three_add` and `four_shift_count_le` of `DistinctChords` from 4 to `g + 1`.
-/
import ModularGolomb.Defs

namespace ModularGolomb
namespace Note

/-- `r t` counts the notes whose translate by `t` is again a note. -/
def r (m : Nat) (s : List Nat) (t : Nat) : Nat := (Note.sources m s t).length

theorem r_eq (m : Nat) (s : List Nat) (t : Nat) :
    r m s t = s.countP (fun x => s.contains ((x + t) % m)) := by
  simp only [r, Note.sources, List.countP_eq_length_filter]

/-! ## List and `Nat` plumbing -/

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

theorem countP_mono (l : List Nat) {p q : Nat → Bool}
    (h : ∀ a ∈ l, p a = true → q a = true) : l.countP p ≤ l.countP q := by
  induction l with
  | nil => simp
  | cons a t ih =>
    rw [List.countP_cons, List.countP_cons]
    have ha := h a (List.mem_cons_self ..)
    have ht := ih (fun b hb => h b (List.mem_cons_of_mem a hb))
    by_cases hp : p a = true <;> by_cases hq : q a = true <;> simp [hp, hq] at * <;> omega

theorem sum_le_sum (l : List Nat) {c d : Nat → Nat} (h : ∀ a ∈ l, c a ≤ d a) :
    (l.map c).sum ≤ (l.map d).sum := by
  induction l with
  | nil => simp
  | cons a t ih =>
    rw [List.map_cons, List.sum_cons, List.map_cons, List.sum_cons]
    have ha := h a (List.mem_cons_self ..)
    have ht := ih (fun b hb => h b (List.mem_cons_of_mem a hb))
    omega

theorem mod_add_lt (hm : 0 < m) {x t : Nat} (hx : x < m) (ht : t < m) :
    (x + t) % m = if x + t < m then x + t else x + t - m := by
  by_cases h : x + t < m
  · rw [if_pos h, Nat.mod_eq_of_lt h]
  · rw [if_neg h, Nat.mod_eq_sub_mod (by omega)]
    have h2 : x + t - m < m := by omega
    rw [Nat.mod_eq_of_lt h2]

/-- Reducing the left summand does not change the residue. -/
theorem mod_add_left (a b m : Nat) : (a % m + b) % m = (a + b) % m := by
  have h1 : a % m + m * (a / m) = a := Nat.mod_add_div a m
  have h : a + b = (a % m + b) + m * (a / m) := by omega
  rw [h, Nat.add_mul_mod_self_left]

/-- Equal residues stay equal residues after adding the same number on the left. -/
theorem add_mod_congr {a b m : Nat} (h : a % m = b % m) (x : Nat) :
    (x + a) % m = (x + b) % m := by
  have h1 : (x + a) % m = (x % m + a % m) % m := Nat.add_mod x a m
  have h2 : (x + b) % m = (x % m + b % m) % m := Nat.add_mod x b m
  rw [h1, h2, h]

/-- From `a ≡ a + b` conclude `m ∣ b`. -/
theorem dvd_of_mod_eq {a b m : Nat} (h : a % m = (a + b) % m) : m ∣ b := by
  have hb0 : b % m = 0 := by
    rcases Nat.eq_zero_or_pos m with hm | hm
    · subst hm
      simp only [Nat.mod_zero] at h
      omega
    have key : a % m = (a % m + b % m) % m := by
      have h1 : (a + b) % m = (a % m + b % m) % m := Nat.add_mod a b m
      rw [← h] at h1
      exact h1
    have ha : a % m < m := Nat.mod_lt _ hm
    have hb : b % m < m := Nat.mod_lt _ hm
    have hsplit : (a % m + b % m) % m
        = if a % m + b % m < m then a % m + b % m else a % m + b % m - m := by
      by_cases hc : a % m + b % m < m
      · rw [if_pos hc, Nat.mod_eq_of_lt hc]
      · rw [if_neg hc, Nat.mod_eq_sub_mod (by omega)]
        rw [Nat.mod_eq_of_lt (by omega)]
    rw [hsplit] at key
    by_cases hc : a % m + b % m < m
    · rw [if_pos hc] at key; omega
    · rw [if_neg hc] at key; omega
  exact Nat.dvd_of_mod_eq_zero hb0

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

theorem length_filter_add_length_filter_not (l : List Nat) (p : Nat → Bool) :
    l.length = (l.filter p).length + (l.filter (fun x => !p x)).length := by
  induction l with
  | nil => simp
  | cons a t ih =>
    rw [List.length_cons, List.filter_cons, List.filter_cons, ih]
    by_cases h : p a = true <;> simp [h] <;> omega

/-- Pigeonhole for distinct natural numbers below `k`. -/
theorem nodup_length_le (k : Nat) : ∀ (l : List Nat), l.Nodup → (∀ x ∈ l, x < k) →
    l.length ≤ k := by
  induction k with
  | zero =>
    intro l _ hlt
    match l with
    | [] => simp
    | a :: _ => exact absurd (hlt a (List.mem_cons_self ..)) (by omega)
  | succ k ih =>
    intro l hnd hlt
    have hsplit := length_filter_add_length_filter_not l (fun x => x == k)
    have hone : (l.filter (fun x => x == k)).length ≤ 1 := by
      rw [← List.countP_eq_length_filter, ← List.count_eq_countP, List.Nodup.count hnd]
      split <;> omega
    have hfil : (l.filter (fun x => !(x == k))).length ≤ k := by
      have hnd' : (l.filter (fun x => !(x == k))).Nodup :=
        List.Sublist.nodup List.filter_sublist hnd
      have hlt' : ∀ x ∈ l.filter (fun x => !(x == k)), x < k := by
        intro x hx
        obtain ⟨hx1, hx2⟩ := List.mem_filter.mp hx
        have hx2' : (x == k) = false := by simpa using hx2
        have hne : x ≠ k := by
          intro h
          rw [h, beq_self_eq_true] at hx2'
          exact Bool.noConfusion hx2'
        have := hlt x hx1
        omega
      exact ih _ hnd' hlt'
    omega

/-! ## The two counting identities -/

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

theorem r_zero (hm : 0 < m) {s : List Nat} (hlt : ∀ x ∈ s, x < m) : r m s 0 = s.length := by
  rw [r_eq, List.countP_eq_length_filter]
  have h : ∀ x ∈ s, s.contains ((x + 0) % m) = true := by
    intro x hx
    rw [Nat.add_zero, Nat.mod_eq_of_lt (hlt x hx)]
    exact List.contains_iff_mem.mpr hx
  congr 1
  exact List.filter_eq_self.mpr h

/-! ## A shift's count is capped by `g`, up to the invariant exception -/

theorem r_le (g : Nat) {m : Nat} {s : List Nat} {t : Nat} (h : allowed g m s t = true) :
    r m s t ≤ g + 1 := by
  have h' : ((sources m s t).length ≤ g ||
      ((sources m s t).length == g + 1 &&
        (sources m s t).all (fun x => (sources m s t).contains ((x + t) % m)))) = true := h
  simp only [Bool.or_eq_true, Bool.and_eq_true, decide_eq_true_eq] at h'
  rcases h' with h' | ⟨h1, _⟩
  · show (sources m s t).length ≤ g + 1
    omega
  · have h2 : (sources m s t).length = g + 1 := beq_iff_eq.mp h1
    show (sources m s t).length ≤ g + 1
    omega

/-- Sums after a cyclic shift: `∑ (aᵢ + t) % m ≡ ∑ aᵢ + |a| * t (mod m)`. -/
theorem sum_shift_mod (l : List Nat) (t m : Nat) :
    (l.map (fun z => (z + t) % m)).sum % m = (l.sum + l.length * t) % m := by
  induction l with
  | nil => simp
  | cons a l ih =>
    have h1 : (((a + t) % m) + (l.map (fun z => (z + t) % m)).sum) % m
        = ((a + t) + (l.sum + l.length * t)) % m := by
      rw [mod_add_left (a + t) ((l.map (fun z => (z + t) % m)).sum) m]
      exact add_mod_congr ih (a + t)
    rw [List.map_cons, List.sum_cons, h1, List.sum_cons, List.length_cons,
      Nat.add_mul, Nat.one_mul]
    congr 1
    omega

theorem all_mem_of_all_contains {a : List Nat} {t m : Nat}
    (hall : a.all (fun x => a.contains ((x + t) % m)) = true) :
    ∀ x ∈ a, (x + t) % m ∈ a := by
  intro x hx
  exact List.contains_iff_mem.mp (List.all_eq_true.mp hall x hx)

/-- A shift with `g + 1` sources that is invariant under `x ↦ x + t` forces `m ∣ (g+1) * t`:
the shift permutes the `(g+1)`-set of sources, so it fixes their sum. -/
theorem sources_dvd (hm : 0 < m) {g : Nat} {s a : List Nat} {t : Nat}
    (hsnd : s.Nodup) (hslt : ∀ x ∈ s, x < m) (ht : t < m)
    (ha : a = sources m s t) (hlen : a.length = g + 1)
    (hinv : a.all (fun x => a.contains ((x + t) % m)) = true) :
    m ∣ (g + 1) * t := by
  have hlt : ∀ x ∈ a, x < m := by
    intro x hx
    rw [ha] at hx
    exact hslt x (List.mem_filter.mp hx).1
  have hlt' : ∀ x ∈ a, (x + t) % m ∈ a := all_mem_of_all_contains hinv
  have hnd : a.Nodup := by
    rw [ha]
    exact List.Sublist.nodup List.filter_sublist hsnd
  have step : ∀ p ∈ a, ∀ q ∈ a, (p + t) % m = (q + t) % m → p = q := by
    intro p hp q hq hpq
    have hp' : p < m := hlt p hp
    have hq' : q < m := hlt q hq
    rw [mod_add_lt hm hp' ht, mod_add_lt hm hq' ht] at hpq
    by_cases c1 : p + t < m <;> by_cases c2 : q + t < m
    · rw [if_pos c1, if_pos c2] at hpq; omega
    · rw [if_pos c1, if_neg c2] at hpq; omega
    · rw [if_neg c1, if_pos c2] at hpq; omega
    · rw [if_neg c1, if_neg c2] at hpq; omega
  have hndy : (a.map (fun z => (z + t) % m)).Nodup := nodup_map_of_inj _ _ hnd step
  have hmem : ∀ z ∈ (a.map (fun z => (z + t) % m)), z ∈ a := by
    intro z hz
    obtain ⟨w, hw, hwz⟩ := List.mem_map.mp hz
    rw [← hwz]
    exact hlt' w hw
  have hperm : (a.map (fun z => (z + t) % m)).Perm a :=
    perm_of_nodup_of_mem _ _ hndy (by simp) hmem
  have hsum : (a.map (fun z => (z + t) % m)).sum = a.sum := perm_sum hperm
  have hmod : (a.map (fun z => (z + t) % m)).sum % m = a.sum % m := by rw [hsum]
  rw [sum_shift_mod, hlen] at hmod
  exact dvd_of_mod_eq hmod.symm

/-- The count of a shift exceeds `g` only when it is `g + 1` and the shift annihilates `g + 1`. -/
theorem r_le_g_add (hm : 0 < m) {g : Nat} {s : List Nat} {t : Nat} (ht : t < m) (ht0 : t ≠ 0)
    (hsnd : s.Nodup) (hslt : ∀ x ∈ s, x < m) (hallow : allowed g m s t = true) :
    r m s t ≤ g + (if (((g + 1) * t) % m == 0) then 1 else 0) := by
  have hcap : r m s t ≤ g + 1 := r_le g hallow
  by_cases hr : r m s t = g + 1
  · have hlen : (sources m s t).length = g + 1 := hr
    have hinv : (sources m s t).all (fun x => (sources m s t).contains ((x + t) % m)) = true := by
      have ha := hallow
      simp only [allowed, Bool.or_eq_true, Bool.and_eq_true, decide_eq_true_eq, beq_iff_eq] at ha
      rcases ha with h | ⟨-, h⟩
      · omega
      · exact h
    have hdvd : m ∣ (g + 1) * t :=
      sources_dvd hm hsnd hslt ht rfl hlen hinv
    have hmod : ((g + 1) * t) % m = 0 := Nat.mod_eq_zero_of_dvd hdvd
    rw [hr, hmod]
    simp
  · have : r m s t ≤ g := by omega
    split <;> omega

/-! ## At most `g` nonzero shifts are annihilated by `g + 1` -/

theorem shift_count_le (hm : 0 < m) (g : Nat) :
    (List.range (m - 1)).countP (fun i => ((g + 1) * (i + 1)) % m == 0) ≤ g := by
  let p : Nat → Bool := fun i => ((g + 1) * (i + 1)) % m == 0
  let f : Nat → Nat := fun i => ((g + 1) * (i + 1)) / m
  have hmain : ((List.range (m - 1)).filter p).length ≤ g := by
    have hmemb : ∀ i ∈ (List.range (m - 1)).filter p, i + 1 < m := by
      intro i hi
      have h1 := List.mem_range.mp (List.mem_filter.mp hi).1
      omega
    have hpf : ∀ i ∈ (List.range (m - 1)).filter p, p i = true := by
      intro i hi
      exact (List.mem_filter.mp hi).2
    have hdvd : ∀ i ∈ (List.range (m - 1)).filter p, (g + 1) * (i + 1) = m * f i := by
      intro i hi
      have hd : m ∣ (g + 1) * (i + 1) := Nat.dvd_of_mod_eq_zero (by simpa [p] using hpf i hi)
      exact (Nat.mul_div_cancel' hd).symm
    have hpos : ∀ i ∈ (List.range (m - 1)).filter p, 0 < f i := by
      intro i hi
      rcases Nat.eq_zero_or_pos (f i) with h0 | hpos
      · have hz : (g + 1) * (i + 1) = 0 := by rw [hdvd i hi, h0, Nat.mul_zero]
        have hq : 0 < (g + 1) * (i + 1) := Nat.mul_pos (Nat.succ_pos g) (by omega)
        omega
      · exact hpos
    have hinj : ∀ a ∈ (List.range (m - 1)).filter p, ∀ b ∈ (List.range (m - 1)).filter p,
        f a - 1 = f b - 1 → a = b := by
      intro a ha b hb he
      have hpa : 0 < f a := hpos a ha
      have hpb : 0 < f b := hpos b hb
      have heq : f a = f b := by omega
      have h1 := hdvd a ha
      have h2 := hdvd b hb
      rw [heq] at h1
      have hcan : (g + 1) * (a + 1) = (g + 1) * (b + 1) := by rw [h1, ← h2]
      have := Nat.mul_left_cancel (Nat.succ_pos g) hcan
      omega
    have hnd : ((List.range (m - 1)).filter p).Nodup :=
      List.Sublist.nodup List.filter_sublist List.nodup_range
    have hndmap : (((List.range (m - 1)).filter p).map (fun i => f i - 1)).Nodup :=
      nodup_map_of_inj _ _ hnd hinj
    have hall : ∀ x ∈ ((List.range (m - 1)).filter p).map (fun i => f i - 1), x < g := by
      intro x hx
      obtain ⟨i, hi, hix⟩ := List.mem_map.mp hx
      rw [← hix]
      have hi1 : i + 1 < m := hmemb i hi
      have hlt : (g + 1) * (i + 1) < (g + 1) * m := by
        have h2 := Nat.mul_lt_mul_of_pos_left hi1 (Nat.succ_pos g)
        omega
      rw [hdvd i hi] at hlt
      have hlt' : m * f i < m * (g + 1) := by
        have h := hlt
        rw [Nat.mul_comm (g + 1) m] at h
        exact h
      have hfi : f i < g + 1 := Nat.lt_of_mul_lt_mul_left hlt' 
      have hfpos : 0 < f i := hpos i hi
      omega
    have hlen := nodup_length_le g _ hndmap hall
    rw [List.length_map] at hlen
    exact hlen
  rw [List.countP_eq_length_filter]
  exact hmain

/-! ## The average bound -/

theorem bound_exact {g b m : Nat} {s : List Nat} (hvalid : valid g b m s = true) :
    s.length * s.length ≤ s.length + g * (m - 1) +
      (List.range (m - 1)).countP (fun i => ((g + 1) * (i + 1)) % m == 0) := by
  have h1 := hvalid
  simp only [valid, Bool.and_eq_true, Bool.or_eq_true, decide_eq_true_eq, beq_iff_eq,
    List.all_eq_true] at h1
  obtain ⟨⟨⟨⟨hm, hlen⟩, hlt⟩, hnd⟩, hok⟩ := h1
  have htot : ((List.range m).map (fun t => r m s t)).sum = s.length * s.length :=
    sum_r hm hnd hlt
  have hr0 : r m s 0 = s.length := r_zero hm hlt
  obtain ⟨k, rfl⟩ : ∃ k, m = k + 1 := ⟨m - 1, by omega⟩
  rw [List.range_succ_eq_map, List.map_cons, List.sum_cons, List.map_map] at htot
  rw [hr0] at htot
  have hmap : (List.map ((fun t => r (k + 1) s t) ∘ Nat.succ) (List.range k))
      = (List.range k).map (fun i => r (k + 1) s (i + 1)) := by
    apply List.map_congr_left
    intro i _
    rfl
  rw [hmap] at htot
  have hpoint : ∀ i ∈ List.range k,
      r (k + 1) s (i + 1) ≤ g + (if (((g + 1) * (i + 1)) % (k + 1) == 0) then 1 else 0) := by
    intro i hi
    rw [List.mem_range] at hi
    have ht : i + 1 < k + 1 := by omega
    have ht0 : i + 1 ≠ 0 := by omega
    have hallow : allowed g (k + 1) s (i + 1) = true := by
      rcases hok (i + 1) (List.mem_range.mpr ht) with h | h
      · omega
      · exact h
    exact r_le_g_add hm ht ht0 hnd hlt hallow
  have hb : ((List.range k).map (fun i => r (k + 1) s (i + 1))).sum
      ≤ g * k + (List.range k).countP (fun i => ((g + 1) * (i + 1)) % (k + 1) == 0) := by
    calc ((List.range k).map (fun i => r (k + 1) s (i + 1))).sum
        ≤ ((List.range k).map (fun i => g +
            (if (((g + 1) * (i + 1)) % (k + 1) == 0) then 1 else 0))).sum :=
          sum_le_sum _ hpoint
      _ = ((List.range k).map (fun _ => g)).sum
            + ((List.range k).map
                (fun i => if (((g + 1) * (i + 1)) % (k + 1) == 0) then 1 else 0)).sum :=
          sum_map_add _ _ _
      _ = g * k + (List.range k).countP (fun i => ((g + 1) * (i + 1)) % (k + 1) == 0) := by
          rw [sum_map_const, sum_map_ite, List.length_range, Nat.mul_comm]
  have hchain : s.length + ((List.range k).map (fun i => r (k + 1) s (i + 1))).sum
      ≤ s.length + (g * k +
        (List.range k).countP (fun i => ((g + 1) * (i + 1)) % (k + 1) == 0)) := by
    omega
  rw [htot] at hchain
  rw [Nat.succ_sub_one]
  omega

theorem bound {g b m : Nat} {s : List Nat} (hvalid : valid g b m s = true) :
    s.length * s.length ≤ s.length + g * (m - 1) + g := by
  have h := bound_exact hvalid
  have hc : (List.range (m - 1)).countP (fun i => ((g + 1) * (i + 1)) % m == 0) ≤ g := by
    rcases Nat.eq_zero_or_pos m with hm | hm
    · subst hm
      rw [Nat.zero_sub, List.range_zero, List.countP_nil]
      exact Nat.zero_le g
    · exact shift_count_le hm g
  omega

/-- `n * (n - 1)` as a difference, so the bound can be quoted in the table's own form. -/
theorem mul_pred (n : Nat) : n * (n - 1) = n * n - n := by
  cases n with
  | zero => simp
  | succ k =>
    have h : (k + 1) * (k + 1) = (k + 1) * k + (k + 1) := by rw [Nat.mul_succ]
    rw [Nat.succ_sub_one, h, Nat.add_sub_cancel]

/-- **The average bound** for a cell: `n` notes force `n (n-1) ≤ g (m-1) + g`. -/
theorem bound_pred {g b m : Nat} {s : List Nat} (hvalid : valid g b m s = true) :
    s.length * (s.length - 1) ≤ g * (m - 1) + g := by
  have h := bound hvalid
  rw [mul_pred]
  omega

end Note
end ModularGolomb

namespace ModularGolomb
namespace Note

/-! ## The strict rule -/

theorem strict_le {g : Nat} {m : Nat} {s : List Nat} {t : Nat} (h : strictOk g m s t = true) :
    r m s t ≤ g := by
  have hle : decide ((sources m s t).length ≤ g) = true := h
  have := of_decide_eq_true hle
  show (sources m s t).length ≤ g
  exact this

theorem allowed_of_strict {g : Nat} {m : Nat} {s : List Nat} {t : Nat}
    (h : strictOk g m s t = true) : allowed g m s t = true := by
  have hle : decide ((sources m s t).length ≤ g) = true := h
  simp only [allowed, hle, Bool.true_or]

/-- A strict ruler is a ruler: the strict reading is the stronger one. -/
theorem valid_of_validStrict {g b m : Nat} {s : List Nat} (h : validStrict g b m s = true) :
    valid g b m s = true := by
  have h1 := h
  simp only [validStrict, Bool.and_eq_true, Bool.or_eq_true, decide_eq_true_eq, beq_iff_eq,
    List.all_eq_true] at h1
  obtain ⟨⟨⟨⟨hm, hlen⟩, hlt⟩, hnd⟩, hok⟩ := h1
  simp only [valid, Bool.and_eq_true, Bool.or_eq_true, decide_eq_true_eq, beq_iff_eq,
    List.all_eq_true]
  refine ⟨⟨⟨⟨hm, hlen⟩, hlt⟩, hnd⟩, ?_⟩
  intro t ht
  rcases hok t ht with h | h
  · exact Or.inl h
  · exact Or.inr (allowed_of_strict h)

theorem fits_of_fitsStrict {g b m : Nat} (h : FitsStrict g b m) : Fits g b m := by
  obtain ⟨s, hs⟩ := h
  exact ⟨s, valid_of_validStrict hs⟩

/-- **The strict counting bound**: with no invariant exception, `n (n-1) ≤ g (m - 1)` — one `g`
sharper than the soft bound, which is exactly why the strict table starts one modulus later. -/
theorem boundStrict {g b m : Nat} {s : List Nat} (hvalid : validStrict g b m s = true) :
    s.length * s.length ≤ s.length + g * (m - 1) := by
  have h1 := hvalid
  simp only [validStrict, Bool.and_eq_true, Bool.or_eq_true, decide_eq_true_eq, beq_iff_eq,
    List.all_eq_true] at h1
  obtain ⟨⟨⟨⟨hm, hlen⟩, hlt⟩, hnd⟩, hok⟩ := h1
  have htot : ((List.range m).map (fun t => r m s t)).sum = s.length * s.length :=
    sum_r hm hnd hlt
  have hr0 : r m s 0 = s.length := r_zero hm hlt
  obtain ⟨k, rfl⟩ : ∃ k, m = k + 1 := ⟨m - 1, by omega⟩
  rw [List.range_succ_eq_map, List.map_cons, List.sum_cons, List.map_map, hr0] at htot
  have hpoint : ∀ i ∈ List.range k, r (k + 1) s (i + 1) ≤ g := by
    intro i hi
    rw [List.mem_range] at hi
    have ht : i + 1 < k + 1 := by omega
    have hok' : strictOk g (k + 1) s (i + 1) = true := by
      rcases hok (i + 1) (List.mem_range.mpr ht) with h | h
      · omega
      · exact h
    exact strict_le hok'
  have hb : ((List.range k).map (fun i => r (k + 1) s (i + 1))).sum ≤ g * k := by
    calc ((List.range k).map (fun i => r (k + 1) s (i + 1))).sum
        ≤ ((List.range k).map (fun _ => g)).sum := sum_le_sum _ hpoint
      _ = g * k := by rw [sum_map_const, List.length_range, Nat.mul_comm]
  have hchain : s.length + ((List.range k).map (fun i => r (k + 1) s (i + 1))).sum
      ≤ s.length + g * k := by omega
  have hsame : s.length + ((List.range k).map (fun i => r (k + 1) s (i + 1))).sum
      = s.length + ((List.map ((fun t => r (k + 1) s t) ∘ Nat.succ) (List.range k))).sum := rfl
  rw [hsame, htot] at hchain
  rw [Nat.succ_sub_one]
  omega

end Note
end ModularGolomb
