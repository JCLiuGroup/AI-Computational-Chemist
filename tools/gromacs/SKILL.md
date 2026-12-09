---
name: gromacs
description: Prepare, validate, run, resume, troubleshoot, and analyze GROMACS molecular dynamics. Use for biomolecular and molecular-condensed-phase classical MD; PDB/GRO/ITP/TOP/MDP/TPR workflows; force-field/topology integration; EM/NVT/NPT/production; checkpoint continuation; PBC repair; RMSD/RMSF/RDF/MSD/SASA/hydrogen-bond/density/membrane analysis; and VMD handoff.
---

# GROMACS

GROMACS owns the code-specific path for classical molecular dynamics: build a chemically and topologically consistent system, compile each stage with `gmx grompp`, run with `gmx mdrun`, validate every stage, and analyze only verified production segments. Tool-agnostic force-field and sampling science lives in `knowledge/force-fields.md` and `knowledge/molecular-dynamics.md`.

Command examples use the modern `gmx` wrapper (`gmx_mpi` on some MPI builds—check `~/.cluster-agents.md` and record `gmx --version`). Do not copy course-era syntax blindly: `do_dssp` maps to `gmx dssp`, legacy `gmx hbond` maps/lifetimes may need `gmx hbond-legacy`, and removed `.mdp` keys (`cutoff-scheme=group`, GBSA, old `E-x`) must not enter modern inputs.

## Required inputs

- Scientific objective and target observable (not merely "run MD").
- Starting structure provenance; protonation, termini, disulfides, missing residues, ligands, ions, and non-standard components.
- Force-field family/version, water model, ion parameters, small-molecule parameters, and charge method with compatibility rationale.
- Ensemble, T/P, timestep/constraints, run length, output cadence, non-bonded settings, boundary conditions, and execution target (`tools/hpc-submit/SKILL.md`).

## Where to find what

| Situation | Go to |
|---|---|
| force-field & MD sampling science (check before setup) | `knowledge/force-fields.md`; `knowledge/molecular-dynamics.md` |
| system prep: `pdb2gmx`, ligands/cofactors, mixtures/Packmol, interfaces, membranes/MARTINI | `references/system-preparation.md` |
| `.top`/`.itp`, `[ defaults ]`, `[ atomtypes ]` include order, 1-4 rules, water/ligand integration | `references/topology-and-force-fields.md` |
| `.mdp` options: integrator, timestep, PME/cutoffs, thermostat/barostat, constraints, restraints, pull/fields | `references/mdp-options.md` |
| EM → equilibration → production, checkpoint continuation (`-cpi`), GPU/MPI launch | `references/running.md` |
| preflight (`grompp -pp processed.top -po mdout.mdp`), log inspection, `-maxh`, equilibration checks | `references/validation.md` |
| LINCS/SETTLE, topology errors, `NaN`, exploding box, checkpoint append or analysis artifacts | `references/errors.md` |
| PBC repair (`trjconv`), RMSD/RMSF/RDF/MSD/SASA/H-bond/density/membrane analysis | `references/analysis.md` |
| VMD trajectory handoff, Tcl `atomselect`, dynamic `within` (`$sel update`), `nm→Å` trap | `references/vmd-handoff.md` |
| official manuals, forums, and force-field links | `references/resources.md` |

## Workflow

1. Check `knowledge/force-fields.md` and `knowledge/molecular-dynamics.md`, then resolve starting structure chemistry and one coherent parameter family (`references/system-preparation.md`, `references/topology-and-force-fields.md`).
2. Preflight with `gmx grompp -pp processed.top -po mdout.mdp`; read every warning—never normalize `-maxwarn`.
3. Energy minimize → equilibrate in staged NVT/NPT with documented restraint release → run production from checkpoint (`continuation = yes`, `gen-vel = no`).
4. Validate logs (`-maxh` stops still log `Finished mdrun`!), state-variable plateaus, and structure before creating observable-specific PBC-repaired analysis trajectories (keep raw trajectories immutable).

## Hard guardrails

- **No casually mixed parameters:** bonded terms, charges, LJ, water/ion sets, and 1-4 rules are a coupled model.
- **Exact coordinate/topology identity:** atom count, atom order, and molecule blocks must match `[ molecules ]`.
- **LINCS/SETTLE warnings indicate instability:** fix geometry, timestep, topology, or restraints—do not hide them by bumping `lincs-order`/`lincs-iter`.
- **Avoid Berendsen in new production runs** (disclose fluctuation limits if reproducing a legacy protocol).
- Preserve `.mdp`, `mdout.mdp`, `processed.top`, `.tpr`, `.log`, `.edr`, `.cpt`, index files, commands, and seeds.
