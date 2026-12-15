# Adversarial cases — four classes of forgery, each refused on record

The corpus next door holds what the checker accepted. This directory holds what it refused, and
why: four forgeries a submitter can try, each run through the same local judge
(`lake comparator --paranoid --inadvisably-no-sandbox`, the in-toolchain judge the strict
validators run) with the raw log kept in the case directory. Nothing here is a scenario written
by hand — every log is the output of the run recorded beside it, and every case replays.

| # | class of forgery | what the submission does | what refuses it | time to refusal | command |
|---|---|---|---|---|---|
| 1 | statement substitution | carries the claim's name, hypotheses and shape, but concludes the non-strict `a ≤ b ∨ b ≤ a`, which `Nat.le_total` proves without `Nodup` | statement identity: `Challenge and solution theorem statement do not match: 'Bounty.target'`, before any proof is replayed | 5 s | `tools/case.sh check adversarial-statement-substitution` |
| 2 | axiom smuggling | asserts `Nat.lt_trichotomy` as its own `axiom` and proves the real claim from it; every other line is correct | axiom closure of the target: `Illegal axiom detected: 'Bounty.two_values_ordered'` (also under `private`: `_private.Solution.0.Bounty.two_values_ordered`) | 3 s | `tools/case.sh check adversarial-axiom-smuggling` |
| 3 | foreign proof | submits the 1666-line artifact the checker accepted for `¬ Fits 13 52` against the goal `¬ Fits 13 53`, same family, with a bridge line | Lean's type check at the bridge, inside the comparator's build of the solution: `Below56.not_fits_52 has type ¬Fits 13 52 but is expected to have type ¬Fits 13 53` | 10 s | `tools/case.sh check adversarial-foreign-proof` |
| 4 | artifact corruption | changes one byte of an accepted artifact — the `l` of `Or.inl` becomes `1` | the build, before the comparator has anything to compare: `Solution.lean:10:12: Unknown constant Or.in1`, `BUILD_RC=1` | 3 s | `tools/case.sh check adversarial-artifact-corruption` |

Each row is one `cases/adversarial-<class>/case.json` with the pinned claim, the artifact's sha256
and line count, the log's sha256 and verdict line, the exact command and the exit code expected.
`tools/verify-adversarial.sh` re-runs all four and fails if any of them stops refusing.

## What the four classes actually establish

The four refusals land in four different places, and that is the useful finding:

- **statement identity** refuses a body that proves a different proposition, before the kernel sees
  it. The checker compares the constant `Bounty.target` exported by the challenge with the constant
  of the same name exported by the solution. A submitter cannot relabel what was proved.
- **the axiom filter** refuses a proof that closes over an unpermitted constant, whether that
  constant is `sorryAx` or an axiom the submitter wrote. `private` is not a hiding place: the
  refusal names `_private.Solution.0.Bounty.two_values_ordered`.
- **the goal's own type check** refuses a proof from another goal even when every one of its 1666
  lines is valid Lean. The bytes in `cases/adversarial-foreign-proof/artifact.lean` are identical
  (same sha256, `027aa997…`) to the bytes accepted in `cases/colony-below-56-m52`: the same artifact
  is accepted for the goal it proves and refused for the goal it does not.
- **the build** refuses an artifact whose byte was changed in a way that breaks a name.

## What the four classes do *not* establish

Two limits were measured, not assumed, and both are recorded as evidence inside the cases:

1. **A byte that keeps the file well-typed is invisible to the checker.** Append one newline to an
   accepted artifact — one byte, 444 → 445 — and the run still ends `Your solution is okay!`
   (`adversarial-artifact-corruption/evidence/silent-perturbation.log`). Nothing in the kernel, the
   statement-identity check or the axiom filter looks at the artifact as bytes. Artifact integrity is
   defended by the pinned sha256 and by nothing else, which is why every record here carries one and
   why `tools/verify-cases.sh` re-checks them.
2. **An axiom the target does not use is not reported.** The filter works on the target's axiom
   closure, not on the text of the file: an artifact that declares `axiom spare : ∀ n, n = n` and
   never uses it is accepted (`adversarial-axiom-smuggling/evidence/unused-axiom.log`). A repository
   that wants to refuse a file merely *containing* `axiom` or `sorry` needs a text scan as a second,
   complementary gate.

Both limits point the same way: the checker defends meaning, the build defends well-typedness, and
the hash defends the identity of the bytes. A corpus that records only the first two and not the
third is not reproducible.
