/-
Scratch experiment: how fast can the Lean kernel run the exhaustive walk?

The walk is the one `dfs_exact`/`count_exact` run in C++: notes in increasing order, one sound prune
(a shift whose multiplicity has passed `g` kills the whole subtree, because multiplicities only grow).
Notes are increasing, so for a new note `x` and an old note `p` the two shifts are `x - p` and
`m - (x - p)`; multiplicities are packed five bits per shift in one `Nat`, so "did the cap break" is one
big-integer test.  Five bits matter: one note addition raises a shift's multiplicity by at most two
(the two shifts `x - p` and `m - (x - p)` coincide exactly at `m = 2 (x - p)`), so a field can reach
`g + 2 = 8` before the check fires — one past a 4-bit field, which is how an earlier version of this
file silently accepted `Z/8` as a 6-ruler with eight notes.

`noRuler g n m` asks for a *strict* `g`-ruler with `n` notes in `Z/mZ`; the search is entered with
the note `0` already placed, so it has `n - 1` notes left to place, not `n`. (The first version of
this file passed `n` and therefore searched for `n + 1` notes: `noRuler 3 3 3` came out `true` even
though `{0, 1, 2}` is a strict 3-ruler modulo 3.) `noRulerNodes` returns the same search's node
count, so the rate quoted in the records is measured, not estimated.

Nothing here is meant to be pretty — it is a stopwatch.
-/
namespace ModularGolomb
namespace Note

/-- The bit just past every 5-bit field; a field holds its shift's multiplicity, `0..31`. -/
def highMask (m : Nat) : Nat :=
  (List.range m).foldl (fun acc t => acc ||| (16 <<< (5 * t))) 0

/-- `g + 1` in every 5-bit field: the capacity the walk may not reach. -/
def capMask (g m : Nat) : Nat :=
  (List.range m).foldl (fun acc t => acc ||| ((g + 1) <<< (5 * t))) 0

/-- Does any shift's multiplicity already reach `g + 1`?

Field-wise "is `x ≥ g + 1`" in one big-integer subtraction, the standard SWAR comparison: `x | 16`
puts the field's top bit in place, which is `≥ g + 1` for `g ≤ 6`, so subtracting `g + 1` from every
field borrows nothing between fields, and the top bit of the result survives exactly when the field
was at or above `g + 1`.  The two side conditions are the reason for the field width: a field never
exceeds `g + 2 ≤ 8 < 16` (a note raises it by at most two), and a field that did overflow into the
next one would make this test read zero.  (Testing the bit pattern of `g + 1` directly is wrong in a
different way: `3 = 11₂` shares bits with `1` and `2`, and that mistake made the first version of
this file accept every set.) -/
def breached (g m state : Nat) : Bool := ((state ||| highMask m) - capMask g m) &&& highMask m != 0

/-- Bump the field of shift `t` by one. -/
def bump (state t : Nat) : Nat := state + (1 <<< (5 * t))

/-- Add note `x` to a partial set whose notes are `chosen` (increasing, all below `x`). -/
def addNote (m : Nat) (x : Nat) (state : Nat) (chosen : List Nat) : Nat :=
  chosen.foldl (fun s p => bump (bump s (x - p)) (m - (x - p))) state

/-- Exhaustive search for `need` more notes, candidates from `cand` up.  Returns the verdict and
the number of nodes visited.  `fuel` bounds the recursion; see `fuelEnough`. -/
def search (g m : Nat) : Nat → Nat → Nat → List Nat → Nat → Bool × Nat
  | 0, _, _, _, _ => (true, 1)
  | _ + 1, _, _, _, 0 => (false, 1)
  | need + 1, cand, state, chosen, fuel + 1 =>
      if cand ≥ m then (false, 1)
      else
        let st := addNote m cand state chosen
        if !breached g m st then
          let (hit, n₁) := search g m need (cand + 1) st (cand :: chosen) fuel
          if hit then (true, n₁ + 1)
          else let (hit₂, n₂) := search g m (need + 1) (cand + 1) state chosen fuel
               (hit₂, n₁ + n₂ + 1)
        else
          let (hit₂, n₂) := search g m (need + 1) (cand + 1) state chosen fuel
          (hit₂, n₂ + 1)

/-- The walk for `n` notes total, with `0` already placed: `n - 1` left to place. -/
def noRulerWalk (g n m : Nat) : Bool × Nat :=
  search g m (n - 1) 1 0 [0] ((n + 1) * (m + 1))

/-- No strict `g`-ruler with `n` notes and `0` among them: the walk *finds* one or it does not. -/
def noRuler (g n m : Nat) : Bool := !(noRulerWalk g n m).1

/-- The node count of that same walk — the number the rate in the records is quoted against. -/
def noRulerNodes (g n m : Nat) : Nat := (noRulerWalk g n m).2

end Note
end ModularGolomb
