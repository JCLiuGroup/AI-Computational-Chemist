# CP2K Advanced Methods, Spectroscopy, Solvation, Vibrations & VASP Translation

> Load this when: using CP2K for hybrid/HFX/ADMM/RI-HFX, DFTB/xTB screening, TDDFT/XAS, NMR/EPR, SCCS implicit solvation, QM/MM, vibrations/phonons, or translating a VASP setup into CP2K. Always verify version-sensitive subsections against the installed CP2K manual before production.

## 1. Hybrid DFT (HFX / ADMM / RI-HFX) & Semiempirical Screening

- **HFX (`&XC/&HF`):** Pre-converge a semilocal `.wfn` before enabling `SCREEN_ON_INITIAL_P`. For periodic truncated HFX, `CUTOFF_RADIUS` must fit inside half the shortest cell vector and remain identical across compared energies.
- **ADMM (`&AUXILIARY_DENSITY_MATRIX_METHOD`):** Every element in the HFX region needs an auxiliary `AUX_FIT` basis in `&KIND` (e.g., `ADMM_PURIFICATION_METHOD NONE` for smearing/OT compatibility checks). Never mix ADMM and non-ADMM energies in one comparison.
- **RI-HFXk / MP2 / RPA / GW / CDFT:** K-point hybrids (`RI-HFX`) require auxiliary bases/metrics (verify installed version); MP2/RPA/GW are memory-heavy specialist benchmarks; CDFT constraints and reference populations must be validated explicitly.
- **xTB / DFTB (`&QS METHOD xTB` or `METHOD DFTB`):** Useful for geometry pre-optimization or pre-equilibration only—never mix xTB/DFTB energies with DFT energies. Record parameter file versions (`xTB_parameters`, `DFTB/scc` Slater–Koster pairs), verify SCC convergence, and use an explicit periodic Ewald/Poisson policy.

## 2. Excited States (TDDFT / XAS) & NMR / EPR

- **TDDFT (`&FORCE_EVAL/&PROPERTIES/&TDDFPT`, NOT under `&DFT`):** Run on a converged ground-state single point; document state count, functional/HFX, spin/SOC mixing, and broadening (`knowledge/excited-state-and-core-spectroscopy.md`).
- **XAS (`&DFT/&XAS_TDP`):** Requires **`METHOD GAPW`** (all-electron/core states) + `&LOCALIZE` + `&DONOR_STATES` on the absorbing atoms/edge; document site averaging and energy-shift convention.
- **NMR / EPR (`&FORCE_EVAL/&PROPERTIES/&LINRES/&NMR` or `&EPR`):** Requires **`METHOD GAPW`** (all-electron near-core density); never mix GAPW and GPW shieldings in one chemical-shift trend, and reference against a consistent standard computed at the identical level.

## 3. SCCS Implicit Solvation (`&DFT/&SCCS`) & QM/MM (`METHOD QMMM`)

- **SCCS:** Converge the vacuum baseline first, then enable `&SCCS` (`DIELECTRIC_CONSTANT`, `ALPHA`, `BETA`, `GAMMA`, `&ANDREUSSI RHO_MIN/RHO_MAX`) on the identical cell/basis/grid. Cavity parameters are method choices—check sensitivity and write the explicit thermodynamic cycle (`DeltaG_solv = G_SCCS - G_vac`) rather than assuming `ENERGY| Total FORCE_EVAL` alone is the solvation free energy. Do not substitute implicit solvent for explicit H-bonding or proton-transfer networks.
- **QM/MM (`&FORCE_EVAL METHOD QMMM` with `&DFT`, `&MM`, `&QMMM`, `&SUBSYS`):** Define QM region, link-atom boundary, electrostatic embedding, MM force-field/water/ion parameters, and periodicity before running; validate both QM and MM subsystems independently.

## 4. Vibrations & Phonons

- **`RUN_TYPE VIBRATIONAL_ANALYSIS` (`&VIBRATIONAL_ANALYSIS NPROC_REP 1`, `DX 0.01`):** Tighten geometry optimization, `EPS_SCF`, and `CUTOFF`/`REL_CUTOFF` first—grid noise creates fake imaginary modes. Suitable for molecules, clusters, and small supercells.
- **Crystal phonons:** Use `tools/phonopy/SKILL.md` with CP2K single-point force runs on identical settings (`knowledge/vibrational-phonon-analysis.md`).

## 5. VASP → CP2K Translation Map (Non-Equivalence Warning)

| VASP concept | CP2K analogue | Critical trap |
|---|---|---|
| `ENCUT` / FFT grids | `&MGRID CUTOFF` / `REL_CUTOFF` | Converges auxiliary grid only—Gaussian basis must be converged separately |
| `POTCAR` | `POTENTIAL_FILE_NAME` + `&KIND POTENTIAL` | GTH `qN` valence partition differs from PAW; affects charges, `+U`, magnetism |
| `EDIFF` / `NELM` | `EPS_SCF` / `MAX_SCF` | Confirm `SCF run converged`, not just `PROGRAM ENDED AT` |
| `ISMEAR` / `SIGMA` | `&SMEAR` / `ELECTRONIC_TEMPERATURE` | Incompatible with OT; requires diagonalization + `ADDED_MOS` |
| `ISIF=2` / `ISIF=3` | `GEO_OPT` / `CELL_OPT` | Constrain non-periodic vacuum axes in `CELL_OPT` |
| `ISPIN` / `MAGMOM` | `UKS`, `MULTIPLICITY`, per-kind `MAGNETIZATION` | Split `&KIND Fe_A`/`Fe_B` (`ELEMENT Fe`) for AFM |
| `LDAU*` | `&KIND/&DFT_PLUS_U`, `PLUS_U_METHOD` | **VASP U values are NOT portable to CP2K** |
| `LHFCALC` / HSE | `&XC/&HF` (+ ADMM / RI-HFX) | Truncation radius & k-point support are version-dependent |
| `LDIPOL` / `IDIPOL` | `&CELL`/`&POISSON PERIODIC NONE` (`MT`/`WAVELET`/`ANALYTIC`) | Match cell & Poisson periodicity (`references/low-dimensional-electrostatics.md`) |
| VTST CI-NEB | `RUN_TYPE BAND`, `BAND_TYPE CI-NEB` | Inspect every image for crossings (`references/neb-dimer.md`) |

Never describe a CP2K setup as "VASP-equivalent"—report CP2K basis, potential, grid, and convergence directly.
