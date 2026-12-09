# Peer-Review Computational Response Guide

> Load this when: working from a manuscript, SI, and reviewer reports to triage computational comments, maintain method comparability, validate against each reviewer's bar, and draft response-letter/SI material.

```text
Ingest manuscript/SI/reviews/archive -> Establish method baseline -> Triage comments & audit directness
  -> Execute & validate against reviewer bar -> Escalate contradictions or draft response package
```

## 1. Full-PDF Ingestion (Never Filter Unread Pages)

Extract full text with page breaks preserved (`pdftotext -layout manuscript.pdf manuscript.txt`, `si.pdf`, `reviews.pdf`, or `pypdf`/`pdfplumber`).

- **Read every reviewer comment in full before triage.** Comments on error bars, independent replicas, vacuum thickness, dipole corrections, force fields, thermostat settings, or figure clarity routinely omit words like "DFT" or "simulation"—never use a narrow regex (`grep DFT|VASP`) as a filter that skips unread pages.
- Inspect the manuscript and SI Methods sections directly before classifying a manuscript as experimental-only; a no-hit keyword search does not prove absence of computational methods.
- Assign stable atomic IDs (`R1.C1`, `R1.C2`, `R2.C1`, ...) with reviewer, page number, and verbatim quote, and keep those IDs consistent through notes, calculations, figures, response letter, and revision changelog.
- If a PDF is scanned or extraction garbles equations/tables, inspect page images explicitly rather than working from a partial read.

## 2. Method Baseline (Comparability Fingerprint)

Record the computational baseline and its provenance before running new jobs:

- **Origin & mode:** tag as `manuscript-derived`, `source-paper-derived`, `related-literature-derived`, `designed`, or `mixed`, and declare `reproduction` (original structures/inputs available) vs `exploration` (rebuilt structures or assumed settings).
- **Inputs outrank prose:** when original calculation inputs exist, they override Methods prose; unknown settings remain `unknown` rather than being invented.
- **Comparability:** new response calculations must match the manuscript's physical knobs (functional, pseudopotentials/basis, cutoff, k-density, `+U`, dispersion, solvation, reference states). Record, justify, and disclose any deliberate deviation before execution (a `method-challenge` comment may intentionally benchmark an alternative setting).
- For purely experimental manuscripts with no prior calculations, anchor the smallest credible model to the experimental characterization and disclose model–experiment boundaries.

## 3. Comment Triage & Directness Audit

Read all comments first so models, references, and calculations are planned once and reused across comments. Route each atomic `R#.C#` item:

| Route | Meaning |
|---|---|
| `compute-new` | New calculation needed (consult `knowledge/` + matching `tools/<engine>/`). |
| `reanalyze` | Existing archive/outputs can answer it directly. |
| `method-challenge` | The computational method itself is questioned → controlled representative benchmark. |
| `add-figure` | Existing evidence needs a new/revised figure or table (`knowledge/scientific-visualization.md`). |
| `text-only` | No computation needed → hand back to authors. |
| `needs-human-decision` | Ambiguous, infeasible, strategic, or out of scope → present options, evidence, and cost. |

**Directness audit (critical anti-proxy check):** Before running jobs for a comment, verify:
1. What exact observable would satisfy the reviewer, and what result would falsify the manuscript claim?
2. Does the planned calculation measure that exact quantity (`exact-question`), or only an easier proxy (`adjacent-question-risk`, e.g., a 2-atom dilute cell for experimental clustering statistics, static `ΔE` for a kinetic/free-energy claim, or a bare Bader charge for a deep-trap mechanism)?
3. Is the cell size, composition, trajectory length, and replicate count credible for the asked question?

If only a proxy is computationally feasible, flag `adjacent-question-risk` explicitly before execution and scope the eventual response honestly rather than presenting a proxy as proof. Confirm the shared calculation plan before launching expensive HPC batches (in explicitly requested autonomous mode, record the documented plan and proceed).

## 4. Reviewer-Bar Validation & Contradiction Handling

Technical convergence is necessary but does not answer the reviewer. Judge each scientifically validated result against its comment's satisfaction criterion:

- **`addresses`** — valid evidence satisfies the criterion and supports a response.
- **`contradicts`** — evidence undermines a manuscript claim. **Scientific correctness outranks reviewer appeasement.** In interactive mode, pause immediately and present options before drafting around that claim; in autonomous mode, record the contradiction prominently in the draft with an `AUTHOR_INPUT_NEEDED[...]` decision block rather than softening or hiding it.
- **`inconclusive`** — evidence cannot decide the criterion; propose a bounded follow-up or an explicit limitation.
- **`needs-follow-up`** — specific missing calculation/validation blocks a supported answer; do not present it as resolved.

## 5. Response Package Structure (Draft-Only Handoff)

Adapt filenames and layout to the requested deliverable (`response-letter.docx`/`.md`, `cover-letter.md`, `revision-changelog.md`, `report.docx` / SI material):

- **Point-by-point response block** (one per comment in reviewer order):
  1. Stable `R#.C#` ID and **exact verbatim quote** (never replace the quote with a paraphrase).
  2. What was calculated or reanalyzed, with one-line method baseline or disclosed deviation.
  3. Result with units, reference states, validation status, provenance path, and interpretation no broader than the evidence.
  4. Exact manuscript/SI change (section, figure/table, caption) and status (`addressed` / `partially addressed` / `inconclusive` / `contradicts` / `author decision required`).
- **Revision changelog table:** `Comment ID | Manuscript/SI location | Change | Evidence/Directory`.
- **High-level cover letter:** summarize major revisions without duplicating every point-by-point block.
- **`AUTHOR_INPUT_NEEDED[R#.C#-topic]` block** (use only for contradictions, strategic ambiguity, optional expensive work, or author-only wording/metadata—never for routine paths or commands):
  state `Decision needed`, numbered `Options` with consequences, `Recommended` option with reason, and `Blocking` section/claim.
