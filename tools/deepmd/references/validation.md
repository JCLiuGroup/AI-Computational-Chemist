# Validating DeePMD Models

> Load this when: reading `lcurve.out`, interpreting `dp test`, deciding if a DP model may drive production DPMD, or setting model-deviation thresholds.

## Evidence for the intended use

Decide what the model must predict and over which domain, then choose checks that
probe those demands. Count frames, but judge data adequacy from independent coverage,
useful held-out errors, and target physics. There is no universal label-count minimum:
more correlated frames from one basin do not establish transfer to new environments.

| Evidence | Practical check |
|---|---|
| Target-domain coverage | Compositions, phases, defects/interfaces, volume/strain, temperatures, and relevant migration/reaction events are represented. Record source diversity and temporal correlation, not just total frames. |
| Independent held-out regression | Run `dp test` outside training data. Use source/trajectory/group or blocked splits for correlated samples; reserve a final test set independent of tuning. |
| Learning curve | Inspect training/validation energy and force errors versus step and learning rate. A large gap can reflect overfitting or a distribution shift; inspect sources before choosing a fix. |
| Subgroup errors and residuals | Report energy per atom, force errors, bias, and important error tails by useful phase, species, temperature, source, or event subgroup. A global average can hide a small but decisive failure population. |
| Target-observable physics | Compare relevant DFT references: lattice/volume or equation of state, defect/adsorption/reaction energies, migration barriers, or overlapping AIMD structural/transport trends. Choose checks tied to the intended claim. |
| Deployment stability | Test the actual frozen/compressed model in short NVE or weakly thermostatted runs across the intended conditions. Inspect energy drift, structure/chemistry, volume/pressure, and atom loss; separate timestep/interface problems from potential errors. |
| Optional coverage map | Descriptor PCA can suggest missing regions or suspicious split overlap. Check provenance and duplicates directly; a 2D map proves neither accuracy nor split independence. |
| Optional extrapolation monitor | A DeePMD committee can help select new labels in active learning or high-risk exploration; low model deviation is not proof of correctness. |

Regression starting points:

- Energy RMSE: roughly `1-5 meV/atom` can be a useful target for demanding work.
- Force RMSE: roughly `50-100 meV/A` is a starting range; calibrate to the force scale and observable.
- Parity/residual plots: look for systematic curvature, phase-specific bias, high-temperature failures, and event-specific outliers.

These are not universal pass/fail laws. The real criterion is whether the model
reproduces the DFT-level observable with useful accuracy in the stated domain. Short
stable trajectories alone cannot establish rare-event fidelity or converged transport.

## Reading `lcurve.out`

Columns are typically:

```text
step rmse_val rmse_trn rmse_e_val rmse_e_trn rmse_f_val rmse_f_trn lr
```

Use it to detect:

- Undertraining: both training and validation errors still falling.
- Overfitting: training error keeps falling while validation error stalls or rises.
- Bad labels: noisy validation spikes, high force error floor, or inconsistent per-system offsets.
- Learning-rate issues: NaN or early divergence at high starting LR.

Do not report model quality from training error. Use held-out `dp test` and state the dataset path, frame count, and DFT settings.

## `dp test` reporting

Run:

```bash
dp test -m graph.pb -s ./test_data -n 0 -d detail_file
```

Report:

- model path/version and whether compressed; test the model actually deployed.
- raw and filtered DFT-labeled counts by source and split, with trajectory/grouping,
  stride, and split policy so temporal correlation and leakage can be assessed.
- test data paths, frame counts, compositions, and temperature/structure/event coverage.
- `Energy RMSE/Natoms` in eV/atom or meV/atom and `Force RMSE` in eV/A.
- virial RMSE if pressure/stress is part of the target.
- errors, bias, and relevant tails by useful subgroup, with subgroup counts; compare
  important relative energies/barriers rather than relying only on total-energy RMSE.

Keep detail files traceable to each source/system; use distinct detail prefixes when
running separate tests. Validation data can guide model selection; a true final test
set stays out of training, tuning, and data selection. If test results or a test PCA
map drive another revision, treat them as development evidence and reserve fresh
independent evidence for the final evaluation.

## Scientific readiness and provenance

State the model's supported domain, held-out subgroup performance, target-observable physics/stability evidence, and remaining limitations directly. Use an exploratory or limited-use label whenever key physical evidence is missing, not simply because a dataset is small or an optional plot is absent. Conversely, clean learning curves and parity plots do not rescue poor physics, leakage-contaminated splits, or stale-model evaluation (always verify that the frozen/compressed model tested and deployed matches the intended trained checkpoint).

When plotting `lcurve.out`, read column names from the header line rather than assuming a fixed column count (DeePMD omits validation columns when no validation set is configured and adds virial columns when virial loss is enabled). Keep model paths, label DFT settings, split provenance, test commands, and failure cases alongside the diagnostics.

## Model Deviation

Use this when the user asks for active learning/concurrent learning, when DPMD is being
used to explore unknown phase space, or when held-out/physics checks suggest serious
extrapolation risk. It is not the default way to build the initial dataset because
training four comparable models is usually slower than adding targeted AIMD labels from
different initial structures and temperatures.

Train at least four models with identical data/settings but different random seeds. In LAMMPS:

```text
pair_style deepmd graph0.pb graph1.pb graph2.pb graph3.pb out_file md.out out_freq 100
pair_coeff * *
```

DP-GEN-style force-deviation starting points:

| Max force deviation | Interpretation |
|---|---|
| `< 0.05 eV/A` | usually trusted |
| `0.05-0.20 eV/A` | candidate region for DFT labeling |
| `> 0.20 eV/A` | unreliable/extrapolative |

Tune thresholds for the chemistry, force scale, temperature, and target observable. A high-deviation frame is not scientific data; it is a candidate for labeling and retraining.

Without a committee, assess held-out errors by source/temperature/model family and
important event subsets, short DPMD stability, and relevant physics comparisons. A few overlapping AIMD-vs-DPMD comparisons of RDF, coordination, diffusion trend, or local environments help test the intended use; neither a committee nor a coverage map replaces this evidence.

## Diffusive/Transport DPMD Checks

For diffusion, transport, or high-temperature DPMD, check:

- The diffusing species and host/solvent/interface environment remain chemically
  sensible before interpreting MSD or transport observables.
- The production temperature range is covered by training data from AIMD at multiple
  temperatures or, when explicitly requested, active-learning exploration.
- MSD is computed from unwrapped coordinates after equilibration.
- Diffusion coefficients use the correct dimensionality: 3D `/6`, 2D `/4`, 1D `/2`.
- Activation barriers are fitted from multiple temperatures, not one trajectory.

When DPMD is used to extend AIMD length scales, compare a short overlapping AIMD/DPMD
segment where possible: RDF, MSD slope trend for the target species, and representative
local environments.
