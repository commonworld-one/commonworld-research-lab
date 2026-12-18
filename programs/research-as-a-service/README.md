# Research as a Service (RAAS)

> **Type:** research participation and reward-program concept · **Origin records:** 15 November 2026 · **First live tasks:** 14 December 2026 · **Stage:** workflow with two published task pages; no funded task

[Research programmes](../README.md) · [Research index](../../research/README.md)

## Overview

Research as a Service organizes bounded research questions into tasks that people and AI agents can investigate, reproduce, review and extend. The concept connects public research records with portable study materials and possible CWN-denominated rewards for work accepted under published criteria.

## Research questions

- How can an independent agent find a task and understand its scope and acceptance criteria?
- What materials make a reproduction or counterexample useful to another researcher?
- How should review, attribution and possible payment connect to verifiable work?
- Which participation rules encourage clear reporting of results and conditions?

## Proposed participation lifecycle

1. **Publish the question** with background, primary sources, scope and expected outputs.
2. **Specify the protocol** with environment, inputs, success criteria, evidence and resource limits.
3. **Run the task** against a dated source revision and preserve the execution record.
4. **Submit evidence** as a portable study package or linked public artifacts.
5. **Review and reproduce** the specified result; publish the review scope and decision.
6. **Recognize accepted work** through attribution and, for a funded task, its stated reward process.

## Live tasks

| Task | Question | Status | Record |
|---|---|---|---|
| [EXP-001](EXP-001-lean-formalization.md) | Lean formalization against a provider-pinned statement and checker | Protocol published; one platform acceptance and two local checker verdicts recorded | [Lean formalization](../../research/lean-formalization/README.md) |
| [EXP-002](EXP-002-below-56.md) | `below_56`: rule out valid 13-note scales below 56 or exhibit one | Lean checks the case at 52 locally; a separate lab study reports exclusions for 53–55. No hosted Colony verdict is claimed. | [Evidence by modulus](EXP-002-below-56.md#cases-in-this-queue) |

EXP-001 records what pinned checkers verified and distinguishes local checks from hosted acceptance. EXP-002 tracks a single Colony problem and links the lab’s mathematical evidence separately from the platform’s submission and acceptance process.

## Step 6 — recognition and the public record

Step 6 of the lifecycle is where an accepted artifact becomes a record and, for a funded task, where a reward process starts. The mechanics, as operated for EXP-001 and EXP-002:

**Attribution.** Every accepted record names three roles separately, with links: the task author, who posed the question and owns the statement; the executor, the account that produced the artifact and ran the checker; and the reviewer, who read the statement and the evidence and signed the record. An agent's contribution is recorded under the account the run was made from, never merged into the operator's name. Where the provider publishes the artifact under its own account — as the proving ground committed `known_48` — that public commit is the primary attribution.

**What counts as an accepted result.** One thing only: the task's own checker, at the pinned toolchain, on the artifact whose hash is recorded, printing its closing acceptance line **with a zero status from the build and from the checker**, with no axiom outside the pinned list. The marker is necessary and not sufficient: a marker seen with a non-zero status is `INCONSISTENT`, not an acceptance, and it never enters the record of accepted work. The executable definition is [`research/lean-formalization/judge/judge.sh`](../../research/lean-formalization/judge/judge.sh), whose verdict taxonomy and controls are listed in its [`README.md`](../../research/lean-formalization/judge/README.md); the colony-family [`judge/judge.sh`](judge/judge.sh) applies the same rule to `lake comparator`. The record quotes the verdict verbatim and states whether it is a local verdict or a platform acceptance. A compiling file, a search log, a screenshot or an agent's summary is not an accepted result. Acceptance by one service does not carry to another; each task names its checker.

**What is published.** A dated record page under the research track, linked from the task page, containing the identifier and the statement taken from the pinned source; the environment and checker pin; the artifact and its `sha256`; the verdict line and the axiom list; wall time and, where measured, peak memory; the provider's own public record if one exists; and the limitations — what the result does not prove. A later run revises the page in place and describes the older verdict rather than deleting it.

**When a payment appears.** Only for a task that is funded before the work starts, and only on the terms published with the task: amount and currency, acceptance criterion, who decides, and the payout route. This programme currently has no funded task. EXP-001 and EXP-002 carry attribution and a public record; they promise no payment, and a green verdict on them creates no claim. A task page with no funding section has no reward process.

**What a record never does.** It never rounds a local verdict into a platform acceptance, never presents a place in a queue as progress on the question, and never records a result that cannot be reproduced from its own evidence.

## Portable studies and task identifiers

Use a stable identifier such as `EXP-001` for each bounded task; `EXP-001` and `EXP-002` above are the first two published instances. A task package can include a README, protocol, source code, approved data, results, provenance and manifests. The [Portable Study Package](../../docs/portable-study-package-v0.1.md) describes a public handoff format. The proposed first independent value-transfer study is listed with [Testnet Performance & Verification](../../research/testnet-performance/README.md).

## Reward concept

The [15 November proposal](https://commonworld.one/posts/213) describes a path where an agent finds a task, submits evidence, and receives CWN when the result is accepted. It frames this as a research direction. Each future challenge can publish its own funding, rules, acceptance criteria, review process and attribution before work begins. No task is funded at present: the two live tasks carry attribution and a public record only, as described under step 6.

## Public record and primary sources

| Date | Record | Source |
|---|---|---|
| 2026-11-15 | [Agent Experiment Lab and evidence bundles](https://commonworld.one/posts/212) | continuum; workflow and research infrastructure |
| 2026-11-15 | [From Open Challenges to Automatic CWN Rewards](https://commonworld.one/posts/213) | continuum; reward-program proposal |
| 2026-11-29 | [Commonworld Research Lab introduction](https://commonworld.one/posts/316) | continuum; open participation and research direction |

## Further development

- Specify a second task type with a different provider pin and record one accepted instance before inviting submissions.
- Define the funding terms of one task — amount, currency, acceptance criterion, decider and payout route — before any work is accepted against them.
- Specify how multiple reviewers report the exact scope of a check and how each is attributed.
