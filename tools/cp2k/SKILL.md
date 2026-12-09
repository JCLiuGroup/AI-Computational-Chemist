---
name: cp2k
description: Prepare, validate, run, and troubleshoot CP2K calculations for periodic and large molecular systems. Use for Quickstep GPW/GAPW DFT, ENERGY/GEO_OPT/CELL_OPT, k-points and supercells, basis/pseudopotential/grid convergence, SCF with OT or diagonalization, DFT+U, magnetism, hybrid/HFX/ADMM/RI-HFXk, band/DOS/Molden/Multiwfn analysis, cube fields, low-dimensional electrostatics, vibrational analysis/phonons, NEB/BAND reaction paths, AIMD/PIMD/metadynamics, implicit solvent, semiempirical DFTB/xTB, QM/MM, TDDFT/XAS, NMR/EPR/GW/CDFT, and CP2K-specific errors.
---

# CP2K

Task types: **single-point** (`ENERGY`), **optimization** (`GEO_OPT`, `CELL_OPT`), **electronic analysis** (DOS/PDOS, bands, Molden/cubes), **reaction path** (`BAND`/CI-NEB), **vibrations** (`VIBRATIONAL_ANALYSIS`, `phonopy`), **dynamics** (AIMD/PIMD/metadynamics), **semiempirical screening** (DFTB/xTB), and **advanced properties** (hybrids/ADMM, DFT+U, SCCS, TDDFT/XAS, NMR/EPR, QM/MM).

## Required inputs

- Structure and periodicity: cell vectors, coordinate source, PBC directions, vacuum/slab/low-dimensional intent.
- Method: functional, dispersion, basis/potential files, per-element `&KIND` basis and pseudopotential, charge/spin/magnetism.
- Numerical policy: `CUTOFF`, `REL_CUTOFF`, k-point/supercell policy, SCF strategy (OT vs diagonalization/smearing/`ADDED_MOS`), and Poisson/electrostatics model.
- For reproductions: source settings override defaults; never invent U values, basis choices, or convergence criteria.

## Where to find what

| Situation | Go to |
|---|---|
| periodic DFT modeling traps (cell size, slabs, defects, k-points vs supercells, comparison consistency) | `knowledge/periodic-dft-modeling.md` *(check before setup)* |
| input skeleton, run types, Quickstep, baseline templates | `references/running.md` |
| `CUTOFF`/`REL_CUTOFF`, k-point vs Gamma-supercell tradeoffs, MPI/OpenMP performance | `references/grids-kpoints-performance.md` |
| basis/potential choice, `&KIND` mapping, GTH/MOLOPT/UZH, ADMM/RI auxiliary bases | `references/basis-potential.md` |
| low-dimensional electrostatics: molecule boxes, slabs, 2D/1D, charged cells, dipoles, work functions | `references/low-dimensional-electrostatics.md`; science: `knowledge/periodic-electrostatics.md` |
| SCF setup & failures: OT vs diagonalization, smearing, `ADDED_MOS`, mixing, `.wfn` restarts | `references/scf-convergence.md`; then `references/errors.md` |
| geometry/cell optimization, fixed atoms, slab constraints, stress tensor | `references/geometry-cell-optimization.md` |
| DFT+U (`PLUS_U_METHOD`) and magnetic/AFM starting states | `references/dftu-magnetism.md`; science: `knowledge/hubbard-u-and-magnetism.md` |
| DOS/PDOS (Hartree units), bands, Molden/Multiwfn, cubes, charges, bond order | `references/electronic-analysis.md`; `references/volumetric-visualization.md`; science: `knowledge/electronic-structure.md`, `knowledge/bonding-analysis.md`, `knowledge/scientific-visualization.md` |
| NEB/BAND reaction paths and TS validation | `references/neb-dimer.md`; science: `knowledge/catalytic-reaction-pathways.md`, `knowledge/reaction-kinetics.md` |
| AIMD/PIMD/metadynamics statistics and trajectory analysis | `references/aimd.md`; science: `knowledge/molecular-dynamics.md` |
| hybrids/HFX/ADMM/RI-HFX, DFTB/xTB, TDDFT/XAS, NMR/EPR, SCCS solvation, QM/MM, vibrations/phonons, VASP→CP2K map | `references/advanced-and-spectroscopy.md`; science: `knowledge/excited-state-and-core-spectroscopy.md`, `knowledge/vibrational-phonon-analysis.md`, `knowledge/thermochemistry-and-free-energy.md`, `knowledge/surface-thermodynamics.md`; phonons: `tools/phonopy/SKILL.md` |
| preflight (`cp2k -c input.inp`), output inspection, convergence criteria | `references/validation.md` |
| SCF/FFT/grid crashes, unsupported k-point task, opt/MD errors | `references/errors.md` |
| official manual, exercises, forum, Sobereva/Multiwfn pointers | `references/resources.md` |

## Workflow

1. Check the matching `knowledge/` guide first, then build the input from `references/running.md` + topic references on consistent settings across all compared energies.
2. Preflight with `cp2k -c input.inp` (`references/validation.md`) and run a short smoke test for novel setups.
3. Submit via `hpc-submit` (read target `~/.cluster-agents.md` first).
4. Inspect `output.out` against `references/validation.md`; on failure, match `references/errors.md`, fix one cause, and rerun.

## Hard guardrails

- `PROGRAM ENDED AT` proves termination only—verify `SCF run converged` and task-specific convergence.
- `&KIND` basis/potential choices define the method; `CUTOFF`/`REL_CUTOFF` converge the auxiliary grid, not the Gaussian basis limit.
- CP2K k-point, hybrid, DFT+U, and property support is version-dependent; check the installed manual before asserting a feature works or fails.
- Never transfer VASP U values blindly to CP2K, and never silently mix basis/potential families across compared energies.
