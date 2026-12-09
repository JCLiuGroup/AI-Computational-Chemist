# Validating Gaussian Calculations

> Load this when: judging whether a finished Gaussian job is usable, or checking an input before submission.

## Pre-submission

- Charge and multiplicity present and *derived*, not guessed (origin stated: structure, source paper, or user); verify electron-count parity matches multiplicity.
- Inspect initial interatomic distances and units (Å vs Bohr) before submission—close-contact failures (`l202`) and internal-coordinate breakdowns (`l103`) are among the most common Gaussian aborts.
- Basis set / ECP covers every element in the molecule (`gen`/`genecp` + `pseudo=read` blocks complete, avoiding `l301`).
- Trailing blank line at end of input (and after any modredundant/basis/ECP block); `%chk` set for anything you may restart or post-process.
- `%mem`/`%nprocshared` fit the node with ~10–20% headroom; scratch (`GAUSS_SCRDIR`) has space.
- Opt and Freq at the same level of theory if thermochemistry is the goal.

## Post-run

Inspect `JOB.log` directly (or with a short Python script) **segment by segment** for multi-step `--Link1--` jobs—never treat an earlier `Normal termination` as completion of an interrupted later segment, and do not mix SCF energies and thermochemistry across different Link1 segments or temperatures.

Key checks and what they mean:

- **`Normal termination` count == number of route sections / job steps** (e.g., `opt freq` = 2; each `--Link1--` step adds at least one). Fewer = something died; find the `Error termination via Lnk1e in l<NNN>` line and go to `errors.md`.
- **`Stationary point found`** present for optimizations; all four convergence criteria YES (Max/RMS Force and Displacement).
- **Imaginary frequencies**: 0 for a minimum. On a *minimum*, a small one (|ν| < ~50i cm⁻¹) is usually an unconverged rotor — reoptimize with `opt=tight int=ultrafine`. For a TS: exactly 1, and its displacement vector must correspond to the intended reaction coordinate (inspect/animate; confirm with IRC when the claim matters). **Exception:** a genuine low-barrier / flat-top TS (hindered rotation, atropisomerization) legitimately has a single *small* imaginary mode — if its displacement is the reaction coordinate, keep it; do not "reoptimize it away" as if it were rotor noise.
- **Spin contamination** (unrestricted runs): check `<S**2>` before (and after) annihilation; within ~10 % of s(s+1) is typical, larger deviations need comment or a different method.
- **Thermochemistry consistency**: verify `Temperature` and `Pressure` printed in the frequency block and confirm `ZPE`, `H`, and `G` (`Sum of electronic and thermal ...`) come from the same geometry and level of theory as the quoted SCF energy.

## Energy discipline

- State which energy is quoted: E(SCF), E+ZPE, H(298), or G(298) — they differ by tens of kcal/mol.
- Energies compared across species must share method, basis, solvation, and dispersion.
- Standard-state and conformer corrections are not automatic; if skipped, say so.
- Units explicit on every value (Hartree internally; convert deliberately: 1 Ha = 627.5095 kcal/mol = 27.2114 eV).

## Provenance to preserve

The `.log`/`.out`, the `.chk` (or `formchk` → `.fchk` since .chk is binary/version-bound), and the exact input file.
