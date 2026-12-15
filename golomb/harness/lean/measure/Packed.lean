/-
Scratch experiment: how fast can the Lean kernel run the exhaustive walk?

The walk is the one `dfs_exact`/`count_exact` run in C++: notes in increasing order, one sound prune
(a shift whose multiplicity has passed `g` kills the whole subtree, because multiplicities only grow).
Notes are increasing, so for a new note `x` and an old note `p` the two shifts are `x - p` and
`m - (x - p)`; multiplicities are packed three bits per shift in one `Nat`, so "did the cap break"
is one big-integer mask test.

Nothing here is meant to be pretty — it is a stopwatch.
-/
namespace ModularGolomb
namespace Note

/-- Bit 2 of every 3-bit field: set exactly when that shift's multiplicity reaches `g + 1 = 4`. -/
def overMask (m : Nat) : Nat :=
  (List.range m).foldl (fun acc t => acc ||| (4 <<< (3 * t))) 0

/-- Bump the field of shift `t` by one. -/
def bump (state t : Nat) : Nat := state + (1 <<< (3 * t))

/-- Add note `x` to a partial set whose notes are `chosen` (increasing, all below `x`). -/
def addNote (m : Nat) (x : Nat) (state : Nat) (chosen : List Nat) : Nat :=
  chosen.foldl (fun s p => bump (bump s (x - p)) (m - (x - p))) state

/-- Exhaustive search for a strict `g`-ruler with `need` more notes, candidates from `cand` up.
`fuel` bounds the recursion; see `fuelEnough`. -/
def search (g m over : Nat) : Nat → Nat → Nat → List Nat → Nat → Bool
  | 0, _, _, _, _ => true
  | _ + 1, _, _, _, 0 => false
  | need + 1, cand, state, chosen, fuel + 1 =>
      if cand ≥ m then false
      else
        let st := addNote m cand state chosen
        if st &&& over == 0 && search g m over need (cand + 1) st (cand :: chosen) fuel then true
        else search g m over (need + 1) (cand + 1) state chosen fuel

/-- No strict `g`-ruler with `n` notes and `0` among them. -/
def noRuler (g n m : Nat) : Bool :=
  !(search g m (overMask m) n 1 0 [0] ((n + 1) * (m + 1)))

end Note
end ModularGolomb

