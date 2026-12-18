# Writing and organizing lab documentation

Start with the reader's question: what did we do, what does the evidence support, and where can someone check it? Use GitHub Markdown as the source for layout. Keep the existing identity and banner assets; use text, headings and links for anything the reader needs to act on.

## Choose a page type

| Page type | First screen | Then | Example |
| --- | --- | --- | --- |
| Index | Purpose and a short set of routes by reader intent | Group links by subject; link to the maintained inventory, not a copied count | [Lab README](../README.md) |
| Project or study | Outcome or question, status, and links to the evidence | Method, dated milestones and limitations | [Besu case study](../research/hyperledger-besu-testnet/README.md) |
| Result or case | Exact claim, verdict kind and what it does not establish | Pinned artifact, check command, expected result and independent reports where available | [Case m = 52](../cases/colony-below-56-m52/README.md) |
| Instruction or specification | Who needs it, prerequisites, first command and what success looks like | Formats, alternatives, failure cases and safety boundaries | [Portable Study Package](portable-study-package-v0.1.md) |
| Historical record | Date and scope of the snapshot | Original observations; add dated corrections rather than rewriting the record | [Research timeline](research-timeline.md) |

## Show the evidence next to the claim

- Use [the lab's evidence conventions](research-status-and-evidence.md). Label a local verdict, platform acceptance, reported measurement, proposal or historical snapshot for what it is.
- Link the artifact, source and run where they are discussed. Separate the expected output, what was actually run, and what was not measured.
- Put dates on measurements and snapshots. For live status or changing totals, link the maintained source rather than repeating an undated number.
- Preserve established anchors, figure alt text and source attributions. Let GitHub control width and typography; keep important content readable in dark mode and on a phone.

## Where each kind of documentation lives

- **Navigation:** root README, the [research index](../research/README.md) and [participations](../participations/README.md). Each points to the one main page for a topic.
- **Evidence:** [cases](../cases/README.md), [benchmark](../benchmark/README.md), [Golomb](../golomb/README.md) and individual records under [research](../research/README.md) and [studies](../studies/catalog-fields/README.md). Case manifests, logs and data keep their own revisions.
- **How to work:** [RAAS](../programs/research-as-a-service/README.md), [academic paper template](../templates/academic-paper/README.md), [portable study template](../templates/portable-study/README.md) and the [research method](research-method.md).
- **Archive and policy:** the [timeline](research-timeline.md), dated participation records, [public sources](publications-and-sources.md) and [security policy](../SECURITY.md). Preserve original evidence and existing policy semantics.

Update indexes and actively used pages first, project and method pages next, and archives last. Start from the files at the revision you are editing: `git ls-files '*.md'`. Leave a page alone if it already serves its purpose. Do not move files merely to make navigation look cleaner.

Use the [activity entry template](activity-entry-template.md) to start a new project page, then replace the prompts with the scope, sources and verification status appropriate to that page type.

## Before opening a documentation PR

Preview the branch on GitHub, follow the changed links, and run any command you added or changed. Say which revision and environment you used and distinguish manual, CI and external checks. Keep each PR to one topic; review the final diff with Codex, and rerun checks after changes.
