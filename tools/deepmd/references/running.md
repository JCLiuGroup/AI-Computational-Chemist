# Running DeePMD Workflows

> Load this when: preparing DeepMD datasets, writing `input.json`, training/freezing/compressing/testing a DP model, or deploying it in LAMMPS.

## Label filtering & `dpdata` conversion

Keep one consistent DFT method fingerprint across all chunks (`knowledge/machine-learning-potentials.md`). Filter out unconverged SCF steps and numerical artifacts before conversion (inspect force outliers before discarding—rare reactive/barrier frames may be essential), and split correlated AIMD trajectories by trajectory, source, or separated temporal blocks—not random frame shuffles.

Single VASP or CP2K trajectory:

```python
import dpdata

data = dpdata.LabeledSystem("OUTCAR", fmt="vasp/outcar")
data.to_deepmd_npy("training_data")
```

CP2K trajectory:

```python
import dpdata

data = dpdata.LabeledSystem("aimd", fmt="cp2k/aimd_output")
data.to_deepmd_npy("training_data")
```

Combine multiple VASP trajectories:

```python
import dpdata

data600 = dpdata.LabeledSystem("./600/OUTCAR", fmt="vasp/outcar")
data1400 = dpdata.LabeledSystem("./1400/OUTCAR", fmt="vasp/outcar")
data600.append(data1400)
data600.to_deepmd_npy("all_data")
```

Choose the split before training. For correlated AIMD/relaxation data, split by
trajectory, source, structural family, or temporal blocks with a suitable separation
buffer, rather than distributing adjacent frames randomly. Keep duplicates and related
configurations together. Match the split to the intended claim: interpolation within
known conditions versus transfer to a new phase, temperature, or source.

Random frame splitting is appropriate only for effectively independent samples. In the
example below, `OUTCAR` is the remaining train/validation pool **after** an independent
final test set has been reserved elsewhere; it is not a three-way split of a raw
correlated trajectory. Use validation for model selection and keep the final test set
out of training, tuning, and data-selection decisions.

```python
import numpy as np
import dpdata

data = dpdata.LabeledSystem("OUTCAR", fmt="vasp/outcar")
nframes = len(data)
rng = np.random.default_rng(20240620)
idx_val = rng.choice(nframes, size=max(1, int(0.1 * nframes)), replace=False)
idx_train = np.array(sorted(set(range(nframes)) - set(idx_val)))

data.sub_system(idx_train).to_deepmd_npy("training_data")
data.sub_system(idx_val).to_deepmd_npy("validation_data")
```

For multiple converted `deepmd/npy` folders, count filtered labeled frames before
splitting/training; this is an inventory, not a readiness threshold:

```python
import dpdata

systems = [
    "data/model_A_600K",
    "data/model_A_1000K",
    "data/model_B_600K",
    "data/model_B_1000K",
]
nframes = sum(len(dpdata.LabeledSystem(path, fmt="deepmd/npy")) for path in systems)
print(f"filtered DFT-labeled frames: {nframes}")
```

DeepMD npy layout to inspect when debugging:

| File | Meaning |
|---|---|
| `set.000/box.npy` | cell matrices |
| `set.000/coord.npy` | atomic coordinates |
| `set.000/energy.npy` | total energies |
| `set.000/force.npy` | atomic forces |
| `set.000/virial.npy` | virials, if present |
| `type_map.raw` | element names in type order |
| `type.raw` | atom type index for each atom |

For VASP-derived data, keep the element order consistent with POSCAR and `type_map.raw`. In LAMMPS, atom type 1 corresponds to the first element in `type_map`, atom type 2 to the second, and so on.

## `input.json` essentials

Starting point for DeepPot-SE:

```json
{
  "_comment": "starting template; edit type_map, sel, paths, and training length",
  "model": {
    "type_map": ["Elem1", "Elem2", "Elem3", "Elem4"],
    "descriptor": {
      "type": "se_e2_a",
      "sel": "auto",
      "rcut_smth": 0.50,
      "rcut": 6.00,
      "neuron": [25, 50, 100],
      "resnet_dt": false,
      "axis_neuron": 16,
      "seed": 1
    },
    "fitting_net": {
      "neuron": [100, 100, 100],
      "resnet_dt": false,
      "seed": 1
    }
  },
  "learning_rate": {
    "type": "exp",
    "decay_steps": 100,
    "start_lr": 0.001,
    "stop_lr": 3.51e-8
  },
  "loss": {
    "start_pref_e": 0.02,
    "limit_pref_e": 1,
    "start_pref_f": 1000,
    "limit_pref_f": 1,
    "start_pref_v": 0,
    "limit_pref_v": 0
  },
  "training": {
    "training_data": {
      "systems": ["../00.data/training_data"],
      "batch_size": "auto"
    },
    "validation_data": {
      "systems": ["../00.data/validation_data"],
      "batch_size": "auto",
      "numb_btch": 3
    },
    "numb_steps": 100000,
    "seed": 10,
    "disp_file": "lcurve.out",
    "disp_freq": 1000,
    "save_freq": 10000
  }
}
```

Key choices:

- `type_map`: element order contract with dataset and LAMMPS data file.
- `descriptor.type`: `se_e2_a` is the standard DeepPot-SE angular descriptor starting point.
- `sel`: use `"auto"` if supported by the installed DeePMD-kit; otherwise set a per-element neighbor upper bound large enough for the cutoff, commonly tens of neighbors, but not blindly above the cell atom count.
- `rcut`: usually around 6 A for condensed materials; increase only when the physics requires it because cost grows.
- `resnet_dt`: compression support depends on model/version; if compression is required, test early with the intended settings.
- `numb_steps`: use short exploratory runs first; final models are commonly much longer than a smoke test.

## Optional dataset distribution map

Use a descriptor PCA map when source overlap, missing environments, or redundant
sampling is hard to diagnose from the dataset inventory and errors. Color by split and
source/system, and inspect important phases or events separately. PCA can suggest a
coverage gap; it cannot prove accuracy, detect every duplicate, or establish temporal
independence. It is not a general prerequisite for DPMD or reporting.

A practical DeepMD-specific method is to short-train a DPA1/attention descriptor model,
freeze it as `graph-dpa1.pb`, and extract `eval_descriptor()` features for the chosen
compatible datasets. A trained production model may instead supply useful descriptors;
record which model and preprocessing were used. See `references/dataset-embedding.md`
for commands, pooled/flat feature choices, and `set.000`/type-map handling caveats.
The short embedding model is not a production potential.

During data selection, use training/validation coverage maps; preserve the final test
set for evaluation rather than tuning. A final audit may include test data, and later
DPMD trajectory overlays can help locate new environments. Coverage maps are optional
diagnostics and do not substitute for held-out accuracy or split-independence checks.

## Training, restart, freeze, compress, test

```bash
dp train input.json
dp train input.json > log
dp train --restart model.ckpt input.json
```

For long `dp train`/`dp test` jobs or GPU training, prepare the batch script
through `tools/hpc-submit`: read the target `~/.cluster-agents.md` before writing
the script, and take the module/conda environment, GPU partition, launcher,
scratch, and checkpoint/restart policy from that guide.

Expected outputs:

- `checkpoint` and `model.ckpt*`: restart/checkpoint files.
- `lcurve.out`: training/validation loss, energy RMSE, force RMSE, learning rate.
- `log`: DeePMD runtime messages.

Freeze and optionally compress:

```bash
dp freeze -o graph.pb
dp compress -i graph.pb -o graph-compress.pb
```

Test on a held-out set and request detail files for plotting:

```bash
dp test -m graph-compress.pb -s ./test_data -n 0 -d detail_file
```

`dp test` reports energy RMSE, energy RMSE per atom, force RMSE, and virial RMSE. For
many condensed-phase production models, values on the order of a few `meV/atom` and
~`0.1 eV/A` are common starting points; whether that is acceptable depends on subgroup
errors, the downstream observable, and physics/stability evidence.

## Post-training diagnostics

Plot the diagnostics relevant to the claim with a short Python/Matplotlib script:

- **Learning curve (`lcurve.out`)**: parse columns **by the header names** (not fixed column indices, because layouts differ when validation data are absent or virial loss is enabled).
- **Held-out parity and force-residual plots**: from `dp test -d detail_file`, stratified by data source, phase, temperature, or key event subgroup so minority failure modes are not masked by global RMSE.
- **Optional descriptor PCA (`references/dataset-embedding.md`)**: helpful for spotting coverage gaps or split overlap when needed; always iterate over every `set.*` shard (not just `set.000`) and verify matching `type_map`.

Always freeze a new model filename (or explicitly replace the old one) after retraining so `dp test` and LAMMPS never evaluate a stale `graph.pb`. Keep commands, model paths, split records, and dataset inventories as provenance.

## LAMMPS DPMD deployment

The model file from `dp freeze` or `dp compress` can be used with LAMMPS built with DeePMD support.

Minimal input:

```text
units           metal
boundary        p p p
atom_style      atomic
neighbor        1.0 bin
neigh_modify    every 10 delay 0 check no
read_data       system.lmp

mass            1 <mass_type_1>
mass            2 <mass_type_2>
mass            3 <mass_type_3>
mass            4 <mass_type_4>

pair_style      deepmd graph-compress.pb
pair_coeff      * *

velocity        all create 600.0 23456789 dist gaussian mom yes rot yes
fix             1 all nvt temp 600.0 600.0 0.5
timestep        0.001
thermo_style    custom step pe ke etotal temp press vol
thermo          100
dump            1 all custom 100 output.dump id type xu yu zu
run             10000
```

Notes:

- `units metal` means `timestep 0.001` is 1 fs.
- Use unwrapped coordinates (`xu yu zu`) for diffusion/MSD.
- The LAMMPS data atom types must match `type_map`; wrong order gives wrong chemistry without necessarily crashing.
- For optional model-deviation monitoring, train multiple frozen models with different
  seeds and use them together:

```text
pair_style deepmd graph0.pb graph1.pb graph2.pb graph3.pb out_file md.out out_freq 100
pair_coeff * *
```

This is an active-learning/extrapolation diagnostic, not the default initial dataset
builder. Without an explicit request, first spend the compute budget on more AIMD label
coverage from distinct initial models and temperatures.

LAMMPS mechanics live in `tools/lammps`; MD statistical interpretation lives in `knowledge/molecular-dynamics.md`.
Batch scripts for DPMD deployment inherit the LAMMPS + `hpc-submit` rule: read
the target `~/.cluster-agents.md` before writing the script.

## Diffusion post-processing

For species diffusion or migration, the workflow is:

1. Relax the structure.
2. Anneal from about 100 K to each target temperature.
3. Run equilibrated AIMD/DPMD at each target temperature.
4. Discard equilibration and analyze production frames.
5. Compute MSD and diffusion coefficient.
6. Fit `log(D)` versus `1000/T` or `ln(D)` versus `1/T` for an activation barrier, using several temperatures.

For 3D diffusion:

```text
D = slope(MSD) / 6
D(cm^2/s) = slope(A^2/ps) / 6 * 1e-4
```

For LAMMPS dumps with MDAnalysis:

```python
import numpy as np
import MDAnalysis as mda
import MDAnalysis.analysis.msd as msd

u = mda.Universe("output.dump")
MSD = msd.EinsteinMSD(u, select="type <diffusing_type>", msd_type="xyz", fft=True)
MSD.run(start=100)
times_ps = np.arange(MSD.n_frames) * 0.1
msd_a2 = MSD.results.timeseries
```

Check the dump stride: if `dump` writes every 100 steps and `timestep` is 0.001 ps, the frame spacing is 0.1 ps.
