# Gaussian Utilities, GaussView Handoff & Multiwfn Wavefunction Analysis

> Load this when: converting `.chk` to `.fchk`, running Gaussian utilities (`formchk`, `cubegen`, `cubman`, `freqchk`), preparing fragments in GaussView, or running Multiwfn wavefunction/charge/orbital/NTO/ESP/ELF/NCI/IRI/spectrum post-processing. Interpretation rules live in `knowledge/electronic-structure.md`, `knowledge/bonding-analysis.md`, and `knowledge/molecular-qc-practical-rules.md`.

## 1. Gaussian Property Keywords & Utilities

| Utility / Keyword | Operational use | Watch-out |
|---|---|---|
| `formchk job.chk job.fchk` | Convert binary `.chk` to portable `.fchk` for Multiwfn/GaussView | Preserve `.log` and `.chk`; `.fchk` is derived/regenerable |
| `chkchk` / `freqchk` | Inspect checkpoint metadata or recompute thermochemistry at new T/p | Do not reuse `.chk` from a mismatched basis/geometry blindly |
| `cubegen` / `cubman` | Generate and subtract density/spin/orbital/ESP cubes | Use `nosymm` upstream when coordinate orientation must stay fixed for density differences |
| `Pop`, `NMR`, `Polar`, `TD`, `Freq=ReadFCHT` | Property routes (charges, shielding, polarizability, spectra, vibronic) | Never treat Mulliken charges as final evidence, especially with diffuse basis sets |

## 2. GaussView Builder & Fragment Rules

- Use GaussView only for building, assigning fragments, and quick inspection—manually verify the `.gjf` route, charge/multiplicity, solvent, dispersion, and trailing blank line.
- Strip `geom=connectivity` and the connectivity block unless explicitly needed; displayed bonds are heuristic, not bonding proof.
- For `counterpoise` or `guess=fragment`, fragment indices start at 1 and are consecutive, with matching total + per-fragment charge/multiplicity pairs on the charge line (`0 1  0 1  0 1` + `N(Fragment=1) ...`).

## 3. Multiwfn Wavefunction Post-Processing

Multiwfn validates nothing about the upstream calculation—confirm Gaussian `Normal termination`, SCF/Opt/Freq/stability, and state validity first (`references/validation.md`).

```bash
formchk job.chk job.fchk
Multiwfn job.fchk
```

| Target | Multiwfn workflow | Required provenance & limits |
|---|---|---|
| Molecular orbitals / spin density | Load `.fchk`; export grid/cube or render via VMD | Orbital/state index, occupation, spin state, isovalue, phase/color sign |
| Atomic charges | Population-analysis menu (prefer Hirshfeld/ADCH/NPA over Mulliken) | Scheme, method/basis; compare trends under identical settings |
| TD-DFT state assignment | NTO / hole–electron / transition-density analysis (when Gaussian CI list is mixed) | State index, excitation energy, oscillator strength, `.log` + `.fchk` pair |
| UV-Vis / ECD spectra | Load TD `.log`(s) or Boltzmann-weighted conformer list | Broadening width/shape, conformer weights, functional/solvent |
| ESP / ELF / LOL / NCI / IRI / AIM | Scalar-field or topology menu; export cubes for VMD rendering | Exact scalar function, grid spacing, isovalue/cutoff, sign convention |

- **Version & menu sensitivity:** Multiwfn menu numbers vary across releases—verify interactively against the installed version's manual/bundled examples before scripting stdin sequences, and record the Multiwfn version + menu path.
- **Common handoff errors:** `.chk` cannot be read directly (`formchk` first); closed-shell `2*C^2*100%` vs open-shell `C^2*100%` TD-DFT weights (`references/td-dft.md`); `nosymm` when aligning fragment cubes.
- **Primary Multiwfn & Sobereva references:**
  - Multiwfn homepage & manual: http://sobereva.com/multiwfn/
  - Sobereva tutorial index (use HTTP if HTTPS fails): http://sobereva.com/list.html (`.fchk`/`.wfn`: `/55`; cube files: `/125`; polarizability: `/231`; ESP: `/253`; VMD vectors/vibrations: `/567`, `/568`)
  - VMD (isosurface rendering): https://www.ks.uiuc.edu/Research/vmd/
