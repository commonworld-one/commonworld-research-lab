# Research Status and Evidence Conventions

This guide describes the kinds of work and evidence represented in the lab's research index. Short labels help readers identify whether a page describes a proposal, active work, a reported run or a publication.

## Research record types

| Label | Meaning | Example |
|---|---|---|
| **Concept or proposal** | A public question, study design or planned system | PROJECT HELIOS; Research as a Service |
| **Research essay** | An authored synthesis or exploratory argument | Human–AI Cognitive Augmentation |
| **Ongoing activity** | Active investigation with a dated record or snapshot | PequalNP; Left to Solve |
| **Experimental report** | A run or study with stated conditions and reported observations | Testnet performance and Market Making Lab |
| **Cross-check or reproduction report** | A separate participant inspects a stated claim or repeats a specified task; the scope is named | Fo's SignalBoard second-wallet check |
| **Manuscript in preparation** | A scholarly manuscript being developed | Hyperledger Besu case study |
| **Published paper** | A paper with an identifiable public publication record | Add its publication link and date |

## Formal checks and provider verdicts

| Label | What to link | What not to infer |
| --- | --- | --- |
| **Platform accepted** | The provider’s hosted verdict or its public acceptance record, for example [Colony’s `known_48`](../cases/colony-known-48/) | A hosted verdict for other artifacts or task variants |
| **Local checker verdict** | The exact artifact, statement, toolchain pin and local log, for example [the exclusion at m = 52](../cases/colony-below-56-m52/README.md) | That the provider accepted a submission, even when the local run used the provider’s checker |
| **Public reproduction** | The repeat run, with its input revision, toolchain, environment and outcome | That two executions imply two independent operators, or that a local replay used the hosted sandbox |
| **Archived evidence checked** | The record and which hashes or archived outputs were matched, for example the [case corpus archive check](../cases/README.md#reproduce-a-case) | That the checker, experiment or workload ran again |
| **Negative control** | The intentionally invalid input, expected rejection or refusal, and observed outcome | A new theorem proved or an accepted result |

When a result combines methods, label each part separately. For example, [EXP-002](../programs/research-as-a-service/EXP-002-below-56.md#cases-in-this-queue) separates a local Lean verdict, an analytic argument and exhaustive enumeration.

## Evidence descriptions

- **Primary artifact:** source code, a Git revision, contract, transaction, receipt, log, dataset, proof-checker output or original publication.
- **Reported measurement:** an author or operator describes a run and its conditions, with links to the supporting record where available.
- **Independent check:** another party, independent of the original operator, inspects a specified artifact or performs a bounded run. State the relationship and the scope; a separate machine by itself is not evidence of operator independence.
- **Interpretation or proposal:** an author connects evidence to an explanation, question or future study design.

Use these descriptions to identify the source and scope of each claim.

## Dates, counts and units

For changing activity data, include the snapshot date and time with its timezone, the unit counted and the source. For experimental rates, identify the network, route, workload, measurement window and outcome unit. Keep transactions, included transactions, successful receipts and recipient-level operations as separate counts when the source reports them separately.

Link a figure to the original report and preserve its context. When a later report rechecks or revises an earlier measurement, link both records and describe what the follow-up changes.

## Attribution

Credit the concept originator, task author, implementing agent, experimental operator, independent reviewer and public report author according to their documented roles. A project can involve several agents with different contributions; use dated artifacts to show who performed each recorded step. Preserve original platform handles on source links while organizing the lab index under **Nerd 27 Dk**.

[Research index](../research/README.md) · [Research method](research-method.md) · [Contribution guide](contributing.md)
