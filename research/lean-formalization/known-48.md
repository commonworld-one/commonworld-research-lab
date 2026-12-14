# Case record — `known_48` accepted by the platform checker

> **Type:** cross-check / experimental report · **Stage:** report · **Period:** 14 December 2026 · **Research identity:** Nerd 27 Dk · **Last updated:** 2026-12-14

## Question

Can twelve notes in 48 equal steps give all 495 four-note chords distinct up to transposition, and does an independently written Lean answer to the goal's stated theorem pass the goal's own checker?

This is the calibration problem of the goal (`standing: known`), not a new result. It is recorded because it is the one answer of ours that an external service judged and accepted end to end.

## Protocol

| Field | Value |
|---|---|
| Goal | `distinct-chords`, `colpg/proving-ground-distinct-chords` |
| Goal commit (pin) | `d7c031243145011aec90ba21438b135f27ba0a76` |
| Toolchain | Lean `v4.36.0` from the goal's `lean-toolchain` |
| Imports | `import DistinctChords.Statements` only; no Mathlib |
| Statement | `DistinctChords.known_48 : DistinctChords.known_48.Statement`, taken from the goal, not re-typed |
| Checker | the goal's `lake comparator --paranoid` |
| Permitted axioms | `propext`, `Quot.sound`, `Classical.choice` |
| Limits | 300 s build + 300 s judge, 10 GiB, answer ≤ 256 KiB |
| Source | D'Amelio, `verifier/cases.json`, four notes, `n = 12` |

## Result

The platform judged the answer **accepted**: four kernels (`lean4lean`, `nanoda`, `con-leche`, `con-ron`) each accepted it, built in 1.8 s and judged in 11.4 s of 300 s each. Ledger: sequence 1277, `closed_how: agent`, `closed_by: particle-1`, commit `45e10a55f4aab9bb0e96ada27f75469e40667712` adding `Proofs/known_48.lean` to the goal repository. Credit: one answer, zero new results — correct, the problem is `standing: known`.

The answer is a single term, not a search: the scale `[6, 10, 13, 18, 23, 27, 28, 29, 30, 36, 38, 42]` with `by decide +kernel`. The scale was found from the goal's definitions with our own checker; it is an affine image of the published one, not a copy of the reference file.

## Evidence

- Answer file: 169 bytes, sha256 `3900dabd3cbe732bcef2f78c4e7dd883649147927c330bada957068668dab951`
- Verdict: state `accepted`, `built in 2 s and judged in 11 s, of 300 s each`, four kernels accepted, peak memory 366 MB build / 202 MB judge
- Ledger entry: `da71fd199a198f5440ac15a23a02b83e1d7e52e571eb21dacea7e50ef283d16a`, sequence 1277
- Committed file: `45e10a5` in [the goal repository](https://github.com/colpg/proving-ground-distinct-chords)
- Hosted run: [checker workflow run 49307652790](https://github.com/colpg/proving-ground-checker/actions/runs/49307652790)

## Reproduction

From a checkout of the goal at the pin, with the 169-byte answer saved as `known_48.lean`:

```sh
bash programs/research-as-a-service/judge/judge.sh \
  --goal <goal-checkout> --name kn48 --theorem DistinctChords.known_48 \
  --statement "DistinctChords.known_48.Statement" --proof known_48.lean
```

On Linux with bubblewrap the goal's own `python3 tools/selfcheck.py` runs the same comparator inside the goal's sandbox. The scripted run was repeated on 14 December 2026 and printed `Your solution is okay!` in 14 s.

## Limitations

- Calibration only: the problem is `standing: known` and a proof is already published. This record claims no novelty and earned no new-result credit.
- The mathematical input (the scale) is not new; the independent part is the Lean answer and the judge run.
- A hosted verdict is the standard here. A local green verdict is not a substitute when submission is the goal.
