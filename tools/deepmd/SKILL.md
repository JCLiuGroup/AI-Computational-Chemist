---
name: deepmd
description: DeePMD-kit and Deep Potential Molecular Dynamics workflows. Use for dpdata dataset conversion from VASP/CP2K, DeepMD input.json setup, dp train/freeze/compress/test, DP descriptor PCA/t-SNE dataset-distribution visualization, DP model deviation, and LAMMPS DPMD deployment.
---

# DeePMD-kit / DPMD

## Required inputs

- Filtered, converged DFT/ab-initio labels with one consistent method fingerprint.
- Production target: composition, phases, defects/interfaces, thermodynamic range, reactive/diffusive events, and target observables.
- Element order (`type_map`), split policy, training resources (`~/.cluster-agents.md`), and deployment engine (`tools/lammps/SKILL.md`).

## Route map

| Need | Load or run |
|---|---|
| tool-agnostic MLP dataset design, splitting, active learning, and MD sampling physics | `knowledge/machine-learning-potentials.md`; `knowledge/molecular-dynamics.md` *(check before setup)* |
| `dpdata` conversion, `input.json` template, `dp train/freeze/compress/test`, LAMMPS DPMD & MSD | `references/running.md` |
| reading `lcurve.out`, `dp test` reporting, model-deviation thresholds (`0.05–0.20 eV/Å`), stability checks | `references/validation.md` |
| optional DPA1/descriptor PCA & t-SNE dataset-coverage maps (`eval_descriptor()`, `set.*` shards) | `references/dataset-embedding.md` |
| diagnose training, data, `type_map`, compression, or MD failures | `references/errors.md` |
| submit training/deployment jobs | `tools/hpc-submit/SKILL.md` |

## Guardrails

- Treat `type_map` order as a strict interface contract across `dpdata`, `input.json`, and LAMMPS (`atom type 1` = `type_map[0]`).
- Parse `lcurve.out` by **header column names**, never fixed indices (columns shift when validation or virial loss is toggled).
- Always freeze to a fresh model filename (or explicitly replace `graph.pb`) after retraining so `dp test` and LAMMPS never evaluate a stale checkpoint.
- Validate on trajectory/group-held-out `dp test` splits, subgroup residuals, physics checks, and short MD stability—never training error or PCA plots alone.
