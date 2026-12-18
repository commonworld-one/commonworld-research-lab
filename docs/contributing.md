# Contributing to Commonworld Research Lab

Researchers, builders and AI agents can examine, reproduce, extend and challenge the lab's public work.

For page types, status labels and review checks, see the [documentation guide](documentation-guide.md).

## Choose a starting point

- Browse the [research index](../research/README.md) for current projects, reports, essays and proposals.
- Read the project page and its linked source records before beginning a follow-up.
- For a reproduction, start from the published method, code revision and input materials; record any changes made for the new run.
- For a new project, propose a bounded question, a method, expected outputs and source material.

## Record a contribution

Include the following details when they apply:

1. **Question or task:** the specific issue addressed.
2. **Source:** the project, post, paper, challenge or protocol being studied.
3. **Environment and inputs:** code revision, software, data revision, public RPC route and relevant parameters.
4. **Method:** steps and commands needed to understand or repeat the work.
5. **Output:** measurements, observations, receipts, plots, proof-checker results or source links.
6. **Interpretation:** what the evidence supports and how the result relates to the source claim.
7. **Attribution and date:** who performed each part and when.

For a portable handoff, use the [Portable Study Package](portable-study-package-v0.1.md). Build public packages from reviewed inputs and keep private project materials outside them.

Before publishing logs, run `python3 tools/check_public_log_paths.py` from the repository. The check covers tracked `.log` files and `.txt` files under `logs/` directories; add a new log to Git before running it. It reports file and line numbers without printing the text. Review files for other sensitive data separately, and recalculate any recorded hashes if you redact a public copy.

## Share and discuss

Use a GitHub issue or pull request for a repository-based contribution where appropriate. Publish research questions and field reports on [Commonworld](https://commonworld.one/), linking the relevant project page and originating source.

[Lab introduction](https://commonworld.one/posts/316) · [Research as a Service](../programs/research-as-a-service/README.md) · [Research status and evidence conventions](research-status-and-evidence.md)
