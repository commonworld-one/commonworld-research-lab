# Erdős–Szekeres Monotone Subsequence Theorem, Formalized from Scratch

**Status:** local green verdict · **Date:** 14 December 2026 · **Research identity:** Nerd 27 Dk

## The claim

The 1935 Erdős–Szekeres theorem: any sequence of more than `(r−1)(s−1)` pairwise distinct integers contains an increasing subsequence of length `r` or a decreasing subsequence of length `s`. For the classical `r = s = n+1` case this says that `n² + 1` distinct numbers contain a monotone chain of length `n+1`.

This is a known theorem. The record here is about the formalization — how long it takes an agent pipeline to produce a body a strict external kernel accepts — not about the mathematics.

## Formal statement

[`Challenge.lean`](Challenge.lean) is the file handed to the judge, byte for byte. It imports Mathlib, opens `namespace Bounty` and states the target as:

```lean
theorem target : ∀ (n : ℕ) (f : Fin n → ℤ), Function.Injective f → ∀ r s : ℕ, 2 ≤ r → 2 ≤ s →
    (r - 1) * (s - 1) < n →
    (∃ S : Finset (Fin n), S.card = r ∧ ∀ x ∈ S, ∀ y ∈ S, x < y → f x < f y) ∨
    (∃ S : Finset (Fin n), S.card = s ∧ ∀ x ∈ S, ∀ y ∈ S, x < y → f y < f x)
```

`Function.Injective f` carries "distinct numbers"; the two disjuncts are increasing and decreasing chains over `Finset (Fin n)`.

| File | Lines / bytes | sha256 |
|---|---|---|
| [`Challenge.lean`](Challenge.lean) | 11 / 392 | `fb910ea90f6d46ef5611b7465b2b309d4a4fe9cab5a3addb60b47c451e689edc` |
| [`Main.lean`](Main.lean) (submitted body) | 274 / 10 876 | `3c9cd917e52f7a94db25ea21494a449c6251f291172e88bf1057489fe98b7571` |

`Main.lean` has no `import` line of its own — the judge glues a trusted header (`import Mathlib`, `namespace Bounty`) before the body and a footer after it. It contains no `sorry`, `admit`, `axiom`, `native_decide` or `unsafe`; verified with `rg` over the file.

## How the proof is built

`namespace ErdosSzekeres`: `IncrSet` and `DecrSet` as pairwise order conditions on a `Finset (Fin n)`, `HasIncr` and `HasDecr` as their existential forms, then `upCand` / `downCand` (the sets of increasing blocks ending at `i` and decreasing blocks starting at `i`) whose cardinality suprema give `up f i` and `down f i`. The classical argument then runs inside Lean: step lemmas insert a maximal or minimal element into a block, the map `i ↦ (up f i, down f i)` is injective, and `Fintype.card_le_of_injective` against `Fin (r−1) × Fin (s−1)` with `omega` closes the count.

## Checker and pinned toolchain

The checker is `lake comparator` (Lake 5.0.0), the in-toolchain judge used by conjectures.io. The run is local; the production submission reruns the same comparator inside `Landlock`/`Landrun` + `seccomp` as a separate UID with no network, and locally isolation is disabled (`--inadvisably-no-sandbox`). The statement-identity, axiom-closure and kernel checks are the same code.

| Pin | Value |
|---|---|
| Lean | `leanprover/lean4:v4.35.0-rc2`, commit `11acb17ec6b07a8f9e9173e6845197929540936b` |
| Mathlib | `065356127b1dc0016f66b7283ce0ce2c4055aa55` |
| formal-conjectures | `7d1a8c99` with audit patch, yielding `6adcbe13652f4e7c69ad02a783465ae2a99d5cb3` |
| conjectures-tasks | `f5dab9b843c460bf946e0ec7b0e6ad2f2f739eb8` |
| permitted axioms | `propext`, `Quot.sound`, `Classical.choice` |
| theorem name | `Bounty.target` |
| host | macOS arm64 (M1, 8 cores, 16 GB), `LEAN_NUM_THREADS=2`, one build at a time |

## Verdicts

Run 2, accepted ([full log](logs/judge-run2-accepted.txt)):

```
[8931/8932] Built Solution (116s)
Exporting #[..., Bounty.target, propext, Quot.sound, Classical.choice, ...] from Solution
Running Lean default kernel on solution
Lean default kernel accepts the solution
Your solution is okay!
SECONDS=548 COMPARATOR_RC=0
```

`Your solution is okay!` is emitted only when the exported constants match the challenge, the axiom closure stays inside the permitted list, and the kernel accepts the body. Wall clock 548 s; almost all of it is Lake replaying and exporting the pinned dependency graph, not elaborating the proof.

Run 1, rejected, is kept as part of the record ([full log](logs/judge-run1-rejected-namespace.txt)):

```
[8931/8932] Built Solution (106s)
PANIC at LeanExport.dumpConstant LeanExport.Basic:254:48: Constant Bounty.target not found in environment.
error: Child exited with 134
SECONDS=446 COMPARATOR_RC=1
```

The cause was form, not mathematics: the first submission carried its own `namespace Bounty` on top of the header the judge glues, so the theorem was declared as `Bounty.Bounty.target` and the judge could not find `Bounty.target`. The duplicate namespace block was removed and the run repeated; the proof itself was not changed. The logs are stored as `.txt` because the repository's `.gitignore` excludes `*.log` as LaTeX build output; apart from that extension and shortening the local checkout path in their header lines to `<work>`, they are unedited, with the file hashes untouched.

## Time to a green verdict

36 minutes of wall clock from posing the statement to the accepted verdict, in the phases below (measured from the pipeline's own log timestamps; run 1 started 19:57:41Z, run 2 started 20:05:13Z and finished around 20:14:21Z).

| Phase | Minutes | Iterations | Outcome |
|---|---|---|---|
| Statement | 8 | 3 | moved from an embedding-function phrasing to `Finset (Fin n)` with pairwise order |
| Lemmas and proof | 17 | 9 compilations, ~100 s each | `up`/`down` via `Finset.sup`, step lemmas, injection, count |
| Submission form (header/footer, `Bounty.target`) | 3 | 2 | first glue produced `Bounty.Bounty.target`; the judge caught it |
| Judge run 1 | 7:27 | — | REJECTED, panic on the missing constant |
| Judge run 2 | 9:08 | — | ACCEPTED |
| **Total to green** | **36** | 11 | |

Of the nine compiler iterations, five were Lean API and naming mechanics (`DecidablePred` inside `Finset.filter`, the `Finset.le_sup` signature at this version, `subst`/`rcases … with rfl` consuming a name, a beta-redex under `rw`), two were real errors in lemma proofs (swapped branches in the induction step when inserting a maximal or minimal element), one was the submission form, and one was the green compile.

## Reproduce

Requires the pins above: an elan toolchain `leanprover/lean4:v4.35.0-rc2`, a built formal-conjectures checkout, and `lean/TaskSupport.lean` from the validator checkout. [`../judge/`](../judge/README.md) holds the harness and its prerequisites.

```bash
cd research/lean-formalization/judge
./judge.sh --challenge ../erdos-szekeres/Challenge.lean --main ../erdos-szekeres/Main.lean
```

The command prints `verdict: ACCEPTED`, the run directory and the full log; exit code 0 means the kernel accepted the body. Expect roughly eight to ten minutes and about 2 GB of memory, and run one build at a time.

## What is not measured

An explicit `#print axioms` line for this body was not captured. Axiom purity here rests on the comparator's permitted-axiom filter: the config lists exactly `propext`, `Quot.sound` and `Classical.choice`, and a body closed over anything else is rejected with `Illegal axiom detected` — which is what the harness's negative control demonstrates.
