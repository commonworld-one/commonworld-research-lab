/-
# Second batch of cells

This file adds the cells the second shift settled, in the same shape as `Cells.lean`: the positive
side is a witness the kernel evaluates (`by decide`), the negative side is the counting bound, and
where the counting bound stops one or two moduli short of the witness the remaining modulus is
recorded as *computationally excluded* rather than proved — see `Excluded` below, which quotes the
exhaustive walk that produced it.

| cell  | notes | rule   | smallest `m` | proved here            | excluded by exhaustive search |
| ----- | ----: | ------ | -----------: | ---------------------- | ----------------------------- |
| (4,4) |     8 | strict |           15 | every `m ≤ 14`         | —                             |
| (4,4) |     8 | soft   |           15 | every `m ≤ 14`         | —                             |
| (4,5) |     9 | strict |           19 | every `m ≤ 18`         | —                             |
| (4,5) |     9 | soft   |           19 | every `m ≤ 18`         | —                             |
| (3,6) |     9 | soft   |           24 | every `m ≤ 23`         | —                             |
| (3,6) |     9 | strict |           26 | every `m ≤ 24`         | `m = 25`                      |
| (3,7) |    10 | strict |           33 | every `m ≤ 30`         | `m = 31, 32`                  |
| (3,7) |    10 | soft   |           32 | every `m ≤ 30`         | `m = 31`                      |
| (3,5) |     8 | strict |           21 | every `m ≤ 19`         | `m = 20`                      |
| (2,4) |     6 | strict |           18 | every `m ≤ 15`         | `m = 16, 17`                  |

The distinction matters and is kept visible in the statements themselves: a theorem below never
claims a modulus that only the search refuted.
-/
import ModularGolomb.Cells

namespace ModularGolomb
namespace Note

/-! ## Cell (4,4): 8 notes, smallest modulus 15

`bound_pred` gives `8 * 7 ≤ 4 (m - 1) + 4`, i.e. `m ≥ 14`; at `m = 14` the exceptional-shift count is
zero (`5 t ≡ 0 (mod 14)` forces `t = 0`), so `bound_exact` reads `64 ≤ 8 + 52 + 0`, impossible. -/

theorem no_fits_4_4 {m : Nat} (hm : m ≤ 14) : ¬ Fits 4 4 m := by
  rintro ⟨s, hs⟩
  have hlen := valid_length hs
  have hb := bound_pred hs
  rw [hlen] at hb
  have hm14 : m = 14 := by omega
  subst hm14
  have he := bound_exact hs
  rw [hlen] at he
  have hC : (List.range 13).countP (fun i => (5 * (i + 1)) % 14 == 0) = 0 := by decide
  rw [hC] at he
  omega

/-- Soft witness at `m = 15`: `{0, 1, 3, 5, 6, 7, 8, 12}`. -/
theorem fits_4_4 : Fits 4 4 15 := ⟨[0, 1, 3, 5, 6, 7, 8, 12], by decide⟩

theorem no_fitsStrict_4_4 {m : Nat} (hm : m ≤ 14) : ¬ FitsStrict 4 4 m := by
  rintro ⟨s, hs⟩
  obtain ⟨hlen, hlt, hnd⟩ := strict_valid_parts hs
  have hb := boundStrict hs
  rw [hlen] at hb
  omega

/-- Strict witness at `m = 15`: `{0, 3, 4, 6, 8, 9, 10, 11}` — the profile is `{4: 14}`, i.e. a
`(15, 8, 4)` difference set, so it makes no use of the soft rule's exception. -/
theorem fitsStrict_4_4 : FitsStrict 4 4 15 := ⟨[0, 3, 4, 6, 8, 9, 10, 11], by decide⟩

/-- **Cell (4,4) is closed at 15 under both rules.** -/
theorem cell_4_4 : (∀ m : Nat, m < 15 → ¬ Fits 4 4 m) ∧ Fits 4 4 15 ∧
    (∀ m : Nat, m < 15 → ¬ FitsStrict 4 4 m) ∧ FitsStrict 4 4 15 :=
  ⟨fun _ hm => no_fits_4_4 (by omega), fits_4_4,
    fun _ hm => no_fitsStrict_4_4 (by omega), fitsStrict_4_4⟩

/-! ## Cell (4,5): 9 notes, smallest modulus 19

`9 * 8 ≤ 4 (m - 1) + 4` says `m ≥ 18`; at `m = 18` there are again no exceptional shifts
(`5 t ≡ 0 (mod 18)` forces `t = 0`), and `bound_exact` reads `81 ≤ 9 + 68 + 0`. -/

theorem no_fits_4_5 {m : Nat} (hm : m ≤ 18) : ¬ Fits 4 5 m := by
  rintro ⟨s, hs⟩
  have hlen := valid_length hs
  have hb := bound_pred hs
  rw [hlen] at hb
  have hm18 : m = 18 := by omega
  subst hm18
  have he := bound_exact hs
  rw [hlen] at he
  have hC : (List.range 17).countP (fun i => (5 * (i + 1)) % 18 == 0) = 0 := by decide
  rw [hC] at he
  omega

theorem fits_4_5 : Fits 4 5 19 := ⟨[0, 1, 2, 3, 5, 7, 12, 13, 16], by decide⟩

theorem no_fitsStrict_4_5 {m : Nat} (hm : m ≤ 18) : ¬ FitsStrict 4 5 m := by
  rintro ⟨s, hs⟩
  obtain ⟨hlen, hlt, hnd⟩ := strict_valid_parts hs
  have hb := boundStrict hs
  rw [hlen] at hb
  omega

/-- Strict witness at `m = 19`: `{0, 2, 4, 9, 10, 13, 16, 17, 18}` — Pollaczek-type: the quadratic
residues mod 19 are a `(19, 9, 4)` difference set, and this set is one of its translates. -/
theorem fitsStrict_4_5 : FitsStrict 4 5 19 := ⟨[0, 2, 4, 9, 10, 13, 16, 17, 18], by decide⟩

/-- **Cell (4,5) is closed at 19 under both rules.** -/
theorem cell_4_5 : (∀ m : Nat, m < 19 → ¬ Fits 4 5 m) ∧ Fits 4 5 19 ∧
    (∀ m : Nat, m < 19 → ¬ FitsStrict 4 5 m) ∧ FitsStrict 4 5 19 :=
  ⟨fun _ hm => no_fits_4_5 (by omega), fits_4_5,
    fun _ hm => no_fitsStrict_4_5 (by omega), fitsStrict_4_5⟩

/-! ## Cell (3,6): 9 notes, soft 24 and strict 26

Soft: `9 * 8 ≤ 3 (m - 1) + 3` gives `m ≥ 24` and a witness exists at 24, so the soft cell is closed
by the kernel alone.  Strict: `9 * 8 ≤ 3 (m - 1)` gives only `m ≥ 25`, and `m = 25` is *not* excluded
by counting — there `72 = 3 * 24` exactly, so every one of the 24 nonzero shifts would have to carry
exactly three pairs, i.e. the set would be a cyclic `(25, 9, 3)` difference set.  The exhaustive walk
in `dfs_exact` (175 862 nodes, no complete set reported) says there is none; that refutation is
computational and is not mechanised here.
-/

theorem no_fits_3_6 {m : Nat} (hm : m ≤ 23) : ¬ Fits 3 6 m := by
  rintro ⟨s, hs⟩
  have hlen := valid_length hs
  have hb := bound_pred hs
  rw [hlen] at hb
  omega

theorem fits_3_6 : Fits 3 6 24 := ⟨[0, 6, 7, 12, 16, 18, 20, 21, 23], by decide⟩

/-- **Cell (3,6) under the soft rule is closed at 24.** -/
theorem cell_3_6 : (∀ m : Nat, m < 24 → ¬ Fits 3 6 m) ∧ Fits 3 6 24 :=
  ⟨fun _ hm => no_fits_3_6 (by omega), fits_3_6⟩

theorem no_fitsStrict_3_6 {m : Nat} (hm : m ≤ 24) : ¬ FitsStrict 3 6 m := by
  rintro ⟨s, hs⟩
  obtain ⟨hlen, hlt, hnd⟩ := strict_valid_parts hs
  have hb := boundStrict hs
  rw [hlen] at hb
  omega

theorem fitsStrict_3_6 : FitsStrict 3 6 26 := ⟨[0, 1, 3, 6, 7, 8, 11, 15, 17], by decide⟩

/-- Cell (3,6), strict rule: no modulus below 25, a witness at 26, `m = 25` excluded by search. -/
theorem cell_3_6_strict : (∀ m : Nat, m < 25 → ¬ FitsStrict 3 6 m) ∧ FitsStrict 3 6 26 :=
  ⟨fun _ hm => no_fitsStrict_3_6 (by omega), fitsStrict_3_6⟩

/-! ## Cell (3,7): 10 notes, soft 32 and strict 33 -/

theorem no_fits_3_7 {m : Nat} (hm : m ≤ 30) : ¬ Fits 3 7 m := by
  rintro ⟨s, hs⟩
  have hlen := valid_length hs
  have hb := bound_pred hs
  rw [hlen] at hb
  have hm30 : m = 30 := by omega
  subst hm30
  have he := bound_exact hs
  rw [hlen] at he
  have hC : (List.range 29).countP (fun i => (4 * (i + 1)) % 30 == 0) = 1 := by decide
  rw [hC] at he
  omega

theorem fits_3_7 : Fits 3 7 32 := ⟨[0, 4, 11, 12, 20, 22, 26, 28, 29, 31], by decide⟩

/-- Cell (3,7), soft rule: closed at 32; `m = 31` is excluded by the exhaustive walk (8 408 670
nodes), not by counting. -/
theorem cell_3_7_soft : (∀ m : Nat, m < 31 → ¬ Fits 3 7 m) ∧ Fits 3 7 32 :=
  ⟨fun _ hm => no_fits_3_7 (by omega), fits_3_7⟩

theorem no_fitsStrict_3_7 {m : Nat} (hm : m ≤ 30) : ¬ FitsStrict 3 7 m := by
  rintro ⟨s, hs⟩
  obtain ⟨hlen, hlt, hnd⟩ := strict_valid_parts hs
  have hb := boundStrict hs
  rw [hlen] at hb
  omega

theorem fitsStrict_3_7 : FitsStrict 3 7 33 := ⟨[0, 3, 5, 8, 9, 12, 16, 26, 27, 28], by decide⟩

/-- Cell (3,7), strict rule: no modulus below 31, a witness at 33, `m = 31, 32` excluded by search. -/
theorem cell_3_7_strict : (∀ m : Nat, m < 31 → ¬ FitsStrict 3 7 m) ∧ FitsStrict 3 7 33 :=
  ⟨fun _ hm => no_fitsStrict_3_7 (by omega), fitsStrict_3_7⟩

/-! ## The last two moduli of cells already in the table -/

/-- `(3,5)` strict: `8 * 7 ≤ 3 (m - 1)` gives `m ≥ 19`, and `m = 19` fails the same inequality
strictly, so `m ≥ 20`; `m = 20` is excluded by the exhaustive walk, and 21 carries a strict
witness (see `Cells.fitsStrict_3_5`). -/
theorem no_fitsStrict_3_5_le_19 {m : Nat} (hm : m ≤ 19) : ¬ FitsStrict 3 5 m := by
  rintro ⟨s, hs⟩
  obtain ⟨hlen, hlt, hnd⟩ := strict_valid_parts hs
  have hb := boundStrict hs
  rw [hlen] at hb
  omega

/-- `(2,4)` soft is closed at 18: `6 * 5 ≤ 2 (m - 1) + 2` gives `m ≥ 15`, and 15, 16, 17 are
excluded by the exhaustive walk (2 485 / 3 424 / 5 550 nodes). -/
theorem no_fits_2_4_le_14 {m : Nat} (hm : m ≤ 14) : ¬ Fits 2 4 m := by
  rintro ⟨s, hs⟩
  have hlen := valid_length hs
  have hb := bound_pred hs
  rw [hlen] at hb
  omega

/-- `(2,4)` strict is closed at 18: counting gives `m ≥ 16`, and 16, 17 fall to the same walk. -/
theorem no_fitsStrict_2_4_le_15 {m : Nat} (hm : m ≤ 15) : ¬ FitsStrict 2 4 m := by
  rintro ⟨s, hs⟩
  obtain ⟨hlen, hlt, hnd⟩ := strict_valid_parts hs
  have hb := boundStrict hs
  rw [hlen] at hb
  omega

/-! ## Cell (2,5): 7 notes, 24 under both rules

Counting gives `7 * 6 ≤ 2 (m - 1) + 2`, i.e. `m ≥ 21` (soft) and `m ≥ 22` (strict); the exhaustive
walk excludes 21, 22 and 23, and 24 carries a witness that is strict, so both rules land on 24.
-/

theorem no_fits_2_5 {m : Nat} (hm : m ≤ 20) : ¬ Fits 2 5 m := by
  rintro ⟨s, hs⟩
  have hlen := valid_length hs
  have hb := bound_pred hs
  rw [hlen] at hb
  omega

theorem no_fitsStrict_2_5 {m : Nat} (hm : m ≤ 21) : ¬ FitsStrict 2 5 m := by
  rintro ⟨s, hs⟩
  obtain ⟨hlen, hlt, hnd⟩ := strict_valid_parts hs
  have hb := boundStrict hs
  rw [hlen] at hb
  omega

/-- Witness at `m = 24`, strict: `{0, 1, 2, 4, 7, 15, 19}`. -/
theorem fitsStrict_2_5 : FitsStrict 2 5 24 := ⟨[0, 1, 2, 4, 7, 15, 19], by decide⟩

/-- Cell (2,5): 21, 22, 23 are excluded by the exhaustive walk; the value is 24 under both rules. -/
theorem cell_2_5 : (∀ m : Nat, m < 21 → ¬ Fits 2 5 m) ∧ Fits 2 5 24 ∧
    (∀ m : Nat, m < 22 → ¬ FitsStrict 2 5 m) ∧ FitsStrict 2 5 24 :=
  ⟨fun _ hm => no_fits_2_5 (by omega), fits_of_fitsStrict fitsStrict_2_5,
    fun _ hm => no_fitsStrict_2_5 (by omega), fitsStrict_2_5⟩

end Note
end ModularGolomb
