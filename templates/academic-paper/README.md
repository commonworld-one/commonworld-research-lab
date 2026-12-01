# Commonworld Academic Paper Template

Version **0.2** — 1 December 2026.

A reusable, single-column LaTeX scaffold for scientific papers. The visual design is independent of the scientific content: a restrained serif layout, title rules, author information, six clickable icons, and running heads. The section headings are examples, not a required article architecture.

## Start here

| File | Purpose |
|---|---|
| [main.tex](main.tex) | Editable source and illustrative section scaffold |
| [DESIGN.md](DESIGN.md) | Visual specification and layout acceptance checks |
| [AUTHORING.md](AUTHORING.md) | Researcher/agent writing guidance, citations, tables and evidence links |
| [references.bib](references.bib) | Empty bibliography scaffold with guidance |
| [main.pdf](main.pdf) | Previous rendered visual example (v0.1); not a build of the updated source |
| [assets/](assets/) | Commonworld and Hugging Face logo images |

## Use

Copy the complete folder into your paper project. Edit the title, running title, author, optional affiliation, abstract and icon link targets in main.tex. The default author and bio are examples from Commonworld; change them for other authors. The six default links are Commonworld, GitHub, X, email, alphaXiv and Hugging Face. The Hugging Face image is from the [official brand assets](https://huggingface.co/brand). Preserve the assets folder or update the paths when moving it.

Define your own research question, evidence, argument and section plan before replacing the drafting placeholders. Use the template for presentation, not as evidence or as a source of scientific conclusions. Keep the approved manuscript content separate from visual settings and do not invent declarations or references.

## Build

From this directory:

```sh
tectonic main.tex
```

Tectonic fetches the necessary packages when needed. Alternatively use a complete TeX Live installation with XeLaTeX; run the appropriate BibTeX and repeat LaTeX passes when enabling citations. On Overleaf, upload the entire folder and select main.tex as the root. Keep the first-page front matter on one page when it fits; do not reduce font sizes merely to force a long abstract into a fixed layout. Build again after changing text, citations or graphics.

The committed PDF remains the earlier visual sample; regenerate main.pdf from the current source for your publication. The v0.2 source was smoke-built with XeLaTeX using image pixels recovered from the design-reference PDF because direct asset download was unavailable in the test environment. The original repository assets have not changed. This does not establish a pixel-identical build or a Tectonic test. Inspect the final PDF and its links with the actual assets before submission.

## Publication

Use author–year citations with natbib and meaningful clickable evidence anchors with hyperref. The design includes booktabs/tabularx/array for clean tables and xurl for long links. See [DESIGN.md](DESIGN.md) for exact dimensions and colors and [AUTHORING.md](AUTHORING.md) for examples and the acceptance checklist.

Remove drafting placeholders and verify the venue's current policies before releasing a manuscript. Keep a plain-text abstract for submission metadata, if required. Do not include private evidence links or confidential source material in a public paper.
