# VASPKIT Helper Workflows (VASP Post-Processing & Input Helpers)

> Load this when: using VASPKIT for KPOINTS/band-path helpers, DOS/PDOS/d-band extraction, charge-density differences, planar averages, work functions, Bader coloring, real-space wavefunctions, thermochemistry (501/502), or AIMD post-processing (menu 72). Always validate the upstream VASP run first (`references/validation.md`).

Task IDs can shift across VASPKIT releases. Run interactively once to confirm the exact prompt sequence on the installed version, then record version, task ID, menu answers, and stdout logs (`vaspkit.<id>.log`).

## Environment & `~/.vaspkit`

```bash
module avail VASPKIT vaspkit 2>&1 || true
command -v vaspkit
printf '0\n' | vaspkit | sed -n '1,40p'
```

- Key `~/.vaspkit` settings: `PBE_PATH` (licensed PAW root—never commit POTCARs; always independently check POSCAR species order vs `POTCAR` `TITEL`), `SET_FERMI_ENERGY_ZERO .TRUE.` (still record raw `E-fermi` from `OUTCAR`), and Python/plotting switches.
- Automation: pipe verified stdin sequences (`printf '...\n' | vaspkit > vaspkit.<id>.log 2>&1`) only after testing interactively; never hide unknown prompts behind blind `yes | vaspkit`.

## High-Signal Task-ID Map (VASPKIT 1.4.x typical IDs)

| Family | Task ID | Main inputs | Typical outputs & operational traps |
|---|---:|---|---|
| **DOS / PDOS** | `111` | `DOSCAR`, `OUTCAR` | `TDOS.dat`, `ITDOS.dat` |
| Selected-atom / element / summed / orbital PDOS | `112` / `113` / `114` / `115` | `DOSCAR`, `POSCAR` (`LORBIT=11` for orbitals) | `PDOS_A*.dat`, `PDOS_<el>.dat`, `PDOS_SUM.dat`, `PDOS_USER.dat`; check whether spin-down was inverted for plotting |
| **d-band center** | `503` | `DOSCAR`, `POSCAR` (`LORBIT=11`) | `D_BAND_CENTER`; answer `y` to pin an explicit identical integration window across compared systems |
| **Bands & K-path** | `3` / `21` / `25` / `28` | `POSCAR` / `EIGENVAL`, `KPOINTS`, `PROCAR` | `KPATH.in` (`3`), semilocal (`21`), hybrid zero-weight (`25`), supercell unfolding (`28`); verify symmetry labels match final cell |
| **Spin density** | `312` | spin-polarized `CHGCAR` | spin-density CHGCAR-like grid (render via `references/volumetric-visualization.md`) |
| **Charge-density diff** | `314` | identical-grid `CHGCAR` (combined + frozen fragments) | `CHGDIFF.vasp`; confirm prompt order for fragment count/sign convention |
| **Planar average (ρ / Δρ)** | `316` | `CHGCAR` or `CHGDIFF.vasp` (renamed if menu requires) | `CHGPAVG.dat` (axis `3` = z); plot both `Δρ(z)` and integrated curve |
| **Work function / LOCPOT** | `426` | `LOCPOT` (`LVHAR=.TRUE.`), `OUTCAR` | `POTPAVG.dat`; verify a flat vacuum plateau and record `LDIPOL`/`IDIPOL` and which slab side is used |
| **Bader coloring** | `508` | `ACF.dat` (from `chgsum.pl AECCAR0 AECCAR2` + `bader CHGCAR -ref CHGCAR_sum`) | `bader.pqr`; state whether values are Bader electrons, net charge (`ZVAL - e`), or Δq |
| **Real-space WFN / orbital** | `511` / `515` | `WAVECAR`, `EIGENVAL`/`PROCAR` | `WFN_REAL_Bxxxx_Kxxxx.vasp`; confirm k-point/band/spin indices and check degenerate VBM/CBM states |
| **Fix slab layers** | `403` | `POSCAR` | `POSCAR_fix` (inspect `T T T` / `F F F` flags manually; keep original `POSCAR`) |
| **Adsorbate thermochem** | `501` | finite-diff frequency `OUTCAR` (`IBRION=5`, fixed slab) | `E_ZPE`, `U(T)`, `H(T)`, `G(T)`, `S` (frustrated vibrations, no gas `nRT`; record low-frequency cutoff if applied, e.g. 50 cm⁻¹) |
| **Gas thermochem** | `502` | molecular frequency `OUTCAR` + `T`, `p`, spin multiplicity | `Thermal correction to G(T)` (verify standard pressure `p0`, units, and exact convention vs `knowledge/thermochemistry-and-free-energy.md`; cross-check JANAF for key gases) |
| **AIMD Kit (menu 72)** | `721`/`722` (MSD/FFT), `723` (D), `725`/`726` (RDF), `727`/`728` (VACF/VDOS), `736`/`737` (POSCAR/PDB) | `XDATCAR`, `OUTCAR`/`vasprun.xml`, `POSCAR` | `MSD.dat`, `DIFFUSION_COEFFICIENT.dat`, `VACF.dat`; fit only long-time diffusive MSD (`D[cm²/s] = slope[Å²/ps]/(2d) × 10⁻⁴`, `d=1,2,3`), discard equilibration, verify `POTIM`/`NBLOCK=1` for VDOS |

## Common Errors & Fixes

| Symptom | Cause | Fix |
|---|---|---|
| Menu automation hangs | Prompt order changed in installed VASPKIT version | Run interactively once, capture exact answers, update stdin file |
| Empty DOS/band output | Missing `DOSCAR`/`PROCAR`, non-static run, or wrong `LORBIT` | Verify upstream VASP files and `LORBIT=11` |
| Charge-difference grid mismatch | Fragment `CHGCAR`s have different cells or FFT grids | Rerun fragments in identical cell/ENCUT/FFT grid (frozen combined geometry) |
| Matplotlib failure inside VASPKIT | `~/.vaspkit` Python lacks `matplotlib` | Disable internal plotting and plot `.dat` outputs directly in your Python environment |
| Output disagrees with another script | Mismatched energy zero (`SET_FERMI_ENERGY_ZERO`), units, spin sign, or atom selection | Compare raw `E-fermi`, units, and selected indices against an independent Python check |
