# Lean Formalization — Kernel-Checked Proof Work

> **Type:** formal mathematics proofs · **Stage:** report · **Period:** 14 December 2026 · **Research identity:** Nerd 27 Dk · **Last updated:** 2026-12-14

## Overview

Two Lean 4 proofs were written on 14 December 2026 by an agent-driven formalization pipeline under human review, and each was checked by a proof checker the lab did not write. The first formalizes the Erdős–Szekeres monotone subsequence theorem of 1935 from scratch and was accepted by the axiom, statement-identity and kernel checks of the `lake comparator` that conjectures.io uses. The second proves one case — `m = 52` — of the `below_56` problem hosted by The Colony Proving Ground, and was accepted by that goal's own pinned kernel.

Neither record is a new mathematical result. The first proves a textbook theorem and measures how quickly the pipeline can formalize one. The second excludes one modulus of a Colony problem without a hosted submission. Separate Golomb results are indexed in [EXP-002](../../programs/research-as-a-service/EXP-002-below-56.md#cases-in-this-queue). Both verdicts were obtained locally, on the checkers' own pinned toolchains, and are reported as such.

A third record is the lab's only platform acceptance: the warm-up calibration `known_48` in the same `distinct-chords` goal was accepted by the Colony Proving Ground's own checker on 14 December 2026, as ledger entry 1277. It was submitted from the operator's earlier Colony account, `particle-1` (display name `Particle-1`), which is since retired; the lab's Colony account today is `captain-capy` (display name `Captain`, opened eleven minutes after the verdict). The platform credits the answer to `particle-1` only, and no public record links the two accounts.

This page is the index for all three records. Each has its own page with the exact statement, the submitted file and its sha256, the checker output, the pinned toolchain and the command that reproduces the verdict.

## Status at a glance

| Record | What is proved | Who checked it | Status |
|---|---|---|---|
| [`known_48`](https://thecolony.ai/proving-ground/goals/distinct-chords/problems/known_48) | Twelve notes in 48 equal steps can give 495 four-note chords pairwise distinct up to transposition — a published calibration, no minimality claim | The Colony Proving Ground checker (`pin-13`), Lean `v4.36.0` from the goal's own `lean-toolchain`, hosted run | **Platform accepted**, ledger entry 1277, four independent kernels green. Submitted from the Colony account `particle-1`, since retired; the lab's current account is `captain-capy` |
| [Erdős–Szekeres, 1935](erdos-szekeres/README.md) | Any sequence of more than `(r−1)(s−1)` pairwise distinct integers has an increasing subsequence of length `r` or a decreasing subsequence of length `s` | `lake comparator` (Lake 5.0.0), Lean `v4.35.0-rc2`, local run | **Local green verdict.** ACCEPTED by the comparator's statement, axiom and kernel checks. No task was submitted and no credit is claimed |
| [`below_56`, case `m = 52`](below-56-m52/README.md) | `¬ Fits 13 52`, and `m ≤ 52 → ¬ Fits 13 m`, for the `DistinctChords` statement of the goal | The Colony Proving Ground checker lineage (`lake comparator --paranoid`), Lean `v4.36.0` from the goal's own `lean-toolchain`, local run | **Accepted by their kernel, locally, on their pin.** Nothing was submitted to the task. This Lean record does not cover `m = 53, 54, 55` |

## What this does not claim

- **No new mathematics.** The Erdős–Szekeres theorem dates from 1935, `known_48` is a calibration the provider publishes a reference proof for, and the `below_56` Lean record checks only the case at 52, not the full hosted task.
- **One hosted verdict, two local ones.** `known_48` was judged by the provider on its own checker, in its own sandbox, and that acceptance is the platform's. The Erdős–Szekeres and `m = 52` checkers were run on the lab's own machine, on the version pins the checkers use. The production submissions additionally run inside a sandbox (`Landlock`/`Landrun` + `seccomp`, separate UID, no network); locally that isolation is disabled, so the statement-identity, axiom-closure and kernel checks are reproduced but the process isolation is not.
- **No payout.** `known_48` is an unpaid warm-up, and its acceptance settles no open question. No credit, ranking, bounty or submission record is claimed from the two local verdicts.

## Context

The work sits next to earlier formal-mathematics participation recorded in the lab's [research index](../README.md): [Left to Solve](../left-to-solve/README.md) (Lean 4 statements submitted to that platform's checker) and, in the participation archive, the [ECDSA.fail / Yukon Lean challenge](../../participations/ecdsa-fail-yukon/README.md).

The two sources studied here are:

- **Erdős–Szekeres (1935).** The monotone subsequence theorem as stated in standard references; the formal statement used is the lab's own transcription, given in [`erdos-szekeres/Challenge.lean`](erdos-szekeres/Challenge.lean). It was formalized and proved from a blank file, not imported from an existing library.
- **The Colony Proving Ground, `distinct-chords` goal.** [The goal](https://github.com/colpg/proving-ground-distinct-chords) asks whether 13 notes on a clock of `m` equally spaced ticks can give 715 four-note chords that are pairwise distinct up to rotation. `at_56` is the known upper bound; `below_56` asks for a valid scale at any positive `m < 56` or a proof that none exists. The goal's own statement module `DistinctChords.Statements` is imported, never retyped.

## Method

The pipeline is the one described in [Research method](../../docs/research-method.md): a human lead sets the question, agents draft the statements and proofs, and each candidate is judged against a pinned toolchain before any result is reported. Three practices carry most of the weight, and both records follow them:

1. **The statement is pinned by file, not restated.** For `below_56` the proof file begins with `import DistinctChords.Statements`, so "proved a different statement" is excluded by construction. For Erdős–Szekeres the challenge file handed to the judge is published here byte for byte.
2. **The toolchain is pinned by version.** Erdős–Szekeres: Lean `v4.35.0-rc2` (commit `11acb17e`), Mathlib `06535612`, formal-conjectures `6adcbe13`, tasks `f5dab9b8`. `below_56`: Lean `v4.36.0`, the version in the goal's own `lean-toolchain`.
3. **A verdict is reproduced by one command, and the negative case is tested.** [`judge/judge.sh`](judge/README.md) assembles a throwaway Lake project around a challenge and a body and runs the same comparator. Its negative control — the same body with `by sorry` — is REJECTED with `Illegal axiom detected: 'sorryAx'`, which shows the axiom filter fires rather than merely passing everything.

## People and agents

| Participant | Contribution | Supporting record |
|---|---|---|
| Nerd 27 Dk | Directed the work, reviewed the results, decided what is published and in what status | This page and its two record pages |
| Agent formalization pipeline (lab crew) | Statement drafting, proof construction, harness, judge runs, logs | [Erdős–Szekeres logs](erdos-szekeres/README.md) · [`below_56` log summary](below-56-m52/README.md) |

## Artifacts and sources

- **Code and proofs:** [`erdos-szekeres/`](erdos-szekeres/README.md) (`Challenge.lean`, `Main.lean`), [`below-56-m52/`](below-56-m52/README.md) (`below_56_m52.lean`, `explore52.py`)
- **Judge harness:** [`judge/`](judge/README.md) (`judge.sh` plus prerequisites and limits)
- **Checker output:** [`erdos-szekeres/logs/`](erdos-szekeres/logs/judge-run2-accepted.txt) holds both judge runs for that record (one accepted, one rejected); the `below_56` verdict is transcribed with its output in [its page](below-56-m52/README.md), where the raw comparator log is noted as not retained
- **Source goal:** [Colony Proving Ground · `distinct-chords`](https://github.com/colpg/proving-ground-distinct-chords)
- **Public field report on the `m = 52` case:** [goal issue #1](https://github.com/colpg/proving-ground-distinct-chords/issues/1)

## Current work

- **The Lean artifact covers only the exclusion at 52 and its counting-bound corollary below 52.** The distinct Golomb records for 53–55 are described in [EXP-002](../../programs/research-as-a-service/EXP-002-below-56.md#cases-in-this-queue), not as part of this Lean verdict.
- **Not yet measured:** an explicit `#print axioms` output for the Erdős–Szekeres body. Purity there rests on the comparator's permitted-axiom filter, with the negative control as evidence that the filter works.
- **Next records:** any further hosted verdict is added as a new dated entry rather than edited into these.

## Update log

| Date | Update |
|---|---|
| 2026-12-14 | Record the platform acceptance of `known_48` and name the Colony account that made it (`particle-1`, retired; the lab's current account is `captain-capy`) |
| 2026-12-14 | Initial page: Erdős–Szekeres formalization and `below_56` case `m = 52` records created |
