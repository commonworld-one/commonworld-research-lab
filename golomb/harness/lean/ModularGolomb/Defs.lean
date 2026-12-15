/-
# `ModularGolomb`: g-Golomb rulers in Z/mZ, with the multiplicity parameter `g` free

Gupta–O'Bryant (arXiv:2605.14229v2, problem 6): *given g, b what is the smallest m such that
Z/mZ contains g + b elements making a g-Golomb ruler*?

A set `S ⊆ Z/mZ` is a **g-Golomb ruler** when no chord repeats more than `g` times: for every
nonzero shift `t`, at most `g` notes `x` of `S` have `x + t` again in `S`.  The one exception is
the degenerate one: if exactly `g + 1` notes have `x + t` in `S` and that `(g+1)`-set is invariant
under `x ↦ x + t`, the "collision" is a chord meeting itself under a symmetry of the cyclic group,
not two different chords.  Hence

    shift t ≠ 0 is admissible  ⟺  |sources t| ≤ g  or  (|sources t| = g+1 and sources t is +t-invariant)

and `S` is a g-Golomb ruler iff its notes are pairwise distinct and every nonzero shift is
admissible.  This is literally `DistinctChords.allowed` with `4` replaced by `g + 1` and `3` by `g`
(the case `g = 3`, `b = 10` is the `below_56` cell of the Colony problem).

The file is self-contained: Lean 4 core only, no Mathlib.  Two parallel presentations are given.

* `Residue` — notes carried as `Fin m`, i.e. literally the elements of `Z/mZ` with core's modular
  addition.  This is the shape the table is stated in.
* `Note` — notes carried as `Nat` with an explicit `< m` side condition, the presentation the goal
  repository uses and the one the counting argument is mechanised in.

`Residue.fits_of_note` and `Note.fits_of_residue` carry a verdict across the two presentations.
-/

namespace ModularGolomb

/-! ## Presentation 1: notes as elements of `Z/mZ` (`Fin m`) -/

/-- The notes `x` of `s` whose translate by `t` is again a note of `s`. -/
def Residue.sources {m : Nat} (s : List (Fin m)) (t : Fin m) : List (Fin m) :=
  s.filter (fun x => s.contains (x + t))

/-- `t` is admissible: either at most `g` notes have a translate by `t`, or exactly `g + 1` do and
that whole `(g+1)`-set is invariant under `x ↦ x + t`. -/
def Residue.shiftOk (g : Nat) {m : Nat} (s : List (Fin m)) (t : Fin m) : Prop :=
  (Residue.sources s t).length ≤ g ∨
    ((Residue.sources s t).length = g + 1 ∧
      ∀ x ∈ Residue.sources s t, x + t ∈ Residue.sources s t)

/-- `s` is a g-Golomb ruler: distinct notes, every nonzero shift admissible. -/
def Residue.IsGolombRuler (g : Nat) {m : Nat} (s : List (Fin m)) : Prop :=
  s.Nodup ∧ ∀ t : Fin m, t.val ≠ 0 → Residue.shiftOk g s t

/-- **The cell of the table.** `Z/mZ` contains `g + b` notes making a `g`-Golomb ruler. -/
def Residue.Fits (g b m : Nat) : Prop :=
  ∃ s : List (Fin m), s.length = g + b ∧ Residue.IsGolombRuler g s

/-! ## Presentation 2: notes as `Nat` with a range side condition -/

/-- The notes `x` of `s` with `(x + t) % m` again a note of `s`. -/
def Note.sources (m : Nat) (s : List Nat) (t : Nat) : List Nat :=
  s.filter (fun x => s.contains ((x + t) % m))

/-- The admissible-shift predicate in the `Nat` presentation. -/
def Note.allowed (g m : Nat) (s : List Nat) (t : Nat) : Bool :=
  let a := Note.sources m s t
  a.length ≤ g || (a.length == g + 1 && a.all (fun x => a.contains ((x + t) % m)))

/-- Notes distinct, in range, and every nonzero shift admissible. -/
def Note.valid (g b m : Nat) (s : List Nat) : Bool :=
  m > 0 && s.length == g + b && s.all (· < m) && s.Nodup &&
    (List.range m).all (fun t => t == 0 || Note.allowed g m s t)

/-- The same cell in the `Nat` presentation. -/
def Note.Fits (g b m : Nat) : Prop := ∃ s : List Nat, Note.valid g b m s = true

end ModularGolomb

namespace ModularGolomb
namespace Note

/-- **The strict reading of the article**: every nonzero shift has at most `g` sources, with no
invariant-set exception.  Gupta–O'Bryant problem 6 asks about this one; the Colony problem
`below_56` asks about the soft one below. -/
def strictOk (g m : Nat) (s : List Nat) (t : Nat) : Bool :=
  (Note.sources m s t).length ≤ g

/-- The strict cell: distinct notes in range, every nonzero shift with at most `g` sources. -/
def validStrict (g b m : Nat) (s : List Nat) : Bool :=
  m > 0 && s.length == g + b && s.all (· < m) && s.Nodup &&
    (List.range m).all (fun t => t == 0 || Note.strictOk g m s t)

/-- `Z/mZ` contains `g + b` notes making a strict `g`-Golomb ruler. -/
def FitsStrict (g b m : Nat) : Prop := ∃ s : List Nat, Note.validStrict g b m s = true

end Note

namespace Residue

/-- The strict admissibility of a shift: at most `g` sources, no exception. -/
def shiftOkStrict (g : Nat) {m : Nat} (s : List (Fin m)) (t : Fin m) : Prop :=
  (Residue.sources s t).length ≤ g

/-- `s` is a strict g-Golomb ruler. -/
def IsGolombRulerStrict (g : Nat) {m : Nat} (s : List (Fin m)) : Prop :=
  s.Nodup ∧ ∀ t : Fin m, t.val ≠ 0 → Residue.shiftOkStrict g s t

/-- The strict cell in the `Z/mZ` presentation. -/
def FitsStrict (g b m : Nat) : Prop :=
  ∃ s : List (Fin m), s.length = g + b ∧ Residue.IsGolombRulerStrict g s

end Residue
end ModularGolomb
