# Machine-Learning Potentials: Concepts, Data, Validation, Program Families

> Covers: tool-agnostic MLP principles, dataset design, symmetry and locality, validation, active learning, and how major MLP program families differ.

Machine-learning potentials map atomic structures to energies and forces so molecular dynamics can run near the speed of classical force fields while trying to reproduce a chosen quantum-mechanical labeling method. They are interpolation models over a training distribution, not universal replacements for DFT.

## What an MLP learns

Most atomistic MLPs write the total energy as a sum of local atomic contributions:

```text
E_total = sum_i E_i(environment_i)
F_i = -dE_total / dR_i
```

The model must respect:

- Translation invariance: shifting the whole cell changes nothing.
- Rotation invariance/equivariance: energy is unchanged by rotation; vector/tensor quantities rotate correctly.
- Permutation invariance: exchanging atoms of the same element changes nothing.
- Locality: each atom sees neighbors inside a cutoff; long-range electrostatics, charge transfer, and magnetism need special treatment or separate validation.

For MD, forces are as important as energies because they determine trajectories. A model with acceptable energy error but poor forces is usually not usable for production MD.

## Dataset design

The dataset defines the model's domain. Cover:

- compositions and atom types.
- phases, surfaces, defects, interfaces, adsorbates, and charge states relevant to the target.
- temperature/pressure/strain range.
- distorted and transition-like structures, not only relaxed minima.
- rare events or diffusion pathways if the production question depends on them.

One dataset should have one label method fingerprint: functional, pseudopotentials/basis, k-point policy, cutoff, Hubbard U, spin, dispersion, solvation, SCF thresholds, and stress convention. Mixing inconsistent DFT settings usually appears as irreducible error or energy offsets.

For DeePMD-style initial datasets, choose the amount of labeling from target-domain
diversity, temporal correlation, held-out performance, and relevant physics checks,
not a universal frame minimum. Count filtered converged labels separately from raw
AIMD steps and independent trajectories. A small, well-covered domain is not
necessarily a pilot; a large correlated dataset is not necessarily production-ready.
State the supported use and limitations from evidence rather than frame count alone.

Split data before training:

- Training set: parameter optimization.
- Validation set: model selection and early stopping.
- Test set: final model report only.

For correlated trajectories, use source/trajectory groups or temporal blocks with
appropriate separation rather than randomly distributing adjacent frames. Keep the
final test set out of tuning and data selection. Never report training error as model quality.

## Validation hierarchy

Regression metrics are necessary but insufficient:

1. Held-out energy/force/stress errors.
2. Parity plots split by composition, temperature, phase, and data source.
3. Physics checks: lattice constants, equation of state, defect/surface/adsorption energies, barriers, RDF/MSD trends, or phonons, depending on the use case.
4. Short MD stability checks: no atom loss, no unphysical reactions, acceptable energy drift in NVE where applicable.
5. Optional in-distribution monitoring: committee/model-deviation or uncertainty estimates during open-ended exploration or high-risk extrapolation checks.

High uncertainty or high model deviation means the simulation has left the training distribution. Treat those frames as candidates for labeling, not as production data.

## Dataset distribution visualization

A low-dimensional coverage map can help inspect diverse sources, overlap, or gaps after
initial training or when considering new labels. Use it when that diagnosis is useful,
not as a mandatory milestone. The scientific question is whether the data cover the
structures relevant to production; a projection alone cannot establish that coverage.

Common feature choices:

- Raw flattened coordinates: quick, but often dominated by atom count, cell size, and coordinate origin.
- Hand descriptors: coordination numbers, pair distances, composition, volume, energies, force norms, and temperature/source metadata.
- Learned descriptors: embeddings from a short-trained MLP descriptor, such as a DeePMD DPA1 descriptor extracted with `eval_descriptor()`. These often separate chemically meaningful environments better than raw coordinates.

Dimensionality reduction methods:

- PCA: linear, reproducible, fast, and usually easiest to interpret for dataset coverage.
- t-SNE/UMAP: nonlinear and visually useful, but sensitive to hyperparameters and random seed; use as supplementary diagnostics.

Interpretation guardrails:

- A cluster map suggests similarity/coverage, not model accuracy or split independence. Interpret it alongside held-out errors and physics checks; use model deviation where helpful.
- A sparse island can be either an outlier to remove or an essential rare environment to keep; inspect representative structures.
- Audit source records, temporal correlation, and duplicates directly; overlap or separation in a projection is not proof of independent sampling.
- Keep source, composition, temperature, defect/surface class, and active-learning labels. Use training/validation maps to guide new labels; if final-test maps guide revisions, reserve fresh independent final-test evidence.

## Active learning loop

Active learning is optional, not a mandatory first response. A practical bootstrap for
many DeePMD projects is to label several plausible initial models and thermodynamic
conditions with one consistent DFT fingerprint. Add informative configurations as
held-out errors, target physics, or deployment stability reveal coverage gaps. Use
committee or DP-GEN-style active learning for open-ended exploration, gaps that are
hard to sample efficiently, or requested uncertainty-guided data selection.

```text
train committee -> explore with MD/structure search -> detect uncertain frames
  -> label selected frames with DFT -> retrain -> repeat
```

The loop stops when the exploration conditions relevant to the target produce few or no high-uncertainty frames and the model passes physics checks. DP-GEN is the canonical implementation for DeePMD-style concurrent learning, but the logic applies to MACE, NequIP, NEP, and other MLPs.

## Program families

| Program/family | Core idea | Typical strengths | Watch-outs |
|---|---|---|---|
| DeePMD-kit / DP | Deep Potential local descriptors with embedding and fitting networks; strong LAMMPS and DP-GEN ecosystem | production DPMD, large-scale MD, active learning, model deviation | strict `type_map`; training distribution is critical; long-range effects need special handling |
| MACE | higher-order equivariant message passing / ACE-like body-order view | high accuracy and data efficiency; foundation models (`mace-mp`) and fine-tuning workflows | record exact foundation checkpoint/license; keep isolated-atom `E0s` consistent with labeling DFT; watch for catastrophic forgetting on fine-tuning; export for LAMMPS (`tools/lammps`) only after held-out & physics checks |
| NequIP / Allegro | E(3)-equivariant graph neural networks; Allegro focuses on local equivariant interactions | data-efficient high-accuracy potentials | GPU/memory cost; deployment build compatibility |
| GPUMD / NEP | neuroevolution potential integrated with GPU MD | very fast GPU MD and thermal transport workflows | separate file formats and training controls; best treated as its own tool |
| LASP | atomistic simulation platform with neural-network potentials and global optimization workflows | reaction/path/search workflows in the LASP ecosystem | licensing/environment details and input formats differ from open MLP stacks |
| GemNet-OC | directional message passing model developed around Open Catalyst datasets | catalyst benchmark performance and pretrained OC models | primarily OC ecosystem/model training; deployment as general MD potential needs care |
| EquiformerV2 | equivariant transformer architecture used in Open Catalyst models | strong universal/foundation model behavior for catalysis/materials screening | expensive inference/training; fine-tuning and deployment workflows differ from MD engines |

This file is the common science layer. Program-specific operation belongs in `tools/<program>/`, because commands, data formats, model packaging, LAMMPS/ASE interfaces, and failure modes differ substantially.

## Diffusive/Transport DPMD Practice

For diffusion, transport, electrolyte, interface, or high-temperature DPMD simulations:

- Train on structures at or above the target production temperatures, not only low-temperature minima.
- Include vacancies, defects, disorder, interfaces, distorted hopping environments, and
  other transport bottlenecks when relevant.
- Use unwrapped coordinates and equilibrated production segments for MSD.
- Compute diffusion coefficients from the long-time MSD slope, with dimensionality correction.
- Fit activation barriers from multiple temperatures.
- Compare short DFT/AIMD references to DPMD for RDF, local coordination, and diffusion trend before using long DPMD trajectories for claims.

## Reporting checklist

Always state:

- labeling code and DFT settings.
- data sources, frame counts, compositions, and split protocol.
- model program/version and key architecture/cutoff settings.
- held-out errors with units.
- physics validation checks.
- MD ensemble, timestep, temperature/pressure, equilibration cut, production length, and uncertainty estimate.
