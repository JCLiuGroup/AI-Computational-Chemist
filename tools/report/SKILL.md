---
name: report
description: Assemble editable computational chemistry reports (.docx), SI material, and peer-review response packages. Use when drafting stage syntheses, final calculation reports, manuscript/SI tables and figures, or triaging and answering reviewer comments from manuscript, SI, and review PDFs.
---

# Calculation Reports & Peer-Review Responses

Use this skill for two closely related deliverables:
1. **Calculation reports / stage syntheses** — turning validated calculations into an editable `.docx` report with publication-grade figures, relative-energy tables, and directory provenance.
2. **Peer-review computational responses** — ingesting manuscript/SI/reviewer PDFs, establishing the method baseline, triaging comments (`R#.C#`), auditing directness against each reviewer's actual question, and drafting an author-editable response package.

## Where to find what

| Situation | Go to |
|---|---|
| Publication figure design, panel pairing, color/typography, and visual QA | `knowledge/scientific-visualization.md` *(check before plotting)* |
| Free-energy or electronic-structure evidence gaps before finalizing claims | `knowledge/thermochemistry-and-free-energy.md`; `knowledge/electronic-structure.md` |
| Peer-review PDF ingestion, method baseline, comment triage, directness audit, contradiction handling, and response-letter structure | `references/peer-review.md` |
| Building `.docx` deliverables (`stage-synthesis` vs `final`), relative-energy tables, figure integration, and rendered visual QA | `references/running.md` |
| Pre-handoff scientific and `.docx` readiness checks | `references/validation.md` |

## Core guardrails

- **Author-editable draft only:** never finalize the authors' rebuttal strategy or send anything externally, even in autonomous mode.
- **No silent spin:** `contradicts`, `inconclusive`, and `needs-follow-up` outcomes receive the same prominence as supportive results; use `AUTHOR_INPUT_NEEDED[...]` blocks for contradictions or strategic forks.
- **Relative energies & provenance:** scientific comparisons use relative energies (`E_ads`, `ΔE`, `ΔG`, barriers) with explicit reference states, units, sign conventions, and traceable source paths/directories.
- **Visual QA is mandatory:** inspect every figure at final display width and inspect rendered `.docx` pages (e.g., via LibreOffice PDF → PNG) before handoff.
