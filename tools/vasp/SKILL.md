---
name: vasp
description: Prepare, validate, run, post-process, and troubleshoot VASP DFT calculations for periodic materials, including VASPKIT helper workflows and LOBSTER COHP/COOP bonding analysis. Use for static SCF, ionic/cell relaxation, DOS, band structure, charge-density difference, Bader analysis, spin density, partial charge, ELF, work functions, magnetization, adsorption/vacancy/reaction energies, surface thermodynamics, electrocatalytic CHE and surface Pourbaix diagrams, VASPsol/VASPsol++ implicit-solvent/constant-potential setup, vibrational frequencies, AIMD, VTST NEB/Dimer transition states, VASPKIT post-processing, and LOBSTER projections.
---

# VASP (including VASPKIT & LOBSTER)

## Required inputs

- Structure (`POSCAR` or a checked `structure-prep` geometry).
- POTCAR source and element-to-potential mapping, plus task, executable (`vasp_std`/`vasp_gam`/`vasp_ncl`), and site convention (`~/.cluster-agents.md`).
- Method fingerprint: functional, ENCUT, k-policy, smearing, convergence, spin/U, dispersion/solvation, and task-specific settings.
- For reproductions, source settings and any known departures.

## Route map

| Need | Load or run |
|---|---|
| periodic DFT modeling traps (k-mesh, slabs, defects, dispersion, comparison consistency) | `knowledge/periodic-dft-modeling.md` *(check before setup)* |
| static/relax/reaction templates and global policies (ENCUT, k-mesh, POTCAR, NPAR) | `references/running.md` |
| preflight, output inspection, and convergence criteria | `references/validation.md` |
| match crashes, warnings, or SCF/ionic convergence failures | `references/errors.md` |
| DOS, bands, PDOS, and d-band analysis | `references/dos-band.md`; `references/vaspkit.md`; `knowledge/electronic-structure.md` |
| charge, Bader, spin, partial charge, work function, ELF, or dipole/charged-cell electrostatics | `references/electronic-analysis.md`; `references/volumetric-visualization.md`; `references/vaspkit.md`; `knowledge/periodic-electrostatics.md` |
| DFT+U and magnetism | `references/u-values-magmom.md`; `knowledge/hubbard-u-and-magnetism.md` |
| CI-NEB, Dimer, IDPP, and catalytic reaction pathways / TS validation | `references/vtst-neb-dimer.md`; `knowledge/catalytic-reaction-pathways.md`; `knowledge/reaction-kinetics.md` |
| electrochemical CHE / VASPsol / VASPsol++ and surface Pourbaix diagrams | `references/electrochemistry.md`; `knowledge/electrochemistry.md`; `knowledge/surface-pourbaix.md`; `knowledge/thermochemistry-and-free-energy.md`; `examples/surface-pourbaix-audit/` |
| vibrational frequencies, ZPE/thermal corrections, and finite-displacement phonons | `knowledge/vibrational-phonon-analysis.md`; `knowledge/thermochemistry-and-free-energy.md`; `references/vaspkit.md`; `tools/phonopy/SKILL.md` |
| AIMD, enhanced sampling, and trajectory post-processing | `references/aimd.md`; `references/vaspkit.md`; `knowledge/molecular-dynamics.md` |
| surface thermodynamics and microkinetics | `knowledge/surface-thermodynamics.md`; `knowledge/catalytic-reaction-pathways.md`; `knowledge/reaction-kinetics.md`; `tools/catmap/SKILL.md` |
| VASPKIT menu IDs (`111–115`, `312–316`, `426`, `501–508`, `511–515`, `721–728`), `~/.vaspkit`, and stdin recipes | `references/vaspkit.md` |
| LOBSTER COHP/COOP bonding projections (`ISYM=-1`, `lobsterin`, charge spilling) | `references/lobster.md`; `knowledge/bonding-analysis.md` |
| GPU/OpenACC execution | `references/gpu-openacc.md`; `tools/hpc-submit/references/running.md` |
| scientific visualization and figure standards | `knowledge/scientific-visualization.md` |

## Workflow

1. Check the matching `knowledge/*.md` guide for physical traps before writing inputs, then load `references/running.md` plus the task-specific reference.
2. Run preflight checks (`references/validation.md`: POSCAR/POTCAR `TITEL` order, `MAGMOM`/`+U` array lengths, ENCUT/k-mesh, selective dynamics).
3. Submit via `hpc-submit`, keeping exact inputs and runtime provenance.
4. Inspect `OUTCAR`/`OSZICAR`/`CONTCAR` directly (or via short custom Python checks) against `references/validation.md`. On failure, match `references/errors.md`, fix one cause at a time, and rerun deliberately.

## Hard guardrails

- Check that POSCAR species order matches POTCAR; never invent potentials or print licensed POTCAR contents (record `TITEL` lines only).
- No energy from an unconverged run enters any comparison or reaction expression; keep every energy in one comparison method-consistent.
- Slabs, surfaces, adsorbates, interfaces, and asymmetric 2D cells use `ISYM=0` unless symmetry enforcement is explicitly tested and recorded.
- Preserve `CONTCAR`, `OUTCAR`, `vasprun.xml`, `INCAR`, `KPOINTS`, and POTCAR `TITEL` provenance.
