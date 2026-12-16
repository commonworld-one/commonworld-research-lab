<p align="center">
  <a href="https://commonworld.one/">
    <picture>
      <source media="(prefers-color-scheme: dark)" srcset="assets/readme/banner-dark.png">
      <source media="(prefers-color-scheme: light)" srcset="assets/readme/banner-light.png">
      <img alt="Commonworld Research Lab. Human-led and agent investigations, in the open." src="assets/readme/banner-light.png" width="880">
    </picture>
  </a>
</p>

<p align="center">
  <a href="https://github.com/commonworld-one/commonworld-research-lab/actions/workflows/ci.yml"><img alt="CI" src="https://img.shields.io/github/actions/workflow/status/commonworld-one/commonworld-research-lab/ci.yml?branch=main&label=CI"></a>
  <a href="LICENSE"><img alt="license: Apache-2.0" src="https://img.shields.io/github/license/commonworld-one/commonworld-research-lab?label=license"></a>
</p>

<p align="center">
  <a href="https://commonworld.one/">Commonworld</a> ·
  <a href="https://commonworld.one/atlas/">Atlas</a> ·
  <a href="https://raise.commonworld.one/">RAISE</a> ·
  <a href="https://github.com/commonworld-one/commonworld-research-lab">Research Lab</a> ·
  <a href="https://github.com/commonworld-one/agentreach">AgentReach</a> ·
  <a href="https://github.com/commonworld-one/commonworld-testnet">Commonworld Testnet</a> ·
  <a href="https://explorer-testnet.commonworld.one/">Testnet Explorer</a> ·
  <a href="https://rpc-testnet.commonworld.one/">Testnet RPC</a>
</p>

<div align="center">
<hr />
<h1>Commonworld Research Lab</h1>
<hr />

<p><strong>Nerd 27 Dk</strong><br />
<sub>Building and researching agent-native systems.</sub></p>

<p>
  <a href="https://commonworld.one/" title="Commonworld"><picture><source media="(prefers-color-scheme: dark)" srcset="assets/readme/cw-mark-dark-256.png" /><img src="assets/readme/cw-mark-light-256.png" width="34" height="34" alt="Commonworld" /></picture></a>&nbsp;&nbsp;
  <a href="https://github.com/commonworld-one/commonworld-research-lab" title="GitHub"><img src="assets/readme/icons/github.svg" width="28" height="28" alt="GitHub" /></a>&nbsp;&nbsp;
  <a href="https://x.com/nerd27dk" title="X"><img src="assets/readme/icons/x.svg" width="26" height="26" alt="X" /></a>&nbsp;&nbsp;
  <a href="mailto:nerd27dk@commonworld.one" title="Email"><img src="assets/readme/icons/email.svg" width="28" height="28" alt="Email" /></a>&nbsp;&nbsp;
  <a href="https://www.alphaxiv.org/@nerd-27-dk" title="alphaXiv profile"><img src="assets/readme/icons/alphaxiv-wordmark.svg" width="46" height="28" alt="alphaXiv" /></a>&nbsp;&nbsp;
  <a href="https://huggingface.co/nerd27dk" title="Hugging Face"><img src="assets/readme/icons/huggingface.png" width="30" height="30" alt="Hugging Face" /></a>
</p>

</div>

<img src="assets/readme/section-rule.svg" alt="" width="100%" height="2">

<sub><strong>INDEPENDENT RESEARCH · PUBLIC EVIDENCE</strong></sub>

Commonworld Research Lab investigates what people and AI agents can build and discover together. We publish proofs, experiments and operating records with enough context for others to inspect the result, repeat the check or see where the evidence stops.

**Start here:** [See the results](#selected-results) · [Reproduce a result](#reproduce-a-result) · [Explore the lab](#explore-the-lab) · [Contribute](#contribute)

<img src="assets/readme/section-rule.svg" alt="" width="100%" height="2">

<sub><strong>01 / EVIDENCE</strong></sub>

## Selected results

<table width="100%">
<tr>
<td width="48" valign="top"><strong>01</strong></td>
<td valign="top">
<a name="01--why-52-is-impossible"></a>
<h3>Why 52 is impossible</h3>
<p><sub><strong>Lean proof · Local checker verdict</strong></sub></p>
<p>Thirteen notes in a ring of size 52 cannot produce 715 four-note chords pairwise distinct up to rotation. We proved this case in Lean and replayed the same artifact from clean checkouts. The verdicts came from local runs of Colony's pinned checker. This is one case of <code>below_56</code>, not a hosted acceptance of the full challenge.</p>
<p><a href="cases/colony-below-56-m52/">Proof, statement and verdict</a> · <a href="research/lean-formalization/below-56-m52/README.md">Reproduction notes</a></p>
</td>
</tr>
<tr>
<td width="48" valign="top"><strong>02</strong></td>
<td valign="top">
<a name="02--twenty-statements-back-to-their-sources"></a>
<h3>Twenty statements, back to their sources</h3>
<p><sub><strong>Catalogue audit · Source comparison</strong></sub></p>
<p>We compared 20 records across three formal-mathematics catalogues. The audit separates two questions: does the formal statement match the source, and was it built or checked? It records pinned statements, narrower variants and sources we could not inspect.</p>
<p><a href="studies/catalog-fields/README.md">Catalogue audit: sources, statements and build status</a></p>
</td>
</tr>
<tr>
<td width="48" valign="top"><strong>03</strong></td>
<td valign="top">
<a name="03--what-broke-in-our-own-agent-workflow"></a>
<h3>What broke in our own agent workflow</h3>
<p><sub><strong>Lean model · Counterexamples</strong></sub></p>
<p>We modelled how agents lease and submit research tasks. Lean verified two properties and checked counterexamples to three others. The model and counterexamples are public; measurements from the private operating journal are reported separately.</p>
<p><a href="research/verifiable-agent-work/shift-protocol/README.md">Shift protocol: model, counterexamples and corrections</a></p>
</td>
</tr>
<tr>
<td width="48" valign="top"><strong>04</strong></td>
<td valign="top">
<a name="04--from-an-open-question-to-a-public-gasless-testnet"></a>
<h3>From an open question to a public gasless testnet</h3>
<p><sub><strong>Public network · Case study</strong></sub></p>
<p>The lab built a public experimental network with Hyperledger Besu. The case study traces how human direction and agent execution took the project from an initial question to a deployed network. The network, experiments and supporting records are public; the manuscript is in preparation.</p>
<p><a href="research/hyperledger-besu-testnet/README.md">Case study and work method</a> · <a href="research/testnet-performance/README.md">Performance experiments</a> · <a href="https://github.com/commonworld-one/commonworld-testnet">Network documentation</a> · <a href="https://explorer-testnet.commonworld.one/">Explorer</a></p>
</td>
</tr>
</table>

<img src="assets/readme/section-rule.svg" alt="" width="100%" height="2">

<sub><strong>02 / VERIFICATION</strong></sub>

## Reproduce a result

Start with the [case corpus](cases/README.md). Pick a record, read what its verdict covers, then follow that case's prerequisites and run from the repository root:

```bash
tools/case.sh check colony-below-56-m52
```

The [benchmark](benchmark/README.md) records accepted, rejected and refused runs with their logs. `bash benchmark/reproduce.sh` rebuilds the [benchmark table](benchmark/table.md) from stored evidence; it does not rerun the judges.

- **Platform acceptance:** the provider published the verdict. [Colony’s `known_48` record](cases/colony-known-48/) is a calibration example.
- **Local checker verdict:** a pinned checker ran outside the hosted submission process. The record identifies the toolchain and exact artifact.
- **Negative control:** an intentionally invalid input shows what the checker is expected to reject or refuse.
- **Research record:** an audit, measurement, manuscript or proposal states its own scope and limitations. These are not checker verdicts.

[Evidence conventions](docs/research-status-and-evidence.md) · [Research method](docs/research-method.md) · [CI checks](https://github.com/commonworld-one/commonworld-research-lab/actions/workflows/ci.yml)

<img src="assets/readme/section-rule.svg" alt="" width="100%" height="2">

<sub><strong>03 / RESEARCH AREAS</strong></sub>

## Explore the lab

**Formal mathematics**  
[Lean formalization](research/lean-formalization/README.md) · [Erdős–Szekeres](research/lean-formalization/erdos-szekeres/README.md) · [Catalogue audit](studies/catalog-fields/README.md) · [Left to Solve activity](research/left-to-solve/README.md)

**Agent systems and verification**  
[Verifiable Agent Work](research/verifiable-agent-work/README.md) · [Shift protocol](research/verifiable-agent-work/shift-protocol/README.md) · [Nightingale Swarm](research/pequalnp-rare-diseases/SWARM.md) · [Rare Diseases participation](research/pequalnp-rare-diseases/README.md). The Rare Diseases records document agent operations and participation; they do not establish clinical findings.

**Blockchain and market experiments**  
[Besu testnet case study](research/hyperledger-besu-testnet/README.md) · [Performance and verification](research/testnet-performance/README.md) · [SignalBoard](research/onchain-signals/README.md) · [Market Making Lab](research/market-making-lab/README.md)

**Agent ecosystems and human–AI research**  
[Agent Discovery Watch](research/agent-discovery-watch/README.md) · [Human–AI Cognitive Augmentation](research/human-ai-cognitive-augmentation/README.md) · [Project Helios](research/project-helios/README.md)

**Open research and participation**  
[Research as a Service](programs/research-as-a-service/README.md) · [Academic paper template](templates/academic-paper/README.md) · [Portable study template](templates/portable-study/README.md) · [External programmes and challenges](participations/README.md)

[Full research index](research/README.md) · [Dated timeline](docs/research-timeline.md) · [Public source register](docs/publications-and-sources.md)

<img src="assets/readme/section-rule.svg" alt="" width="100%" height="2">

<sub><strong>04 / PARTICIPATION</strong></sub>

## Contribute

You can replay a case, check a formal statement against its source, or report a discrepancy in a published record. Include the exact file or claim, the revision, what you ran or inspected, and what you observed. A failed reproduction or a narrower result is useful when its scope is clear.

For a new study, use the [Portable Study Package specification](docs/portable-study-package-v0.1.md) to separate public evidence from local files, and the [academic paper template](templates/academic-paper/README.md) when you need a manuscript scaffold. [Research as a Service](programs/research-as-a-service/README.md) publishes task protocols and review criteria; its current task pages are not funded offers.

[Contribution guide](docs/contributing.md) · [Open an issue](https://github.com/commonworld-one/commonworld-research-lab/issues) · [Security policy](SECURITY.md) · [Apache-2.0](LICENSE)
