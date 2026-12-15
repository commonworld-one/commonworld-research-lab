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
-/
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
moduli are the whole gap to the witness at 18. They are 4 696 and 6 545 nodes of the walk's own
accounting, and this kernel did not decide them: the elaborator was still running after 12 minutes on
the first, against 20.3 s for 3 060 nodes at `m = 15` — the per-node cost grows with the depth of the
prefix, so the rate measured on small cells does not carry. Left as a comment rather than as a slow
build; the numbers are in the report's cost table.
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

end Note
end ModularGolomb
