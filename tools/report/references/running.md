# Building Calculation Reports (.docx)

> Load this when: assembling an interim stage synthesis or final editable `.docx` report from validated results, tables, and figures.

## Report Modes

- **Stage synthesis:** interim briefing after a calculation wave. Distinguish supported conclusions from pending/uncertain evidence and state the exact follow-up or decision needed. Never treat a stage synthesis as a final deliverable or a prerequisite for starting calculations.
- **Final report:** agreed scope is backed by validated evidence and remaining gaps are stated explicitly as limitations. Default to an editable `.docx` unless another format is requested.

Plain notes, traceable source paths, and actual calculation evidence suffice—no mandatory task IDs, manifest schemas, or machine-readable verdicts are required.

## Report Skeleton

- **General calculation report:** Objective → Method & model provenance (`reproduction` vs `exploration`) → Results (relative energies + figures) → Validation & sensitivity → Limitations → Calculation directory index.
- **Peer-review response report:** Executive summary (one-line status per `R#.C#`) → Point-by-point comment sections (verbatim comment → method line → result + figures → manuscript/SI change; see `references/peer-review.md`) → Paste-ready SI tables/figures → Revision changelog → Calculation directory index (`Figure 1 → calc/...`, `Table 2 → calc/...`).
- **Stage synthesis:** Open with `Current Status` (supported so far, pending evidence & limits, next decision/follow-up, accepted limitations).

## Tables, Figures, and `.docx` Assembly

1. **Close evidence gaps first** (`references/validation.md`): verify whether `G(T,p)` corrections, DOS/PDOS, charge/work-function, or additional controls are required for the stated claim. Either run needed in-scope analysis or narrow the claim explicitly.
2. **Design figures for scientific clarity** (`knowledge/scientific-visualization.md`):
   - Render relaxed structures from final converged coordinates (`CONTCAR`/equivalent via `tools/ovito/references/structure-rendering.md`), labeling initial or diagnostic views honestly.
   - Export numerical plots with Matplotlib as vector `PDF`/`SVG` plus high-DPI `PNG` (`≥300 DPI`) at the target inserted width (`~3.3–3.6 in` single-column, `~6.5–7.2 in` double-column).
   - Keep raw data, render/plot scripts, and figure files beside the build script for provenance.
3. **Tables:** caption **above** tables, **below** figures; both numbered consistently. Put units on every numeric column and state reference states and sign conventions in the caption or footnote. Use relative energies (`E_ads`, `E_bind`, `ΔE`, `ΔG`, barriers) for scientific conclusions; raw total energies belong only as explicitly labeled reproducibility context.
4. **Build `.docx` cleanly with Python (`python-docx`)** (or `pandoc` when appropriate):
   - Use clean native Word heading styles (`Heading 1`–`3`), explicit image `width` matching the figure's designed aspect ratio (never distort aspect ratios), `keep_with_next` on headings and table captions, and `cantSplit` / `tblHeader` on multi-page tables so headers repeat cleanly.
   - Verify every embedded image path exists before building—never ship broken links or placeholder boxes.
5. **Visual QA on the rendered document:**
   - Check archive integrity (`unzip -t report.docx`).
   - Convert to PDF and render page previews when LibreOffice (`soffice --headless --convert-to pdf`) + `pdftoppm -png` are available, then visually inspect pages for clipped/unreadable figures, overlapping legends, orphaned headings, broken table wrapping, or awkward page breaks. Inspecting standalone images alone misses Word-insertion scaling and pagination defects.
