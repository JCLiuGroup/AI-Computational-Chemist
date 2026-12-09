---
name: lammps
description: Prepare, run, validate, and troubleshoot LAMMPS molecular dynamics. Use for classical MD (EAM, Lennard-Jones, Tersoff), reactive MD (ReaxFF), machine-learning potentials in LAMMPS (DeePMD, MACE), minimization, NVE/NVT/NPT, equilibration, and trajectory production.
---

# LAMMPS

Workflow shape for every MD task: check sampling/force-field traps (`knowledge/molecular-dynamics.md`, `knowledge/force-fields.md`, `knowledge/machine-learning-potentials.md`) → validate setup → minimize → equilibrate (verified) → production → stability checks. Observables come only from verified production segments.

## Required inputs

- Structure as a data file (atom-type → element mapping is provenance).
- Force field: `pair_style` + parameter files that exist on disk—never invented or substituted; record file, source, and fitted scope.
- `units` + `atom_style` consistent with `pair_style` (the #1 silent error).
- Ensemble, T/P, timestep, run length, output intervals.

## Where to find what

| Situation | Go to |
|---|---|
| tool-agnostic MD sampling, thermostats/barostats, equilibration, force-field & MLP physics | `knowledge/molecular-dynamics.md`; `knowledge/force-fields.md`; `knowledge/machine-learning-potentials.md` *(check before setup)* |
| input templates: `units`/`atom_style` table, EAM, ReaxFF, DeePMD, MACE, slabs | `references/running.md` |
| scheduler/job script, partition/account, module/binary/launcher | `tools/hpc-submit/SKILL.md`; read target `~/.cluster-agents.md` first |
| crashed, ERROR lines, lost atoms, unstable dynamics, MACE/MLP failures | `references/errors.md` |
| run finished — log inspection, equilibration evidence, drift bars | `references/validation.md` |
| validate DeePMD driving potential or model deviation | `tools/deepmd/SKILL.md` |

## Hard guardrails

- No production observables from a trajectory whose equilibration was not verified.
- Zero lost atoms—any loss invalidates the trajectory.
- An MLP driving MD must be validated for the declared composition and state range (`tools/deepmd/SKILL.md` for DeePMD; held-out + physics checks from `knowledge/machine-learning-potentials.md` for MACE and other MLPs).
- Do not mix unit systems between data file, parameters, and script.
