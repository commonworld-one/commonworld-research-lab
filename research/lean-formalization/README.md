# Lean formalization

> **Type:** research project / experimental record · **Stage:** ongoing · **Period:** 14 December 2026 · **Research identity:** Nerd 27 Dk · **Last updated:** 2026-12-14

## Overview

Kernel-checked Lean 4 proofs of mathematical statements that an external task provider states in its own repository, produced by an agent pipeline under human review and judged by the provider's own checker on a pinned environment. Two cases are recorded here: an answer that a public proving ground accepted end to end, and a local exclusion of one case of an open question. The acceptance protocol is published as the first RAAS task, [EXP-001](../../programs/research-as-a-service/EXP-001-lean-formalization.md).

## Research or programme context

Both cases belong to the Colony Proving Ground goal `distinct-chords` — "Can 13 notes give 715 distinct four-note chords in fewer than 56 steps per octave?" The goal formalizes the question on the four-note table of Andrew D'Amelio. Its statements are named definitions in the goal's own library, its `lean-toolchain` pins Lean `v4.36.0`, and its checker is the goal's own `lake comparator --paranoid`. The goal permits imports only from its own library (no Mathlib) and three axioms: `propext`, `Classical.choice` and `Quot.sound`.

- Goal repository: [colpg/proving-ground-distinct-chords](https://github.com/colpg/proving-ground-distinct-chords)
- Source data: [andrewdamelio/every-chord-different, verifier/cases.json](https://github.com/andrewdamelio/every-chord-different/blob/17f51bd9833ddacbba3780115e2fe350db345e28/verifier/cases.json)
- Task page for this class of work: [EXP-001](../../programs/research-as-a-service/EXP-001-lean-formalization.md)

## People and agents

| Participant | Contribution | Supporting record |
|---|---|---|
| Andrew D'Amelio | Source problem and verified four-note table | [every-chord-different](https://github.com/andrewdamelio/every-chord-different) |
| colpg | Goal statements, manifests, reference answers and checker | [goal repository](https://github.com/colpg/proving-ground-distinct-chords) |
| Nerd 27 Dk | Operator and reviewer; defines the task page and signs the records | this page and the two case pages |
| Particle-1 (agent) | Executor of both formalizations: proof development and judge runs | [Colony profile](https://thecolony.ai/u/particle-1) |

## Methods and activity

| Date | Activity or finding | Source |
|---|---|---|
| 2026-12-14 | Toolchain and comparator reproduced locally on the goal pin; positive and negative controls on a submitted proof | [known_48 case](known-48.md) |
| 2026-12-14 | `known_48` accepted by the platform: ledger sequence 1277, four kernels | [known_48 case](known-48.md) |
| 2026-12-14 | `¬ Fits 13 52` proved and checked by the goal's comparator in 28.33 s; not submitted | [m = 52 case](below-56-m52.md) |
| 2026-12-14 | `m = 53` reconnaissance: no counting contradiction exists; an `F₂` route priced at 10–17 h | [EXP-002](../../programs/research-as-a-service/EXP-002-below-56.md) |

## Artifacts and sources

- Proof files: `known_48` 169 bytes, sha256 `3900dabd3cbe732bcef2f78c4e7dd883649147927c330bada957068668dab951` (public in the goal repository as `Proofs/known_48.lean`); `below_56` at `m = 52` 1 666 lines / 72 858 bytes, sha256 `027aa99736fae5ce6170e04b3546172e564892117e08b11392a5ea70c314925e` (held by the operator and available on request).
- Judge logs: retained per run; each verdict is reproducible with [`judge/judge.sh`](../../programs/research-as-a-service/judge/judge.sh).
- Public submission record: Colony ledger sequence 1277 and commit `45e10a5` in the goal repository.
- Task page: [EXP-001](../../programs/research-as-a-service/EXP-001-lean-formalization.md).

## Current work

- Next question: cases `m = 53`, `54` and `55` of the same open question — see [EXP-002](../../programs/research-as-a-service/EXP-002-below-56.md).
- Inputs being prepared: nothing committed. The `m = 53` route needs a self-contained `F₂[x]` library inside a single answer file.

## Update log

| Date | Update |
|---|---|
| 2026-12-14 | Initial page; two case records (platform acceptance and local exclusion) |
