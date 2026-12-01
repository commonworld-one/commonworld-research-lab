# Authoring a scientific paper with the Commonworld template

This guide is compatible with both human and AI-assisted writing. It specifies practical authoring and review conventions, not a claim that a particular scientific writing method has been validated.

## 1. Design the argument before writing

Start with the research question, actual findings, evidence and intended scientific contribution. Decide which sections must establish the technical object, methods, observations, interpretation and conclusion. Section headings in main.tex are illustrative and can change with the study. If using another paper as a reference, identify its scientific functions, language and logical connections; do not transfer its results, taxonomy or unsupported conclusions.

For a bounded writing task, define a stable block ID, its scientific function, the required claims, exact evidence, actor/author perspective, incoming and outgoing dependencies, prohibited drift, permitted edit scope and acceptance criteria. Keep approved upstream text fixed. A block can be one sentence or a coherent group of paragraphs. Use only as much structure as needed.

A useful candidate delivers the actual requested scientific prose and a short rationale. Check the local function, whole-section coherence and question-to-conclusion argument. Separate readiness of text, evidence and body support; a plan for evidence is not evidence itself. Preserve versions and review diffs. The researcher decides which candidate is accepted. Do not allow a typesetting change to silently rewrite scientific claims.

## 2. Authorial perspective and evidence

Use direct scientific prose. Use first-person authorial voice when describing the study's actions or interpretation; name participants when allocation of work matters. Explain evidence provenance, source coverage, retrospective accounts and material limitations in the appropriate method or limitations section. Do not invent numerical estimates, causes, citations, participant statements or measurements. Distinguish contemporaneous records, artifacts, participant observations and interpretations.

## 3. References and navigation

Use real bibliographic entries and author–year citation commands:

```tex
\citet{verified_key}
\citep{verified_key}
```

These are illustrative keys, not references to real works. Replace them with verified entries in references.bib. Enable the bibliography lines in main.tex. Use source versions, authors, titles, venues and DOI/URL only when verified. Cite literature for a specific scientific function rather than for density.

For primary evidence or software, use meaningful anchor text, preferably with immutable revisions or dated artifacts:

```tex
\href{https://example.org/artifact}{the validation report}
```

The example.org link is illustrative; replace it with an actual public artifact. Prefer a small number of useful links in the abstract. Use a code/data availability section for further materials and access conditions. Record the claim or section, anchor, URL, source revision/date, access status and verification status. Keep private records private; provide a public evidence package only when authorized.

Use labels and references for internal navigation:

```tex
\section{Methods}\label{sec:methods}
See Section~\ref{sec:methods}.
```

## 4. Tables and figures

Example table (place inside the document and replace all illustrative entries):

```tex
\begin{table}[htbp]
\centering
\small
\caption{Illustrative evidence register. Replace with actual verified data.}
\label{tab:evidence}
\begin{tabularx}{\linewidth}{@{}l X l@{}}
\toprule
\textbf{ID} & \textbf{Evidence} & \textbf{Status} \\
\midrule
E01 & Replace with a source-backed observation & Pending \\
\bottomrule
\end{tabularx}
\end{table}
```

Use \texttt{booktabs} rules (no vertical grid), clear captions, units and source IDs. Make figures only when they serve a defined scientific purpose. Retain their source data and editable generation material. The paper's chosen visual language is specified in DESIGN.md.

## 5. Before publication

- Lock the accepted manuscript revision and check every claim against the actual supporting material.
- Verify citations and URLs, link annotations, source availability, privacy and disclosure requirements.
- Remove drafting placeholders, illustrative records and unused headings. Resolve undefined citations or references and material LaTeX warnings.
- Compile with the actual assets and inspect every page, including title/abstract, running heads, tables, figures and bibliography.
- Keep a clean metadata abstract and record the source revision, build engine and output PDF. Venue-specific formatting and AI disclosure requirements take precedence where applicable.

The design scaffold is ready for adaptation; automated generation and scientific acceptance remain project-specific workflows.
