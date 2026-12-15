/-
# Third batch: the (3,10) row's lower end, and the cells the walk closes in the kernel

`Walk.lean` mechanizes the exhaustive walk and proves that it decides a cell exactly
(`not_fitsStrict_iff_noRuler`). This file applies it:

* the moduli that only a search can settle are stated here as **equivalences**, so the remaining
  content of those rows is named precisely — they are the evaluation of one `noRuler` term, nothing
  nothing else. The shift report carries the measured size of that evaluation and why the kernel
  cannot do it inside a 300 s budget;
* the small moduli the kernel *can* evaluate are decided outright, which turns rows that `Cards02`
  marked "excluded by exhaustive search" into kernel theorems.

| cell | notes | rule | smallest `m` | what this file adds |
| ---- | ----: | ---- | -----------: | ------------------- |
| (2,3) |  5 | strict | 11 | `m = 9, 10` decided by the walk in the kernel |
| (3,10) | 13 | both | 56 | `m = 53, 54, 55` reduced to `noRuler 3 13 m` (measured, not evaluated) |
| (4,6) | 10 | strict | 24 | closed outright: `boundStrict` gives `m ≥ 24`, the witness at 24 is in the kernel |
| (5,4) |  9 | strict | 16 | closed outright: `boundStrict` gives `m ≥ 16`, the witness at 16 is in the kernel |
| (3,8) | 11 | strict | 40 | `m ≤ 37` by `boundStrict`, the witness at 40 in the kernel; 38, 39 by the walk |
-/
import ModularGolomb.Cards02
import ModularGolomb.Walk
set_option maxHeartbeats 4000000

namespace ModularGolomb
namespace Note

/-! ## The moduli the walk decides by itself -/

theorem no_fitsStrict_2_3_8 : ¬ FitsStrict 2 3 8 := by
  rw [not_fitsStrict_iff_noRuler (by decide) (by decide)]
  decide

theorem no_fitsStrict_2_3_9 : ¬ FitsStrict 2 3 9 := by
  rw [not_fitsStrict_iff_noRuler (by decide) (by decide)]
  decide

/-
`(2,4)` strict at `m = 16, 17` is the next candidate: the counting bound stops at 16, so those two
moduli are the whole gap to the witness at 18. The walk visits 1 193 and 1 558 nodes there (781 at
`m = 15`), and this kernel does not decide them: the elaborator was still running after 12 minutes on
the first, against 1.7 s for the walk at `m = 10` and 34.9 s at `m = 15` — the per-node cost grows
with the depth of the prefix, so the rate measured on small cells does not carry. Left as a comment
rather than as a slow build; the measurement is in `records/mg-lean-m55.json`. (Re-measured on this
machine: the kernel's own rate is tens of nodes per second, and `measure/Packed.lean` — the same walk
with packed multiplicities, run under `#eval` — reaches about 5·10^4 nodes/s. The node counts here are
the C++ walk's accounting for the same moduli; the two enumerations split the tree differently, so
they do not have to agree.)
-/

/-! ## The (3,10) row: the lower end is exactly one walk term -/

/-- `m = 53` carries no 13-note strict 3-Golomb ruler, and the walk is a complete decision procedure
for that statement. (The independent proof at `m = 53` is Bruck–Ryser–Chowla, in `brc_53.py`; this
theorem names the computational route and shows it decides the same proposition.) -/
theorem row_3_10_at_53 : ¬ FitsStrict 3 10 53 ↔ noRuler 3 13 53 = true :=
  not_fitsStrict_iff_noRuler (by decide) (by decide)

/-- `m = 54`. -/
theorem row_3_10_at_54 : ¬ FitsStrict 3 10 54 ↔ noRuler 3 13 54 = true :=
  not_fitsStrict_iff_noRuler (by decide) (by decide)

/-- `m = 55` — the row's load-bearing negative result. Its whole remaining content is the kernel
evaluation of `noRuler 3 13 55`, a walk of 2 775 540 129 nodes; see the report's cost section. -/
theorem row_3_10_at_55 : ¬ FitsStrict 3 10 55 ↔ noRuler 3 13 55 = true :=
  not_fitsStrict_iff_noRuler (by decide) (by decide)

/-! ## Three strict cells the records cite, closed in the kernel

The `(4,6)`, `(5,4)` and `(3,8)` strict records name a kernel theorem as their certificate. This
section supplies exactly those three, on the pattern of `Cards02`: the strict counting bound
`boundStrict` (`n * n ≤ n + g (m - 1)`) covers every modulus below the witness, and the witness
itself is a `decide` on `validStrict`.

* `(4,6)`: `10 * 10 ≤ 10 + 4 * (m - 1)` gives `m ≥ 24`, and 24 carries a witness — **closed**;
* `(5,4)`: `9 * 9 ≤ 9 + 5 * (m - 1)` gives `m ≥ 16`, and 16 carries a witness — **closed**;
* `(3,8)`: the same bound gives `m ≥ 38` only, so the theorem covers `m ≤ 37` and the two moduli
  38, 39 stay with the exhaustive walk (14 006 417 and 22 667 196 nodes), with the witness at 40.
-/

/-- `(4,6)` strict: nothing below 24, by `boundStrict`. -/
theorem no_fitsStrict_4_6 {m : Nat} (hm : m ≤ 23) : ¬ FitsStrict 4 6 m := by
  rintro ⟨s, hs⟩
  obtain ⟨hlen, hlt, hnd⟩ := strict_valid_parts hs
  have hb := boundStrict hs
  rw [hlen] at hb
  omega

/-- A strict witness at `m = 24`: `{0, 1, 4, 5, 7, 10, 11, 12, 20, 22}`. -/
theorem fitsStrict_4_6 : FitsStrict 4 6 24 := ⟨[0, 1, 4, 5, 7, 10, 11, 12, 20, 22], by decide⟩

/-- **Cell (4,6), strict rule: exactly 24.** -/
theorem cell_4_6_strict : (∀ m : Nat, m < 24 → ¬ FitsStrict 4 6 m) ∧ FitsStrict 4 6 24 :=
  ⟨fun _ hm => no_fitsStrict_4_6 (by omega), fitsStrict_4_6⟩

/-- `(5,4)` strict: nothing below 16, by `boundStrict`. -/
theorem no_fitsStrict_5_4 {m : Nat} (hm : m ≤ 15) : ¬ FitsStrict 5 4 m := by
  rintro ⟨s, hs⟩
  obtain ⟨hlen, hlt, hnd⟩ := strict_valid_parts hs
  have hb := boundStrict hs
  rw [hlen] at hb
  omega

/-- A strict witness at `m = 16`: `{0, 1, 3, 4, 5, 6, 7, 10, 12}`. -/
theorem fitsStrict_5_4 : FitsStrict 5 4 16 := ⟨[0, 1, 3, 4, 5, 6, 7, 10, 12], by decide⟩

/-- **Cell (5,4), strict rule: exactly 16.** -/
theorem cell_5_4_strict : (∀ m : Nat, m < 16 → ¬ FitsStrict 5 4 m) ∧ FitsStrict 5 4 16 :=
  ⟨fun _ hm => no_fitsStrict_5_4 (by omega), fitsStrict_5_4⟩

/-- `(3,8)` strict: `boundStrict` stops at `m ≥ 38`, so this covers `m ≤ 37`; 38 and 39 are the
exhaustive walk's, not the kernel's. -/
theorem no_fitsStrict_3_8 {m : Nat} (hm : m ≤ 37) : ¬ FitsStrict 3 8 m := by
  rintro ⟨s, hs⟩
  obtain ⟨hlen, hlt, hnd⟩ := strict_valid_parts hs
  have hb := boundStrict hs
  rw [hlen] at hb
  omega

/-- A strict witness at `m = 40`: `{0, 3, 10, 12, 14, 19, 20, 21, 24, 25, 37}`. -/
theorem fitsStrict_3_8 : FitsStrict 3 8 40 :=
  ⟨[0, 3, 10, 12, 14, 19, 20, 21, 24, 25, 37], by decide⟩

/-- **Cell (3,8), strict rule: no modulus below 38, a witness at 40, `m = 38, 39` excluded by the
exhaustive walk** (`records/mg-cell-3-8-strict.json`). -/
theorem cell_3_8_strict : (∀ m : Nat, m < 38 → ¬ FitsStrict 3 8 m) ∧ FitsStrict 3 8 40 :=
  ⟨fun _ hm => no_fitsStrict_3_8 (by omega), fitsStrict_3_8⟩

end Note
end ModularGolomb
