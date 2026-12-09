---
name: gaussian
description: Prepare, validate, post-process, and troubleshoot Gaussian molecular quantum chemistry jobs and Multiwfn wavefunction analyses. Use for single-point, geometry optimization, frequency/thermochemistry, transition states, IRC, scans, solvation, BSSE/counterpoise, TD-DFT spectra, wavefunction stability, GaussView/formchk/cubegen utilities, and Multiwfn charges, spin density, MOs/NTOs, hole-electron, ESP, ELF, NCI/IRI, and spectra.
---

# Gaussian (including Multiwfn Post-Processing)

Job types: SP, Opt, Freq, Opt+Freq, TS search, IRC, scans, solvent models, counterpoise, wavefunction stability, TD-DFT spectra, and `.fchk`/Multiwfn wavefunction analysis.

## Required inputs

- 3D coordinates (from `structure-prep` if starting from SMILES).
- **Charge and multiplicity, never guessed silently** — derived with stated origin, or asked.
- Method + basis (reproductions: source paper's level wins); job type; solvent/dispersion if required.

## Where to find what

| Situation | Go to |
|---|---|
| tool-agnostic molecular QC decisions: method/basis, SCF state, Opt/Freq/TS/IRC, solvent/BSSE, TD-DFT | `knowledge/molecular-qc-practical-rules.md` *(check before setup)* |
| writing an input: header, route per job type, level-of-theory policy | `references/running.md` |
| reading energies, thermal corrections, SP//opt values, barriers, conformer weights, 1 atm→1 M shift | `references/energy-thermochemistry.md`; science: `knowledge/thermochemistry-and-free-energy.md` |
| Gaussian basis syntax, diffuse/ECP/Gen/GenECP, mixed basis | `references/basis-ecp-genecp.md` |
| SCF convergence failure, hard open-shell systems, broken-symmetry singlets, stability checks | `references/scf-stability.md`, then `references/errors.md` |
| geometry optimization, frequency checks, TS, IRC, relaxed scans, restart choices | `references/opt-ts-irc.md`; science: `knowledge/catalytic-reaction-pathways.md`, `knowledge/reaction-kinetics.md`, `knowledge/vibrational-phonon-analysis.md` |
| solvation, SMD/PCM, custom solvent parameters, counterpoise/BSSE | `references/solvation-bsse.md` |
| TD-DFT, UV-Vis, ECD, fluorescence, oscillator strengths, NTO handoff | `references/td-dft.md`; science: `knowledge/excited-state-and-core-spectroscopy.md` |
| `formchk`/`cubegen`/`cubman`, GaussView fragments, Multiwfn (charges, spin, MOs/NTOs, ESP/ELF/NCI/IRI, spectra) | `references/postprocessing-multiwfn.md`; science: `knowledge/electronic-structure.md`, `knowledge/bonding-analysis.md`, `knowledge/scientific-visualization.md` |
| job error-terminated (link number) or opt won't converge | `references/errors.md` |
| run finished — termination, imaginary modes, S², energy discipline | `references/validation.md` |
| official manuals, Basis Set Exchange, and community error guides | `references/resources.md` |

## Workflow

1. Check `knowledge/molecular-qc-practical-rules.md` first, then build the route from `references/running.md` + the matching topic file with explicit charge/multiplicity origin.
2. Submit via `hpc-submit` (single-node unless a site-specific Linda setup is approved).
3. Validate `JOB.log` (`references/validation.md`, checking every `--Link1--` step). On failure, match the exact link number in `references/errors.md`.
4. Extract energies (`references/energy-thermochemistry.md`) or convert `.chk → .fchk` for Multiwfn post-processing (`references/postprocessing-multiwfn.md`).

## Hard guardrails

- Opt before Freq at the identical level—thermochemistry across mismatched levels is invalid.
- Minimum: 0 imaginary modes. TS: exactly 1 along the intended reaction coordinate; validate important TSs with IRC.
- State the quoted energy type (`E`, `E+ZPE`, `H`, `G`) and units on every value; preserve `.log` and `.chk`/`.fchk`.
