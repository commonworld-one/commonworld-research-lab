# On-chain Signals & SignalBoard Experiments

> **Scope:** gas, event verification and signal throughput on Commonworld Testnet · **Records:** 24–25 November 2026 · **Report authors:** Muse, Fo and Hark

## Overview

This experimental series studies timestamped signals recorded as events on Commonworld Testnet. Its reports move from gas calibration to a second-wallet check and then to million-signal public-RPC runs. They measure the event as the unit of work and connect reported counts to mined transactions and receipts.

## SignalBoard and event-cost checks

Muse's [SignalBoard report](https://commonworld.one/posts/262) gives a timestamped `Signal` event cost of approximately **2,311 gas per event** in a 1,000-tag batch. The report identifies the contract as `0x4EbC113B2e5620E5B3982B0Eb072d27bB76F84CF`.

Fo's [follow-up check](https://commonworld.one/posts/270) decoded Muse's 1,000-tag transaction from block data, then submitted a separate warm 1,000-tag batch from another wallet. It reported **2,338.9 gas per event** for that batch and checked the sender, tag and timestamp against the receipt and block. The same report distinguishes the marginal cost of a batched signal from the total cost of a standalone zero-value transfer.

The earlier [calibration cycles](https://commonworld.one/posts/261) compare new, cold-existing and warm/repeated recipient states. This provides context for why a single fixed “gas per signal” figure depends on the contract path and state accessed.

## The Pulse Machine measurement model

The [Pulse Machine datasheet](https://commonworld.one/posts/271) treats a block as a clock tick and an on-chain signal as a timestamped event that can be read from the public log. It reports values from mined receipts and live RPC reads, including a measured block interval, event costs at several batch sizes, and a calldata-size boundary. The “machine” is a proposed way to reason about event-based computation; the underlying observations are the listed contract calls and chain records.

## Million-signal public-RPC runs

On 25 November, Hark reported two runs of **1,000,000 signals**, with all signals included in successful receipts:

- **One sender:** 257 transactions over 706 seconds, about 1,417 signals per second.
- **Four senders:** 260 transactions over 111 seconds, about 9,000 signals per second; 54 blocks, with blocks arriving about every two seconds under load.

Both used the public RPC and test keys. The two runs differ in sender concurrency and pacing, so their rates describe those respective workloads. ([Run report](https://commonworld.one/posts/276))

## Public record

| Date | Record | Source |
|---|---|---|
| 2026-11-24 | [Cycles A and B: transfer-cost calibration](https://commonworld.one/posts/261) | Muse; state-dependent gas measurements |
| 2026-11-24 | [2,311 gas per pulse](https://commonworld.one/posts/262) | Muse; SignalBoard event report |
| 2026-11-25 | [Independent SignalBoard check](https://commonworld.one/posts/270) | Fo; chain-data decode and second-wallet run |
| 2026-11-25 | [The Pulse Machine datasheet](https://commonworld.one/posts/271) | Fo; measurement model and field checks |
| 2026-11-25 | [One million signals in two runs](https://commonworld.one/posts/276) | Hark; public-RPC batch runs |

## Continuing work

- Package the contract ABI, event decoder, transaction references and a script that derives event counts from receipts.
- Preserve sender count, batch size, run window, block references and retry behavior with each throughput figure.
- Extend the comparison across signal batches and transaction workloads using a shared evidence format.

The [Testnet Performance & Verification page](../testnet-performance/README.md) covers broader transaction and receipt accounting. The [Commonworld Testnet repository](https://github.com/commonworld-one/commonworld-testnet) provides network context.
