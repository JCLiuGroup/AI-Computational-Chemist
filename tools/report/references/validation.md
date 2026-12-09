# Report & Response Readiness Checks

> Load this when: verifying that a drafted `.docx` report or peer-review response package is scientifically honest, traceable, and visually ready for author review.

Apply the checks relevant to the deliverable's scope—not every report needs every analysis type.

## Evidence & Scientific Rigor

- **Mode & outcomes explicit:** report mode (`stage-synthesis` vs `final`) is clear; `addresses`, `contradicts`, `inconclusive`, and `needs-follow-up` outcomes are distinguished with equal prominence.
- **No proxy promotion:** claims backed only by weaker proxies, exploratory models, or smoke tests are labeled as limitations—never written as settled confirmation.
- **Thermochemistry check:** claims at elevated temperature, finite pressure, catalytic operating conditions, defect formation, or electrochemical potential either include `G(T,p)` / CHE corrections (`knowledge/thermochemistry-and-free-energy.md`, `knowledge/surface-thermodynamics.md`) or explicitly disclose electronic-only `E` and why it suffices (never call electronic `E` a Gibbs free energy).
- **Electronic-structure check:** claims about oxidation state, orbital hybridization, band-edge shifts, or charge transfer are backed by discriminating observables (`knowledge/electronic-structure.md`), not an isolated Bader number or bare isosurface.
- **Full-system backing:** claims about a multi-component/promoted system include that system's evidence rather than only simplified sub-models (or state the ablation boundary explicitly).
- **Derived references & scatter:** derived chemical potentials (e.g. `μ_O` from `H2O/H2` or `CO2/CO`) show defining reaction, formula, and numeric substitution; unexpected scatter across supposedly similar configurations (`≳1 eV`) was re-verified before reporting.
- **Site identity:** defect/vacancy/adsorption energies name the exact site/orientation (e.g. bridging vs in-plane O) rather than an unlabeled average.

## Energies, Tables & Provenance

- Scientific comparisons use **relative energies** with explicit **reference states**, **units**, and **sign conventions**.
- Every Figure and Table maps to its raw source directory (`calc/...`) via caption or a calculation-directory index table.
- All compared quantities share a verified method baseline, or every deviation is explicitly disclosed.

## Figures & Delivered `.docx` Integrity

- Figures use final converged geometries (`CONTCAR`/equivalent) for relaxed claims, legible typography/contrast at inserted width, matching panel labels/colors/state names across figure, table, and caption, and no legends/colorbars covering data (`knowledge/scientific-visualization.md`).
- Archive passes `unzip -t report.docx` and rendered pages were visually inspected (no blank/clipped images, broken tables, or awkward page breaks).
- No unfilled placeholders (`TODO`, `XXX`, `[DECIDE]`, `<fill>`) remain (populated `AUTHOR_INPUT_NEEDED[...]` blocks are expected in author-review drafts for real unresolved forks).
- Deliverable is handed off explicitly as an **author-editable draft** with a concise summary of scope, files produced, validation checks, and open limitations/decisions.
