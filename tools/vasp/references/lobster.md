# LOBSTER: COHP / COOP Chemical Bonding Analysis (from VASP)

> Load this when: preparing a VASP static wavefunction for LOBSTER, writing `lobsterin`, checking charge spilling, extracting orbital-resolved ICOHP/COHP, or troubleshooting LOBSTER projection errors. Interpretation rules live in `knowledge/bonding-analysis.md`.

## 1. VASP Static Prerequisites

LOBSTER projects VASP plane-wave wavefunctions (`WAVECAR`) onto a local atomic basis—VASP does not need recompilation, but the static run must satisfy strict prerequisites:

```ini
NSW    = 0
LWAVE  = .TRUE.
LCHARG = .TRUE.
ISYM   = -1            # required: LOBSTER cannot use VASP symmetry reduction
LREAL  = .FALSE.
PREC   = Accurate
EDIFF  = 1E-6
# NBANDS = ...         # must cover all basis functions (~1.5x default is a common start)
```

- **PAW potentials only** (not ultrasoft) and **standard (`vasp_std`) non-gamma wavefunction only** (never feed a `vasp_gam` `WAVECAR` to LOBSTER).
- Delete any stale `WAVECAR` before the static run so `WAVECAR` and `POSCAR` are guaranteed to match.
- `LORBIT`/`NEDOS`/`EMIN`/`EMAX` do not affect LOBSTER output.

## 2. `lobsterin` Templates & Basis Matching

Pair-specific or distance-generator template:

```text
COHPstartEnergy -15
COHPendEnergy 10
basisSet pbeVaspFit2015
basisfunctions C 2s 2p
basisfunctions O 2s 2p
basisfunctions Ni 4s 3d
cohpbetween atom 21 and atom 25 orbitalwise
# or: cohpGenerator from 1.5 to 2.3 type Pt type N orbitalwise
gaussianSmearingWidth 0.2
saveProjectionToFile
```

- **Match `basisfunctions` to the exact VASP PAW valence:** `_sv` or `_pv` potentials include semicore states that must appear in `basisfunctions`; a mismatch immediately drives up charge spilling.
- Use `basisSet pbeVaspFit2015` for PBE PAW runs unless reproducing a specific basis choice.
- Use `saveProjectionToFile` on the first run and `loadProjectionFromFile` when only changing atom pairs on the identical wavefunction/structure/basis.
- LOBSTER is OpenMP-parallel (`export OMP_NUM_THREADS=<allocated_cpus>`); run on a compute node via `hpc-submit`.

## 3. Validation (Check Spilling First) & Outputs

Read `lobsterout` before plotting or quoting any ICOHP value:

- **`charge spilling`** (occupied-state projection error) is the primary quality metric: `< ~5%` commonly acceptable, aim for `< ~2%` for strong claims. **`total spilling`** includes unoccupied states and is normally larger.
- Never quote quantitative ICOHP trends from a high-spilling projection without fixing `basisfunctions`/`NBANDS` (or disclosing the limitation).
- **Orbital-resolved ICOHP trap:** `ICOHPLIST.lobster` often reports only the pair total—extract orbital-resolved integrated values directly from `COHPCAR.lobster` at `E - E_F = 0` (or via a LOBSTER-aware parser like `pymatgen.io.lobster`).
- Key outputs: `lobsterout` (spilling & warnings), `COHPCAR.lobster` (energy-resolved COHP/ICOHP), `ICOHPLIST.lobster` (pair totals, distances, translations, spin), `COOPCAR.lobster`/`ICOOPLIST.lobster`, `CHARGE.lobster`/`GROSSPOP.lobster`, `projectionData.lobster` (cache; never commit large `.lobster` files).
- Always state sign convention (`COHP` vs `-COHP`, `ICOHP` vs `-ICOHP`), energy zero, spin channel, basis set, spilling values, and exact pair distances.

## 4. Troubleshooting

| Symptom | Likely cause | Fix |
|---|---|---|
| Aborts: "more bands needed" / incomplete projection | `NBANDS` smaller than local basis count | Rerun VASP static with larger `NBANDS` (~1.5× default or LOBSTER's stated minimum) |
| High `charge spilling` (> 5%) | `basisfunctions` mismatch PAW valence/semicore, or wrong basis set | Match `basisfunctions` to PAW `_sv`/`_pv` valence; use `pbeVaspFit2015`; then raise `NBANDS` |
| Garbage / empty COHP or unreadable `WAVECAR` | Gamma-only `vasp_gam` wavefunction or non-PAW potential | Rerun static with `vasp_std` and PAW potentials |
| Results inconsistent with geometry | Stale `WAVECAR` from different geometry/INCAR | Delete `WAVECAR` and rerun static |
| Symmetry projection warnings/oddities | `ISYM` left enabled | Set `ISYM=-1` and rerun static |
| `cohpbetween` syntax rejected | Local LOBSTER version differs | Adapt to local version's syntax (check `lobsterout` / manual) and record it |
