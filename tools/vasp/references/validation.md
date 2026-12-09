# Validating VASP Calculations

> Load this when: about to submit a run (preflight) or judging whether a finished run is usable (post-run).

## Preflight (check before submission)

Before submitting a VASP job, verify (directly or via a short Python/shell check):

- POSCAR uses VASP 5 format (explicit species line), POSCAR species order == POTCAR `TITEL` order (the silent killer of VASP results), and POSCAR coordinate line count matches total atom count.
- `MAGMOM` length == atom count (collinear `ISPIN=2`) or `3 × atom count` (noncollinear / SOC); `LDAUL`/`LDAUU`/`LDAUJ` lengths == species count; `LMAXMIX` present with +U or spin-polarized d/f elements (`4` for d, `6` for f — omitting it silently affects on-site moments and total energy).
- `KPOINTS` exists or `KSPACING` is set—avoid leaving both active unintentionally. `ENCUT` is explicit (never rely on element-dependent POTCAR `ENMAX`). Verify actual k-mesh convergence on the target observable (metals `KSPACING ≈ 0.15–0.20 Å⁻¹`, insulators `≈ 0.25–0.30 Å⁻¹`). For slabs/molecules with vacuum, confirm the vacuum direction is along `c` (not `a` or `b`) and has `k_c = 1`—avoid blind `KSPACING` on slabs without checking the resulting k-mesh along vacuum, and do not force Γ-only on small (~10–13 Å) metallic slabs. When Γ-only is intentional, use a Γ-centered mesh and `vasp_gam` where compatible (not SOC/noncollinear).
- `ISYM=0` for slabs, surfaces, adsorbates, interfaces, and asymmetric 2D cells with large vacuum (avoids symmetry-detection failures and unintended constraints).
- `ISMEAR=-5` not combined with relaxation (`NSW>0`); `ISIF=3` with low `ENCUT` (`< 1.3 × ENMAX`) or slab vacuum avoided; never set `NGX`/`NGY`/`NGZ` (or `NGXF`/`NGYF`/`NGZF`) to `0` (`0` sets a zero FFT grid rather than the default).
- Parallel layout (`NPAR`/`NCORE`/`KPAR`) follows the cluster guide (`~/.cluster-agents.md`): do not set both `NPAR` and `NCORE`, omit CPU `NPAR`/`NCORE` on GPU/OpenACC builds unless site-documented, and omit untested `NPAR`/`NCORE` on `IBRION=5/6` finite-difference frequency runs.
- When extending or comparing against existing user runs, preserve the user's reference `INCAR`, `KPOINTS`, `POTCAR` variants, and fixed-layer flags unless a deliberate deviation is requested and documented.

For a new executable, queue template, module, POTCAR location, or script-generated input family, a **smoke test is optional but useful** before committing real walltime. It is an environment/input-start check only: very short walltime, cheap k-mesh, usually `NSW=0`, and sometimes `NELM=5`. A NELM-limited smoke test is expected to be electronically unconverged—never use its energy, force, charge, or magnetization as evidence. Do not run a separate smoke test for every near-identical generated job once the shared template and executable have been checked. For hard magnetic, +U, redox-active, metallic-slab, or adsorbate-on-oxide systems, do not let smoke-test economy leak into production inputs: production/pre-production SCF headroom of `NELM=200-300` is normal when justified.

Selective dynamics: if the slab is supposed to have fixed layers, open POSCAR and confirm the `F F F` flags survived structure handling — they are easy to lose in conversions.

## Post-run

Inspect `OUTCAR`, `OSZICAR`, and `CONTCAR` directly (or with a short Python script): check for the `General timing and accounting` footer, known error strings (`errors.md`), SCF iteration counts vs `NELM`, final `E0` (`energy(sigma->0)`), per-atom force norms over **unconstrained axes only** (masking `F` flags in selective dynamics so frozen bottom atoms do not distort max force), converged site-projected magnetic moments, and `reached required accuracy` for relaxations (do not expect `reached required accuracy` for AIMD `IBRION=0` or frequency runs `IBRION=5–8`).

Hard rules:

- A static calculation whose final SCF hits `NELM` is unconverged. For relaxations, the final ionic step must be electronically converged; repeated `NELM` hits are a failed trajectory. An isolated early `NELM` hit can be treated as a warning if later steps and the final step converge, but record it and consider restarting from the converged geometry with more SCF headroom.
- `reached required accuracy` is the only acceptable end state for a relaxation; ending at NSW is not convergence.
- Check converged **site-projected moments** (not only the total cell magnetization) against the initialization — a compensated antiferromagnet legitimately has ~0 μB total moment while retaining large local moments, whereas an unexpected collapse of local site moments or loss of spin ordering signals a wrong local minimum (see `errors.md` and `knowledge/hubbard-u-and-magnetism.md`).
- "Finished" ≠ converged ≠ scientifically valid. Energies from unconverged runs must never enter reaction energetics.

## Per-task convergence criteria

| Task | Converged when |
|---|---|
| static | final SCF below EDIFF within NELM; smearing entropy `T*S` < 1–2 meV/atom for metals; executable matches KPOINTS/SOC (`vasp_gam`/`vasp_std`/`vasp_ncl`) |
| relax (ions) | final ionic step electronically converged; max force below \|EDIFFG\| on all *free* atoms; final static refinement done (narrow soft-mode exception below) |
| relax (cell) | volume change < ~0.3 % between successive restart cycles (Pulay protocol); for slab/2D in-plane relaxation, fixed vacuum direction verified if `IOPTCELL` is used |
| DOS/bands | k-mesh densified vs SCF; no relaxation-trajectory DOS used; `ISMEAR=-5` only with enough k-points; reference alignment, spin convention, and PDOS selections stated |
| electronic analysis | upstream runs converged; charge-density difference references use identical cell/grid/settings; Bader uses `AECCAR0+AECCAR2`; spin/DOS/partial-charge/work-function/COHP evidence is tied to the stated claim |
| NEB / CI-NEB | all images below force criterion; barrier stable when tightening EDIFFG -0.05 -> -0.03; inspect `nebef.pl` and final `grep RMS OUTCAR` lines |
| Dimer | final max atom force from `grep RMS OUTCAR` below \|EDIFFG\|, negative curvature near convergence, final energy taken from last `E0` in OSZICAR |
| surface thermodynamics | bulk/slab settings compatible; stoichiometry and surface area checked; chemical-potential bounds stated; gas/adsorbate corrections traceable |
| AIMD | no repeated SCF failures or NELM-hit steps; timestep and thermostat recorded; temperature and potential energy stationary after equilibration; NVE drift checked when needed; discarded frames, production length, frame stride, and atom selections stated |

## Floppy / weakly-bound adsorbates — a narrow convergence exception (use sparingly, always disclose)

Default stays: force below `|EDIFFG|` on all free atoms. A weakly-bound or physisorbed adsorbate (a methyl/hydroxyl rotor, a tilting H₂O, a floppy chain) can keep a residual force on its own soft modes long after the *binding* is converged and the energy is stationary. Accepting that as "converged" is legitimate **only under ALL** of these, and **only with the caveat carried into the deliverable**:

1. **The residual is on the adsorbate's soft modes** — a rotation / translation / floppy dihedral of the weakly-bound fragment — **not** on the binding coordinate (the adsorbate–surface bond) and **not** on any slab/substrate atom. Check per-atom forces in `OUTCAR`; if the binding atom or a slab atom is above `|EDIFFG|`, it is **not** converged. And the residual itself must be **small** — within a small multiple of `|EDIFFG|`: a soft mode is a small lingering force, not any large force that happens to land on the adsorbate, and a residual several times `|EDIFFG|` is unconverged no matter where it sits.
2. **The energy is genuinely stationary, not still descending.** Require dE < ~1 meV/step over the last several steps **and** that those steps are *not monotonically decreasing* — a slow monotonic descent is an unfinished relaxation masquerading as a plateau. If it's still drifting one way, keep relaxing.
3. **Disclose it, and the caveat travels into the deliverable.** Report it as "energy-converged; residual ~X eV/Å on the adsorbate soft modes" in the report/SI, not just working notes. Never strip the caveat from the final document, and never present such a number as fully force-converged.

If any condition fails it is **not** converged — tighten `EDIFF`, switch `IBRION=1` near the minimum, or follow the floppy-physisorbate recipe in `errors.md`. When a decisive quantity (an adsorption energy, a contrast that flips a conclusion) rests on it, confirm the **binding-coordinate** force is converged rather than leaning on the energy plateau alone. This rung is an exception, not a shortcut — it exists so honest soft-mode cases are reportable, **not** to wave through unconverged numbers.

Convergence *testing* (ENCUT, k-mesh, slab thickness, vacuum) is part of the scientific result when the quantity is sensitive — report what was tested, not just the final settings.

## VTST force checks

For VTST optimizers, especially Dimer, `DIMCAR` force is not the final atom-force convergence criterion. Check:

```bash
grep RMS OUTCAR
grep converged OUTCAR
tail -1 OSZICAR
```

Use the last `FORCES: max atom, RMS` line from `OUTCAR`; max atom force should be below `|EDIFFG|` for the free atoms. Use the final `E0` in `OSZICAR` as the transition-state energy. For detailed CI-NEB/Dimer setup and troubleshooting, load `references/vtst-neb-dimer.md`.

## AIMD-specific checks

For AIMD, "finished" only means the requested number of MD steps ended. Inspect `OSZICAR` and `REPORT` for temperature stability, potential-energy stationarity, SCF failures, and thermostat behavior. Do not average over heating or early equilibration. For diffusion, RDF, VACF/VDOS, and free-energy dynamics, preserve the exact frame cut, stride, timestep, selected atoms, and fit/integration window.

## Parsing traps

- The first `volume of cell` line in OUTCAR is the **primitive** cell VASP detected, not your input cell — for body-centered lattices it is half your conventional volume. Compare volumes only between like lines (last-vs-last across runs).
- Quote `E0` (`energy(sigma->0)`), not `TOTEN` (free energy `E - TS`), for 0 K energies, and check `|T*S| / N_atoms` (< ~1–2 meV/atom for metals).
- Never assume an overwritten trajectory wrapper file (e.g., an ASE `.traj` reopened in write mode after a restart) still contains earlier ionic/MD steps; preserve each restart segment in its own directory or verify frame counts against the full sequence of `OUTCAR`s.

## Provenance to preserve

CONTCAR, OUTCAR, vasprun.xml, the INCAR actually used (not the intended one), KPOINTS, POTCAR TITEL lines, and the job script/ID.
