# Scientific Visualization and Figure Choice

> Covers: choosing appropriate tools and minimum quality standards for computational-chemistry figures, including atomistic structure renders, volumetric charge-density figures, molecular wavefunction-style plots, and numerical plots.

Tool-agnostic figure strategy. Use this before making a figure for a report, SI, response letter, or manuscript-style comparison. The goal is not to make a quick screenshot; it is to choose a rendering path that preserves the scientific object, makes the visual claim auditable, and records enough parameters to reproduce the figure.

## Default tool choices

| Figure target | Preferred path | Why |
|---|---|---|
| atomistic structure, slab, cluster, trajectory frame | OVITO Python, usually Tachyon renderer | good camera control, CPK/ball-and-stick styles, bonds, colors, headless rendering |
| quick structure orientation check | ASE direct PNG writer | fast side/top/isometric previews before final styling |
| charge-density difference, spin density, ELF, PARCHG, CHGCAR-like fields | PyVista + pymatgen for scripted renders; VESTA for interactive inspection | reproducible isosurfaces/slices, fixed camera, batch comparison |
| DOS, bands, free-energy diagrams, volcano plots, kinetic maps | Matplotlib or the domain tool output post-processed with Matplotlib | full control of axes, units, labels, legends, and styles |
| molecular orbitals, NCI/IRI/ELF/AIM-style molecular analyses | Multiwfn (fields/analysis) + VMD for isosurface rendering | the molecular wavefunction-analysis stack; see `tools/gaussian/references/postprocessing-multiwfn.md` |
| COHP/COOP bonding plots | LOBSTER outputs + Matplotlib; interpretation in [bonding-analysis.md](bonding-analysis.md) | see `tools/vasp/references/lobster.md`; sign conventions and energy zero must be explicit |

## Figure quality floor

Every scientific figure should have a stated source, a reproducible script or workflow, and a nonblank output check. A generated image is not usable until it has been visually inspected for framing, orientation, color meaning, and whether the shown object actually supports the claim.

Minimum records:

- source structure/data path and how it was produced;
- software path and version, or module/environment name;
- camera/view, projection, image size, and frame number when relevant;
- atom colors, radii, bond cutoffs, isovalues, color limits, or plotting ranges;
- sign convention for density differences, spin channels, COHP vs `-COHP`, and energy zero;
- whether the output is exploratory, SI-ready, or publication-ready.

## Atomistic structure figures

For slabs, clusters, defects, adsorbates, and trajectory frames, prefer OVITO over ad hoc screenshots. Use CPK-filled views for compact structural identity and ball-and-stick views when connectivity is the point. Bonds are figure parameters, not proof of bonding; report pairwise cutoffs when using generated bonds.

Practical routing:

- first make a quick ASE side/top/isometric PNG if orientation is uncertain;
- use OVITO CPK for filled atomic-sphere figures;
- use OVITO + `CreateBondsModifier` with pairwise cutoffs for ball-and-stick;
- use Tachyon renderer for reproducible headless images;
- inspect whether the surface normal, adsorbate, defect, or active site is actually visible.

Avoid default viewer screenshots for final figures unless the exact view and style are recorded. Do not let atom labels, oversized radii, or arbitrary bonds hide the chemically important region.

Use the structure that actually supports the result. For a relaxed VASP model, render
final `CONTCAR` or a documented copy, not the initial `POSCAR`; initial or diagnostic
views are useful when labeled as such. Orthographic **top + side** views often reveal
surface sites and layer geometry clearly (`tools/ovito/references/structure-rendering.md`),
but choose the projection and number of views for the scientific point.
Perspective can clarify a 3D arrangement; do not infer quantitative distances from
its apparent scale. A top-left/side-right `(a)`/`(b)` arrangement is one useful layout,
not a universal requirement. Crop empty vacuum when it is irrelevant, preserving any
cell boundaries or artifacts needed to assess the claim.

## What humans read: relative energies and data-on-the-structure

These are adaptable presentation suggestions; `tools/report/references/validation.md`
helps review the evidence and readability.

- **Use relative energies for scientific comparisons.** Adsorption/binding energies,
  reaction energies (ΔE/ΔG), and barriers need explicit units and reference states
  (gas-phase molecule, clean slab, bulk metal, or the appropriate μ reservoir).
  Labeled raw totals may accompany reproducibility data, but are not standalone conclusions.
- **Show quantities where their spatial context matters.** Property coloring, a colorbar,
  and a few decisive atom labels can explain site-specific charges or bond lengths
  (e.g., via OVITO `ColorCodingModifier`). Use a table or numerical plot when it answers the question
  more clearly; not every quantitative claim needs a structure panel.
- **Keep element identity clear when coloring by a property.** Use a same-view plain
  companion, readable atom labels, or a key. For paired comparisons, match the camera,
  projection, crop/zoom, and labeling so visual differences are interpretable.
- **Combine structure, charge, and electronic evidence when useful.** Spatial maps beside
  relevant PDOS can connect an electronic argument, but choose panels that discriminate
  the actual claim. Neither an isosurface nor a charge color map alone proves charge
  transfer or oxidation state (`electronic-structure.md`).

## Volumetric and density figures

For `CHGCAR`, `CHGDIFF`, `PARCHG`, `ELFCAR`, spin density, and VASPKIT-generated CHGCAR-like files, use the VASP volumetric visualization workflow ([tools/vasp/references/volumetric-visualization.md](tools/vasp/references/volumetric-visualization.md)) rather than generic structure rendering. PyVista is the scripted route; VESTA is useful for manual inspection and final tuning.

Rules:

- define the density mathematically, e.g. `Delta rho = rho(combined) - rho(fragment A) - rho(fragment B)`;
- use equal positive and negative isosurface magnitudes unless a documented reason exists;
- record isovalue, colors, opacity, camera, and whether projection is orthographic;
- for 2D slices, record atom indices defining the plane, interpolation, and color clipping;
- never infer charge-transfer magnitude from an isosurface alone; pair it with Bader/DDEC, PDOS, work function, spin density, or COHP as appropriate.

## Numerical plots

For line plots, bar charts, maps, and phase diagrams, use Matplotlib or a domain tool that exports data cleanly. The scientific standard is axis clarity, not decoration.

Requirements:

- axis labels include quantity and units;
- energy zero/reference state is explicit;
- temperature, pressure, coverage, descriptor, or normalization is stated when relevant;
- comparison series use consistent color and marker semantics;
- raw points are preserved when fits, envelopes, or smoothed curves are shown.

## Molecular visualization path

For molecule-centered orbital, electrostatic potential, AIM, NCI/IRI, ELF, or weak-interaction figures, use Multiwfn (`tools/gaussian/references/postprocessing-multiwfn.md`) and keep it separate from atomistic OVITO rendering. Multiwfn generates the molecular scalar fields and analysis outputs; VMD is often used for isosurface rendering and molecular-style presentation.

Until then, record the intended analysis type, input wavefunction/density file, functional/basis, isovalue, color convention, and renderer. Do not mix molecular orbital-style figures with periodic charge-density figures without stating the different reference and file conventions.

## Publication composition, layout, and visual QA

Before writing plotting code, state in one sentence what scientific point the figure must show and which panels carry primary evidence vs supporting context. Do not add panels merely to fill a grid.

| Goal | Typical panel pairing | Key trap to avoid |
|---|---|---|
| Structure / model identity | Orthographic top + zoomed side view; active site & cell/coverage noted | Showing property plots before the reader knows the atomistic model |
| Relative stability / binding | Relative energy plot (`E_ads`, `ΔE`, `ΔG`) + representative structures | Comparing raw total energies or hiding the reference state |
| Electronic structure | Structure with labeled atoms + charge/Bader/CDD map + DOS/PDOS, COHP, ELF, spin, or work function | Using Bader or CDD alone to claim oxidation state or deep-trap mechanism |
| Reaction pathway / electrocatalysis | Energy/free-energy profile (thick horizontal plateaus + thin sequence connectors) + key intermediate/TS structures + TS/NEB verification | Drawing smooth curves without an MEP/IRC, or mismatching state names across figure/table/caption |
| MD / MLP-driven MD | Decisive MD observable (RDF, MSD, contact survival, diffusion) + concise MLP QA (lcurve, held-out parity/residuals, coverage) + snapshots | Burying the scientific MD answer inside an oversized training-QA grid |
| Screening / benchmark | Ranked metric or parity/residual plot + representative hits and failures | Showing only winners while hiding failures or uncertainty |

Layout, sizing, and readability rules (design at final inserted width and inspect the exported file at that scale):

- **Starting widths:** single-column `3.3–3.6 in` for 1–3 simple plots; double-column `6.5–7.2 in` for multi-panel figures (4+ panels, structure+plot composites, shared colorbars). Give primary observable panels more visual weight than supporting context panels.
- **Typography:** clean sans-serif (Arial/Helvetica-compatible), ~`7 pt` body/axis/tick/legend text (`6 pt` floor), bold lowercase panel labels `(a)`, `(b)`, ... (~`8 pt`) placed consistently outside data.
- **Legends & colorbars:** avoid repeating identical legends across subplots—use direct labels, one shared legend, or a dedicated legend panel. Place legends/colorbars outside heatmaps, charge-density maps, and raster structure renders (an inset is fine only in genuinely empty high-contrast space). Share one colorbar across comparable field/charge maps.
- **Contrast & color discipline:** white outer canvas (`#ffffff`) blends cleanly into Word/`.docx` reports; use dark backgrounds only for dark image/structure plates with clear gutters. Keep colors consistent for the same species/method across panels; use perceptually ordered colormaps for scalar fields and diverging colormaps (e.g., red–white–blue on a symmetric range) for signed quantities (`Δρ`, spin, charge), never rainbow maps. Remove top/right spines, export editable vector `PDF`/`SVG` plus high-DPI `PNG` previews, and move long formulas into captions rather than crowding axes.
- **Visual QA before insertion:** check at intended report width for clipped axes, colliding ticks, tiny/low-contrast text, legends/colorbars covering data or active sites, and panel-to-caption mismatches. Fix crowding in order: widen/re-proportion canvas → enlarge primary panel → share legends → move notes to caption → shorten/wrap labels → split into main + SI figure (never shrink text to illegibility).

## Common failure modes

- using a quick screenshot as a final structure figure;
- choosing global bond cutoffs that create unphysical metal-metal or adsorbate-support bonds;
- omitting the density sign convention or showing unequal isosurfaces without explanation;
- plotting spin-down as negative without saying it is a visualization convention;
- changing camera, isovalue, or color scale across a comparison series;
- reporting a visually attractive figure without the underlying validated calculation provenance.
