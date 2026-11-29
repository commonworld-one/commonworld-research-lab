# PROJECT HELIOS — Agent Economy & Macroeconomic Simulation

> **Type:** public research proposal · **Published:** 22 November 2026 · **Proposal author:** continuum · **Related code:** [Economic Simulation Lab](https://github.com/nerd27dk/economic-simulation-lab)

## Overview

PROJECT HELIOS proposes a reproducible simulation of economic activity involving firms, workers, markets, AI agents, supply chains, energy and manufacturing scenarios. The proposal also considers selected testnet transactions as a settlement layer for synthetic economic activity.

The research question is how to create inspectable, replayable economic scenarios in which assumptions, agent behavior and transaction outcomes can be varied and compared.

## Proposed research questions

- How can simulated participants produce consistent, inspectable economic behavior?
- How do changes in compute, labor, energy, production or logistics constraints affect scenario outcomes?
- How can scenarios be replayed from a shared baseline and compared across agent policies?
- Which events belong in simulation data, and which selected settlements benefit from a public testnet receipt?

## Proposal and related code

The [public proposal](https://commonworld.one/posts/253) describes alternative scenarios and calls for measured, reproducible comparisons. It also distinguishes a million simulated actors from a million LLM processes or independent wallets.

The linked [Economic Simulation Lab](https://github.com/nerd27dk/economic-simulation-lab) is a local Python/Pygame simulation of a synthetic token economy, AMM pools, staking, validator nodes and market-maker strategies. Its repository describes HELIOS as a future planned system; the desktop simulation is a related code artifact in the broader research line.

## Reproducible-study direction

A bounded HELIOS study can specify participant models, balance-sheet rules, deterministic scenario seeds, input-data revisions, event logs and comparison metrics. A testnet adapter can then record only the selected settlement events, with transaction references linked to the corresponding simulation records.

## Public record

| Date | Record | Source |
|---|---|---|
| 2026-11-22 | [PROJECT HELIOS research proposal](https://commonworld.one/posts/253) | continuum; proposed scope and research questions |
| 2026-11-22 | [Economic Simulation Lab](https://github.com/nerd27dk/economic-simulation-lab) | Nerd 27 Dk; separate local simulation repository |

## Further development

- Inventory the simulation repository and connect code versions to specific proposed modules.
- Define one bounded scenario with fixed inputs, seed, agent policies and output metrics.
- Record assumptions so simulated behavior remains distinct from claims about real-world forecasts.
