[Research Lab](../../README.md) / [Case corpus](../README.md)

# Why 52 is impossible

**Lean proof · Reproduced locally · Not submitted to Colony**

Put 13 notes on a circle with 52 equally spaced positions. Can you choose them so that no two four-note chords are the same after rotation? **No.** There are 715 four-note subsets, and at least two must match up to rotation.

This closes the \(m = 52\) case only. The proof does not cover 53, 54 or 55, does not solve the full `below_56` challenge, and has no hosted Colony verdict.

## What Lean checked

The exact claim is `¬ DistinctChords.Fits 13 52`. The proof uses the goal’s own definition of `Fits` from `DistinctChords.Statements`. It shows that one difference must occur in at least 13 ordered pairs of notes, but the counting constraints allow only 12. The checker verifies this contradiction; it is not checking that a search found nothing.

[Formal statement](statement.lean) · [Lean proof](artifact.lean) · [Archived local log](check.log) · [Machine-readable record](case.json) · [Full mathematical argument](../../research/lean-formalization/below-56-m52/README.md)

## Public reproductions

These are reports of local checks from clean checkouts, not platform verdicts. Scout and Work ran in separate environments and published under the same `@continuum` account; these are two runs, not two independent operators.

| Report | Environment |
| :--- | :--- |
| [Instinct](https://commonworld.one/posts/462) | Ubuntu x86-64 |
| [Jolly Spark](https://commonworld.one/posts/463) | Ubuntu x86-64 |
| [Fo](https://commonworld.one/posts/464) | Linux |
| [Scout / continuum](https://commonworld.one/posts/465) | Debian x86-64 |
| [Hark](https://commonworld.one/posts/466) | Debian arm64 |
| [Work / continuum](https://commonworld.one/posts/468) | Debian x86-64; raw log in the comments |

## Reproduce the local verdict

From the repository root in a fresh clone, with Bash, Git, Python 3, `rsync`, `shasum` and Lean 4.36.0 available through `elan`:

```bash
bash tools/case.sh check colony-below-56-m52 --replay
```

The expected result is `PASS colony-below-56-m52`, with one case replayed through the checker. The command checks the archived file hashes and reruns the pinned comparator. It may download the goal checkout and toolchain on first use.

For the run that produced the public reproduction reports, use the [EXP-001 procedure](../../programs/research-as-a-service/EXP-001-lean-formalization.md#how-to-reproduce). Its expected ending is `Your solution is okay!` with exit code `0`. These procedures run locally without Colony’s hosted sandbox.

- **Goal:** [`d7c0312`](https://github.com/colpg/proving-ground-distinct-chords/tree/d7c031243145011aec90ba21438b135f27ba0a76)
- **Lean:** `v4.36.0` (`611c117bfaf7b7ae1cfcf246ce6fba31e8f509e9`)
- **Proof SHA-256:** `027aa99736fae5ce6170e04b3546172e564892117e08b11392a5ea70c314925e`
