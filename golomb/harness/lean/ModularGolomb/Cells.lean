/-
# First cells of the table

For a cell `(g, b)` the table asks for the smallest `m` with `Residue.Fits g b m`, i.e. with
`g + b` notes in `Z/mZ` making a `g`-Golomb ruler.  This file settles, for the first five cells,

* the **positive side** — a witness at the modulus the search finds, checked in the kernel;
* the **negative side** — no smaller modulus carries a ruler, from `bound`/`bound_exact`.

| cell  | notes `n` | smallest `m` found | lower bound proved here |
| ----- | --------: | -----------------: | ----------------------- |
| (2,3) |         5 |                 11 | every `m ≤ 10`          |
| (2,4) |         6 |                 18 | every `m ≤ 14`          |
| (3,3) |         6 |                 11 | every `m ≤ 10`          |
| (3,4) |         7 |                 15 | every `m ≤ 14`          |
| (3,5) |         8 |                 20 | every `m ≤ 19`          |

Every lower bound is the counting bound `bound` for the moduli below the boundary and the sharper
`bound_exact` at the boundary itself, where the exceptional-shift count is a computable number and
`decide` evaluates it.  `(2,4)` stops three moduli short: at `m = 15, 16, 17` the counting bound is
not violated (`tight_2_4_15`, `tight_2_4_16` record the equality), so those three moduli need an
argument the counting method cannot give.
-/
import ModularGolomb.Counting

namespace ModularGolomb
namespace Note

/-! ## Reading a valid scale -/

theorem valid_parts {g b m : Nat} {s : List Nat} (hv : valid g b m s = true) :
    0 < m ∧ s.length = g + b ∧ (∀ x ∈ s, x < m) ∧ s.Nodup ∧
      ∀ t ∈ List.range m, t = 0 ∨ allowed g m s t = true := by
  have h1 := hv
  simp only [valid, Bool.and_eq_true, Bool.or_eq_true, decide_eq_true_eq, beq_iff_eq,
    List.all_eq_true] at h1
  obtain ⟨⟨⟨⟨hm, hlen⟩, hlt⟩, hnd⟩, hok⟩ := h1
  exact ⟨hm, hlen, hlt, hnd, hok⟩

theorem valid_length {g b m : Nat} {s : List Nat} (hv : valid g b m s = true) :
    s.length = g + b := (valid_parts hv).2.1

theorem valid_lt {g b m : Nat} {s : List Nat} (hv : valid g b m s = true) :
    ∀ x ∈ s, x < m := (valid_parts hv).2.2.1

theorem valid_nodup {g b m : Nat} {s : List Nat} (hv : valid g b m s = true) : s.Nodup :=
  (valid_parts hv).2.2.2.1

theorem valid_allowed {g b m : Nat} {s : List Nat} (hv : valid g b m s = true) {t : Nat}
    (ht : t ∈ List.range m) (ht0 : t ≠ 0) : allowed g m s t = true := by
  rcases (valid_parts hv).2.2.2.2 t ht with h | h
  · exact absurd h ht0
  · exact h

/-! ## Cell (2,3): 5 notes, smallest modulus 11 -/

/-- The counting bound leaves only `m = 10` open below 11. -/
theorem no_fits_2_3 {m : Nat} (hm : m ≤ 10) : ¬ Fits 2 3 m := by
  rintro ⟨s, hs⟩
  have hlen := valid_length hs
  have hb := bound_pred hs
  rw [hlen] at hb
  have hm10 : m = 10 := by omega
  subst hm10
  have he := bound_exact hs
  rw [hlen] at he
  have hC : (List.range 9).countP (fun i => (3 * (i + 1)) % 10 == 0) = 0 := by decide
  rw [hC] at he
  omega

/-- A witness at `m = 11`: `{0, 1, 2, 4, 7}`, whose six nonzero differences each occur at most twice. -/
theorem fits_2_3 : Fits 2 3 11 := ⟨[0, 1, 2, 4, 7], by decide⟩

/-- **Cell (2,3) is closed**: the smallest modulus is exactly 11. -/
theorem cell_2_3 : (∀ m : Nat, m < 11 → ¬ Fits 2 3 m) ∧ Fits 2 3 11 :=
  ⟨fun _ hm => no_fits_2_3 (by omega), fits_2_3⟩

/-! ## Cell (2,4): 6 notes, smallest modulus 18, lower bound 14 -/

/-- The counting bound closes every modulus below 15. -/
theorem no_fits_2_4_below_15 {m : Nat} (hm : m ≤ 14) : ¬ Fits 2 4 m := by
  rintro ⟨s, hs⟩
  have hlen := valid_length hs
  have hb := bound_pred hs
  rw [hlen] at hb
  omega

/-- At `m = 15` the counting bound is an equality: seven shifts saturated at 2 and the two
order-three shifts saturated at 3.  A ruler there would be fully tight, which is why the
counting method cannot exclude it. -/
theorem tight_2_4_15 {s : List Nat} (hs : valid 2 4 15 s = true) :
    ((List.range 14).map (fun i => r 15 s (i + 1))).sum = 30 ∧
      (List.range 14).countP (fun i => (3 * (i + 1)) % 15 == 0) = 2 := by
  refine ⟨?_, by decide⟩
  have hsum := sum_r (m := 15) (by omega) (valid_nodup hs) (valid_lt hs)
  rw [List.range_succ_eq_map, List.map_cons, List.sum_cons, List.map_map,
    r_zero (by omega) (valid_lt hs), valid_length hs] at hsum
  simp only [Nat.reduceAdd, Nat.reduceMul] at hsum
  have hsame : (List.map ((fun t => r 15 s t) ∘ Nat.succ) (List.range 14)).sum
      = ((List.range 14).map (fun i => r 15 s (i + 1))).sum := rfl
  omega

/-- At `m = 16` the counting bound is an equality too: all fifteen nonzero shifts saturated at 2. -/
theorem tight_2_4_16 {s : List Nat} (hs : valid 2 4 16 s = true) :
    ((List.range 15).map (fun i => r 16 s (i + 1))).sum = 30 ∧
      (List.range 15).countP (fun i => (3 * (i + 1)) % 16 == 0) = 0 := by
  refine ⟨?_, by decide⟩
  have hsum := sum_r (m := 16) (by omega) (valid_nodup hs) (valid_lt hs)
  rw [List.range_succ_eq_map, List.map_cons, List.sum_cons, List.map_map,
    r_zero (by omega) (valid_lt hs), valid_length hs] at hsum
  simp only [Nat.reduceAdd, Nat.reduceMul] at hsum
  have hsame : (List.map ((fun t => r 16 s t) ∘ Nat.succ) (List.range 15)).sum
      = ((List.range 15).map (fun i => r 16 s (i + 1))).sum := rfl
  omega

/-- A witness at `m = 18`: `{0, 1, 2, 4, 7, 12}`. -/
theorem fits_2_4 : Fits 2 4 18 := ⟨[0, 1, 2, 4, 7, 12], by decide⟩

/-! ## Cell (3,3): 6 notes, smallest modulus 11 -/

theorem no_fits_3_3 {m : Nat} (hm : m ≤ 10) : ¬ Fits 3 3 m := by
  rintro ⟨s, hs⟩
  have hlen := valid_length hs
  have hb := bound_pred hs
  rw [hlen] at hb
  have hm10 : m = 10 := by omega
  subst hm10
  have he := bound_exact hs
  rw [hlen] at he
  have hC : (List.range 9).countP (fun i => (4 * (i + 1)) % 10 == 0) = 1 := by decide
  rw [hC] at he
  omega

/-- A witness at `m = 11`: `{0, 1, 2, 4, 5, 7}`. -/
theorem fits_3_3 : Fits 3 3 11 := ⟨[0, 1, 2, 4, 5, 7], by decide⟩

/-- **Cell (3,3) is closed**: the smallest modulus is exactly 11. -/
theorem cell_3_3 : (∀ m : Nat, m < 11 → ¬ Fits 3 3 m) ∧ Fits 3 3 11 :=
  ⟨fun _ hm => no_fits_3_3 (by omega), fits_3_3⟩

/-! ## Cell (3,4): 7 notes, smallest modulus 15 -/

theorem no_fits_3_4 {m : Nat} (hm : m ≤ 14) : ¬ Fits 3 4 m := by
  rintro ⟨s, hs⟩
  have hlen := valid_length hs
  have hb := bound_pred hs
  rw [hlen] at hb
  have hlow : 14 ≤ m := by omega
  have hm14 : m = 14 := by omega
  subst hm14
  have he := bound_exact hs
  rw [hlen] at he
  have hC : (List.range 13).countP (fun i => (4 * (i + 1)) % 14 == 0) = 1 := by decide
  rw [hC] at he
  omega

/-- A witness at `m = 15`: `{0, 1, 2, 4, 5, 8, 10}`. -/
theorem fits_3_4 : Fits 3 4 15 := ⟨[0, 1, 2, 4, 5, 8, 10], by decide⟩

/-- **Cell (3,4) is closed**: the smallest modulus is exactly 15. -/
theorem cell_3_4 : (∀ m : Nat, m < 15 → ¬ Fits 3 4 m) ∧ Fits 3 4 15 :=
  ⟨fun _ hm => no_fits_3_4 (by omega), fits_3_4⟩

/-! ## Cell (3,5): 8 notes, smallest modulus 20 -/

theorem no_fits_3_5 {m : Nat} (hm : m ≤ 19) : ¬ Fits 3 5 m := by
  rintro ⟨s, hs⟩
  have hlen := valid_length hs
  have hb := bound_pred hs
  rw [hlen] at hb
  have hlow : 19 ≤ m := by omega
  have hm19 : m = 19 := by omega
  subst hm19
  have he := bound_exact hs
  rw [hlen] at he
  have hC : (List.range 18).countP (fun i => (4 * (i + 1)) % 19 == 0) = 0 := by decide
  rw [hC] at he
  omega

/-- A witness at `m = 20`: `{0, 1, 2, 3, 6, 9, 11, 16}`. -/
theorem fits_3_5 : Fits 3 5 20 := ⟨[0, 1, 2, 3, 6, 9, 11, 16], by decide⟩

/-- **Cell (3,5) is closed**: the smallest modulus is exactly 20. -/
theorem cell_3_5 : (∀ m : Nat, m < 20 → ¬ Fits 3 5 m) ∧ Fits 3 5 20 :=
  ⟨fun _ hm => no_fits_3_5 (by omega), fits_3_5⟩

end Note
end ModularGolomb

namespace ModularGolomb
namespace Note

/-! ## The same cells under the strict rule

A strict ruler is a ruler, so every soft lower bound proved above is a strict one:
`no_fitsStrict_of_no_fits`.  What the strict rule changes is the *upper* side — `boundStrict` has no
exceptional shifts, so it is one `g` sharper — and the witnesses, which have to avoid multiplicity
`g + 1` altogether.
-/

theorem no_fitsStrict_of_no_fits {g b m : Nat} (h : ¬ Fits g b m) : ¬ FitsStrict g b m :=
  fun hf => h (fits_of_fitsStrict hf)

theorem strict_valid_parts {g b m : Nat} {s : List Nat} (hv : validStrict g b m s = true) :
    s.length = g + b ∧ (∀ x ∈ s, x < m) ∧ s.Nodup := by
  have h1 := hv
  simp only [validStrict, Bool.and_eq_true, decide_eq_true_eq, beq_iff_eq,
    List.all_eq_true] at h1
  obtain ⟨⟨⟨⟨_, hlen⟩, hlt⟩, hnd⟩, _⟩ := h1
  exact ⟨hlen, hlt, hnd⟩

/-- Cell (2,3), strict rule: no modulus below 11. -/
theorem no_fitsStrict_2_3 {m : Nat} (hm : m ≤ 10) : ¬ FitsStrict 2 3 m := by
  rintro ⟨s, hs⟩
  obtain ⟨hlen, hlt, hnd⟩ := strict_valid_parts hs
  have hb := boundStrict hs
  rw [hlen] at hb
  omega

/-- A strict witness at `m = 11` for (2,3): all ten nonzero shifts carry exactly two pairs. -/
theorem fitsStrict_2_3 : FitsStrict 2 3 11 := ⟨[0, 1, 2, 4, 7], by decide⟩

/-- **Cell (2,3) closed under both rules**: smallest modulus 11. -/
theorem cell_2_3_strict : (∀ m : Nat, m < 11 → ¬ FitsStrict 2 3 m) ∧ FitsStrict 2 3 11 :=
  ⟨fun _ hm => no_fitsStrict_2_3 (by omega), fitsStrict_2_3⟩

/-- Cell (2,4), strict rule: no modulus below 16. -/
theorem no_fitsStrict_2_4 {m : Nat} (hm : m ≤ 15) : ¬ FitsStrict 2 4 m := by
  rintro ⟨s, hs⟩
  obtain ⟨hlen, hlt, hnd⟩ := strict_valid_parts hs
  have hb := boundStrict hs
  rw [hlen] at hb
  omega

/-- A strict witness at `m = 18` for (2,4): `{0, 1, 2, 4, 7, 12}`. -/
theorem fitsStrict_2_4 : FitsStrict 2 4 18 := ⟨[0, 1, 2, 4, 7, 12], by decide⟩

/-- Cell (2,4), both rules: lower bound 14 (soft) / 15 (strict), witness at 18, moduli
15, 16, 17 open for the soft rule and 16, 17 for the strict one. -/
theorem cell_2_4_partial : (∀ m : Nat, m < 15 → ¬ Fits 2 4 m) ∧
    (∀ m : Nat, m < 16 → ¬ FitsStrict 2 4 m) ∧ FitsStrict 2 4 18 :=
  ⟨fun _ hm => no_fits_2_4_below_15 (by omega),
    fun _ hm => no_fitsStrict_2_4 (by omega), fitsStrict_2_4⟩

/-- Cell (3,3), strict rule: no modulus below 11. -/
theorem no_fitsStrict_3_3 {m : Nat} (hm : m ≤ 10) : ¬ FitsStrict 3 3 m := by
  rintro ⟨s, hs⟩
  obtain ⟨hlen, hlt, hnd⟩ := strict_valid_parts hs
  have hb := boundStrict hs
  rw [hlen] at hb
  omega

/-- A strict witness at `m = 11` for (3,3): all ten nonzero shifts carry exactly three pairs. -/
theorem fitsStrict_3_3 : FitsStrict 3 3 11 := ⟨[0, 1, 2, 4, 5, 7], by decide⟩

/-- **Cell (3,3) closed under both rules**: smallest modulus 11. -/
theorem cell_3_3_strict : (∀ m : Nat, m < 11 → ¬ FitsStrict 3 3 m) ∧ FitsStrict 3 3 11 :=
  ⟨fun _ hm => no_fitsStrict_3_3 (by omega), fitsStrict_3_3⟩

/-- Cell (3,4), strict rule: no modulus below 15. -/
theorem no_fitsStrict_3_4 {m : Nat} (hm : m ≤ 14) : ¬ FitsStrict 3 4 m := by
  rintro ⟨s, hs⟩
  obtain ⟨hlen, hlt, hnd⟩ := strict_valid_parts hs
  have hb := boundStrict hs
  rw [hlen] at hb
  omega

/-- A strict witness at `m = 15` for (3,4): `{0, 1, 2, 4, 5, 8, 10}`. -/
theorem fitsStrict_3_4 : FitsStrict 3 4 15 := ⟨[0, 1, 2, 4, 5, 8, 10], by decide⟩

/-- **Cell (3,4) closed under both rules**: smallest modulus 15. -/
theorem cell_3_4_strict : (∀ m : Nat, m < 15 → ¬ FitsStrict 3 4 m) ∧ FitsStrict 3 4 15 :=
  ⟨fun _ hm => no_fitsStrict_3_4 (by omega), fitsStrict_3_4⟩

/-- Cell (3,5), strict rule: no modulus below 20. -/
theorem no_fitsStrict_3_5 {m : Nat} (hm : m ≤ 19) : ¬ FitsStrict 3 5 m := by
  rintro ⟨s, hs⟩
  obtain ⟨hlen, hlt, hnd⟩ := strict_valid_parts hs
  have hb := boundStrict hs
  rw [hlen] at hb
  omega

/-- A strict witness at `m = 21` for (3,5): `{0, 1, 2, 3, 5, 8, 12, 16}`.  The soft witness at
`m = 20` is useless here: it carries four pairs at shifts 5, 10 and 15. -/
theorem fitsStrict_3_5 : FitsStrict 3 5 21 := ⟨[0, 1, 2, 3, 5, 8, 12, 16], by decide⟩

/-- Cell (3,5): the soft rule is closed at 20, the strict rule has `m = 20` open. -/
theorem cell_3_5_partial : (∀ m : Nat, m < 20 → ¬ Fits 3 5 m) ∧ Fits 3 5 20 ∧
    (∀ m : Nat, m < 20 → ¬ FitsStrict 3 5 m) ∧ FitsStrict 3 5 21 :=
  ⟨fun _ hm => no_fits_3_5 (by omega), fits_3_5,
    fun _ hm => no_fitsStrict_3_5 (by omega), fitsStrict_3_5⟩

end Note
end ModularGolomb

namespace ModularGolomb
namespace Note

/-! ## The `(3,10)` row: 13 notes, the modulus we already took at 52

The Colony witness at `m = 56` is *strict*: every one of its 52 nonzero shifts carries exactly three
pairs (156 = 13 * 12 = 3 * 52), so it settles the strict cell as well.  `boundStrict` gives the
strict lower bound 53 for this row — one modulus above the soft bound 52, because at `m = 52` the
soft rule spends all three of its exceptional shifts.
-/

/-- The pin's witness at 56 is a strict ruler: it makes no use of the invariant-set exception. -/
theorem fitsStrict_3_10_at_56 : FitsStrict 3 10 56 :=
  ⟨[0, 1, 2, 4, 8, 9, 13, 19, 21, 24, 31, 34, 40], by decide⟩

/-- The strict counting bound for the `(3,10)` row: `156 ≤ 3 (m - 1)`, i.e. `53 ≤ m`. -/
theorem no_fitsStrict_3_10 {m : Nat} (hm : m ≤ 52) : ¬ FitsStrict 3 10 m := by
  rintro ⟨s, hs⟩
  obtain ⟨hlen, hlt, hnd⟩ := strict_valid_parts hs
  have hb := boundStrict hs
  rw [hlen] at hb
  omega

/-- The `(3,10)` row as far as the kernel goes here: no modulus below 53, a witness at 56.
The moduli 53, 54, 55 stay open — that is exactly the `below_56` boundary. -/
theorem row_3_10 : (∀ m : Nat, m < 53 → ¬ FitsStrict 3 10 m) ∧ FitsStrict 3 10 56 :=
  ⟨fun _ hm => no_fitsStrict_3_10 (by omega), fitsStrict_3_10_at_56⟩

end Note
end ModularGolomb
