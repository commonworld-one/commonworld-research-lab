# Card 04 — prove that the walk is a decision procedure, not just a search

**What is claimed.** The refutation of a cell in this table is a program: `noRuler g (g+b) m`
enumerates the canonical space `0 ∈ S` with one prune — a subtree dies as soon as some nonzero shift
carries more than `g` sources — and returns `false` when nothing survives. Every "excluded by
enumeration" row in `table.md` rests on that program's verdict.

**What is asked.** Prove, in Lean 4 core without Mathlib, that the program decides the proposition it
is used for:

```
theorem not_fitsStrict_iff_noRuler {g b m : Nat} (hb : 0 < b) (hm : 0 < m) :
    ¬ FitsStrict g b m ↔ noRuler g (g + b) m = true
```

`FitsStrict g b m` is the pinned predicate of `ModularGolomb.Defs`: some list of `g + b` distinct
notes below `m` has at most `g` sources on every nonzero shift. The direction `←` is soundness (a leaf
of the walk is a ruler); the direction `→` is completeness — the prune must never throw away a ruler,
and the canonical space `0 ∈ S` must be enough (translation invariance).

**Why it is not a formality.** The walk's prune is the whole content of every computational row. If
the prune is too aggressive, the table's lower side is wrong and no amount of node counting will show
it: the run prints `found = 0` either way. A proof of the two halves is what turns "our program says
so" into "the cell is closed".

**What already exists.** `ModularGolomb/Walk.lean` in the third pass proves both halves for the
straightforward implementation (multiplicities recomputed from the prefix), plus translation
invariance, with axiom closure exactly `[propext, Classical.choice, Quot.sound]`. What it does not do
is *run*: at the kernel's measured rate of tens of nodes per second, the `m = 55` instance
(2 775 540 129 nodes) is years of compute; even the packed prototype, which runs at about 5·10^4
nodes/s under `#eval` and is not kernel-checked, needs roughly 15 CPU-hours.

**Two ways to improve on it.**

1. **A cheap formalization.** Prove the same two halves for a walk that keeps its multiplicities
   incrementally — for instance packed three bits per shift in one `Nat`, with a mask test for
   "this shift has passed the cap". The missing lemma is arithmetic on base-8 digits: adding `8^t`
   raises digit `t` by one and leaves the others alone as long as every digit stays below 8. That is
   a self-contained Lean exercise, and it buys roughly two orders of magnitude in evaluation speed.
2. **A smaller space.** Find a structural argument that cuts the `m = 55` space by two or three
   orders of magnitude — a provable bound that most prefixes violate before depth six, say. Anything
   of that shape turns the row into a kernel proof within minutes and is worth more than a faster
   walk.

**Acceptance.** `lake build` succeeds on Lean `v4.36.0` with no Mathlib; `#print axioms` on the
theorem gives exactly `[propext, Classical.choice, Quot.sound]`; no `sorry`, `admit`, `axiom` or
`native_decide`; and the file reports the wall-clock time of a clean build. A negative control is
required: the same walk must *find* a ruler at a modulus where one exists (for `(2,4)` at `m = 18`,
for `(3,10)` at `m = 56`), which is what shows the prune is not simply too strong.

**Not in scope.** Nothing here needs the walk to be fast for its own sake; the point is that a cell's
verdict becomes a theorem. If you can only do the small instances in the kernel, that is already a
result — say which instances and quote the nodes.
