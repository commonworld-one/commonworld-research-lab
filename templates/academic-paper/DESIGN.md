# Commonworld academic paper — visual specification v0.2

The template is a reusable design, not a scientific argument or a required section sequence. Its visual baseline preserves the established Commonworld single-column layout.

| Element | Specification |
|---|---|
| Paper | US Letter, 612 × 792 pt; article class, 11pt; one column |
| Geometry | 1in margins; headheight 14pt; headsep 18pt; footskip 28pt |
| Typography | T1 Latin Modern with microtype; regular serif body, bold section titles and selected substantive terms |
| Background / body | White / black |
| Accent | CWaccent = #B96D53, used for links, citations and accent icons |
| Muted text | CWmuted = #545454, used for author bio |
| Title | Centered LARGE bold; two full-width 0.65pt rules; 7pt around title, 10pt after lower rule |
| Author | Centered large bold, small muted bio after 3pt; icons after 6pt; optional affiliation |
| Icons | Six separately clickable marks, spaced 1.15em; Commonworld image 1.55em wide, Hugging Face image 1.0em; retain original icon artwork |
| Abstract | Full text width, centered bold heading, small body; 2pt before heading, -5pt after heading block; 3pt after abstract; optional 4pt additional paragraph break |
| Paragraphs | No first-line indent; parskip 5pt plus 1pt minus 1pt |
| Page flow | No running head on first page; clearpage after front matter; body starts on the next page if front matter fits; use natural page flow elsewhere |
| Running head | Small centered bold short title; 0.45pt rule |
| Footer | Centered page number on all pages |
| Tables | booktabs horizontal rules, no vertical grid; tabularx when flexible width is needed; small readable type, bold headers, captions and labels |
| Figures | Clear axis/legend labels, units and readable captions; restrained colors and data-appropriate visual encoding |
| Citations | natbib round author–year; internal citation links via hyperref |
| Links | colorlinks with CWaccent; URL font matches body; xurl supports wrapping |

## Layout acceptance

- Inspect the first page with the actual title and abstract: no clipping, overlapping icon links or unwanted header.
- Inspect subsequent pages: running title, header rule, footer, typography and normal page flow.
- Check every figure/table for legibility, caption, units, source and cross-reference.
- Verify external link targets and internal citation/reference destinations in the compiled PDF. PDF viewers determine whether external URLs open in a separate tab or window.
- Preserve the original artwork and actual assets; do not substitute unrelated icons or change the visual palette without a deliberate design revision.
- Record the source commit, engine version, build inputs and verification result for publication. The checked-in main.pdf is the earlier visual example, not a newly rebuilt v0.2 artifact.
