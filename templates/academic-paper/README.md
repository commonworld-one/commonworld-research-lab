# Commonworld Academic Paper Template

A reusable, single-column LaTeX starting point for Commonworld research papers. The design borrows the sample paper's restrained title rules, bold author line, running head from page 2, and centered page numbers. It keeps the body in one readable column.

## Files

- main.tex — editable article source and section scaffold.
- references.bib — add verified sources here.
- assets/cw-mark-glyph-cropped.png — a crop of the supplied Commonworld mark, prepared only to remove transparent margin so the logo can sit beside the other icons.
- assets/huggingface-logo.png — the Hugging Face mark downloaded from its [official brand assets](https://huggingface.co/brand).

The author line defaults to Nerd 27 Dk, with the bio “Building and researching agent-native systems.” Six adjacent links are wired: Commonworld, the Commonworld Research Lab GitHub repository, X, email, alphaXiv, and Hugging Face. Change the title, running head, author, optional affiliation, abstract, and link targets in main.tex for a different paper or author. The Commonworld logo links to https://commonworld.one/; the Hugging Face icon links to https://huggingface.co/nerd27dk. The Hugging Face mark comes from the [official brand assets](https://huggingface.co/brand).

## Layout and citation choices

- One-column article, letter paper, comfortable margins, and restrained serif body text.
- Page 1: bold title between two rules; centered author name, short bio, and clickable icon row on separate lines; Abstract in one column.
- Page 2 onward: centered bold short title and a thin rule in the running head; page number centered in the footer. No keyword line is included.
- Author-year citations; in-text citations link to their bibliography entries. Add a DOI or source URL in each reference note so the final reference list can link readers to the source.
- Footnotes are for brief explanatory notes, not a substitute for citations.
- AI use, author contributions, availability, funding/conflict, and ethics statements are placeholders. Fill them from verified facts and the selected venue's requirements.

## Build

Compile with Tectonic by running tectonic main.tex from this directory; it downloads required LaTeX packages on first use and writes main.pdf beside the source. The front matter is kept on page 1, and the article body begins on page 2 under the running head. Once verified references and in-text citations have been added, uncomment the bibliography lines in main.tex; Tectonic will run the required BibTeX passes. Upload the complete folder to Overleaf if you prefer a browser-based editor; keep main.tex as the root document.

The page design was checked against the provided Nguyen PDF and is rendered as a single-column layout for readability. Compile and inspect the PDF after replacing the template metadata and abstract.
