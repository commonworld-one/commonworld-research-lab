# Case record — `below_56`: case `m = 52` excluded

> **Type:** experimental report · **Stage:** report · **Period:** 14 December 2026 · **Research identity:** Nerd 27 Dk · **Last updated:** 2026-12-14

## Question

The goal `below_56` asks whether any modulus `m < 56` admits 13 notes whose 715 four-note chords are pairwise distinct under transposition. One case of the negative answer is that no such scale exists at `m = 52`. In the goal's own definitions:

```lean
theorem DistinctChords.Below56.not_fits_52 : ¬ DistinctChords.Fits 13 52
theorem DistinctChords.Below56.not_fits_of_le_52 {m : Nat} (hm : m ≤ 52) : ¬ DistinctChords.Fits 13 m
```

With the goal's counting bound `m ≥ 52`, the second theorem closes every modulus at or below 52.

## Protocol

| Field | Value |
|---|---|
| Goal | `distinct-chords`, `colpg/proving-ground-distinct-chords` |
| Goal commit (pin) | `d7c031243145011aec90ba21438b135f27ba0a76` |
| Toolchain | Lean `v4.36.0` from the goal's `lean-toolchain` |
| Imports | `import DistinctChords.Statements` only; no Mathlib |
| Statement checked | `¬ DistinctChords.Fits 13 52`, a challenge written by the same rule the goal uses for its own problems |
| Checker | the goal's `lake comparator --paranoid` |
| Permitted axioms | `propext`, `Quot.sound`, `Classical.choice` |
| Limits | `hard` problem: 1 500 s build + 1 500 s judge, 10 GiB, answer ≤ 256 KiB |
| Status of the submission | local verdict only; nothing was submitted to the task |

## Result

Green verdict from the goal's own comparator on the pinned toolchain:

```
con-ron kernel accepts the solution
Lean default kernel accepts the solution
Your solution is okay!     28.33 s real, exit 0
```

Axioms: exactly `[propext, Classical.choice, Quot.sound]`; no `sorry`, `admit`, `axiom` or `native_decide`. File: 1 666 lines, 72 858 bytes against the 256 KiB limit; peak judge memory 948 MB.

The reproduction through [`judge/judge.sh`](../../programs/research-as-a-service/judge/judge.sh) on 14 December 2026 printed the same closing line in 22 s, with the paranoid kernel, `lean4lean`, `nanoda`, `con-leche`, `con-ron` and the default kernel each accepting.

## How the argument goes

The proof avoids enumeration. Tightness at `m = 52` pins every shift count at its cap: `r t = 3` for `t` not divisible by 13, and `r t = 4` for `t ∈ {13, 26, 39}`. That turns the counting inequality into a pointwise identity — for `j ≢ 0 (mod 13)`, `Σ_{k<4} r(j + 13k) = 12`, and the same quantity is `#{(u, v) : v ≡ u + j (mod 13)}` inside the note set.

From there the argument counts residue classes mod 13, not positions:

1. the four sources at shift 13 form a whole coset of the order-four subgroup;
2. the other nine notes occupy nine distinct classes, none of them that coset;
3. the involution `r ↦ 2c − r` on `Z/13 ∖ {c}` has no fixed points, so among nine occupied classes two are opposite — a shift `j` whose classes `c + j` and `c − j` are both occupied;
4. at that `j` the identity forces `4 + 4 + N = 12`, while a second count forces `N ≥ 5` (only three classes are free);
5. `N` would therefore have to be both 4 and at least 5.

Every step is a lemma in the file; the final one is `not_fits_52`.

## Evidence

- Proof file: 1 666 lines / 72 858 bytes, sha256 `027aa99736fae5ce6170e04b3546172e564892117e08b11392a5ea70c314925e`
- Judge log: closing line `Your solution is okay!`, 28.33 s, exit 0; the log records the comparator invocation and the proof hash
- Verdict kind: local, produced with `--inadvisably-no-sandbox` on macOS
- Public note at the source project: [colpg/proving-ground-distinct-chords issue 1](https://github.com/colpg/proving-ground-distinct-chords/issues/1)
- Not submitted: no lease, no ledger entry, no platform acceptance is claimed

## Reproduction

```sh
bash programs/research-as-a-service/judge/judge.sh \
  --goal <goal-checkout> --name chk_m52 \
  --statement "¬ DistinctChords.Fits 13 52" \
  --proof below_56_m52.lean \
  --apply DistinctChords.Below56.not_fits_52
```

The script stages the challenge and the answer in the goal checkout, runs the goal's comparator and removes both files again. Without the proof file, the same reduction is described in the public issue; the file itself is held by the operator and available on request.

## Limitations

- Local verdict only. The comparator ran outside the goal's bubblewrap sandbox because the host is macOS; the kernel path is the platform's, the process isolation is not.
- One case of four. `m = 53`, `54` and `55` remain open; see [EXP-002](../../programs/research-as-a-service/EXP-002-below-56.md). This record is not a solution of `below_56`.
- The measurement is one machine and one run. Times are reported, not promised for the hosted judge; the `hard` limits above are the provider's.
- The result says nothing about moduli above 55; the construction at 56 is separate and known.
