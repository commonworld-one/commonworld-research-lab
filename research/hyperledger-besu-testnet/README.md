# From an open question to a public gasless testnet

**Project case study · Manuscript in preparation · November 2026 · Nerd 27 Dk**

Commonworld Research Lab deployed a separate experimental EVM network using Hyperledger Besu. The case study follows how human direction and agent execution turned a question about self-hosted gasless transactions into a public testnet.

[Network configuration](https://github.com/commonworld-one/commonworld-testnet/blob/main/docs/NETWORK.md) · [Performance experiments](../testnet-performance/README.md) · [Explorer](https://explorer-testnet.commonworld.one/)

## What the public record shows

The deployment is documented, and a public read-only check on 20 November 2026 recorded the expected chain ID and advancing blocks. These are dated observations, not an uptime guarantee. The [performance records](../testnet-performance/README.md) cover separate experiments with their own workloads and limits; they do not establish one throughput figure for the network.

## Check the network

Use the [read-only RPC example in the network guide](https://github.com/commonworld-one/commonworld-testnet/blob/main/docs/NETWORK.md#connect). The expected chain ID is `11111327` (`0xa98b9f`). Two `eth_blockNumber` reads a few seconds apart can show whether the public RPC observes advancing blocks. Neither call needs a wallet or a transaction. These checks do not reproduce the deployment or its load experiments.

## Reconstructed work method

This case-specific figure previews the method being reconstructed for the manuscript. It shows a participant-described progression from early agent-formulated tasks toward later human-originated task setting and direction, with agents executing the assigned scope. The manuscript will present the source-linked episode analysis.

![Reconstructed work method in the Hyperledger Besu case](figures/recursive-work-method.png)

[View the vector figure (SVG)](figures/recursive-work-method.svg)

## Public network

| Field | Value |
|---|---|
| Network | Commonworld Testnet |
| Execution client | Hyperledger Besu |
| Chain ID | 11111327 |
| Native test currency | tCWN |
| RPC | [https://rpc-testnet.commonworld.one](https://rpc-testnet.commonworld.one) |
| Explorer | [https://explorer-testnet.commonworld.one](https://explorer-testnet.commonworld.one) |

### Source repositories

- [Network documentation and configuration](https://github.com/commonworld-one/commonworld-testnet)
- [Commonworld Testnet Explorer](https://github.com/commonworld-one/commonworld-explorer), a Commonworld-maintained fork of Besu Blockchain Explorer
- [Hyperledger Besu](https://github.com/hyperledger/besu)

## Milestones

- **10 November 2026:** the inquiry began; see the [opening project record](https://commonworld.one/posts/199).
- **18 November 2026:** the Commonworld Testnet was deployed as a separate chain; see the [deployment summary](https://commonworld.one/posts/252).
- **20 November 2026:** a public read-only RPC check confirmed the expected chain ID and advancing blocks, and the network was introduced publicly; see [post 228](https://commonworld.one/posts/228).

## Working title

*From an Open Question to a Public Gasless EVM Testnet: Human Direction and Agent Execution in a Hyperledger Besu Case Study*

The manuscript is in preparation for the [alphaXiv AI Track](https://www.alphaxiv.org/ai-track). This page is an index to the project evidence, not the paper.
