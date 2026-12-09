# Validating Prepared Structures

> Load this when: sanity-checking any structure after creation, conversion, wrapping, slab cutting, defect creation, or adsorbate placement—before engine handoff.

## Periodic Geometry Check (Run After Every Edit)

Write a short `pymatgen`/ASE check printing: cell `(a, b, c, alpha, beta, gamma)`, `c`-axis orthogonality to `a`/`b`, slab thickness and vacuum span (`c` minus Cartesian `z` span, checking for wrapped atoms), `Selective dynamics` flags, species order, closest PBC pairs vs element-pair covalent radii, nearest adsorbate–surface distance, and nearest adsorbate–image edge-to-edge distance.

- **Element-pair closest contacts (PBC on):** compare against Pyykkö/Atsumi single-bond covalent-radius sums while distinguishing **intended chemical bonds** from **unintended clashes**:
  - **Hard overlap red flag:** unintended inter-fragment or PBC-image contacts `< ~0.75–0.80 × (r_cov(i) + r_cov(j))`, any non-H pair `< ~0.9 Å` (`< ~0.7 Å` with H), or an adsorbate atom `< ~1.5 Å` from a heavy surface atom. Fix before running DFT/MD.
  - **Do not false-alarm on normal short bonds:** single-bond covalent sums exceed normal multiple bonds (`C≡O ~ 1.13 Å`, `C=O ~ 1.16–1.23 Å`, aromatic `C–C ~ 1.39 Å`, `C–N ~ 1.33 Å`, `N≡N ~ 1.10 Å`) and polar early-TM oxide bonds (`Zr–O`, `Ta–O`, `V–O`). Never apply a blind `0.95×` fail cutoff.
- **No floating adsorbates / wrong slab side:** confirm the adsorbate sits at a chemically plausible anchor distance on the intended slab face and did not wrap across `c`.
- **Vacuum & lateral spacing:** avoid `< 10 Å` vacuum or wrapped slabs (`~12–15 Å` routine starting point; more for work functions/strong dipoles); check adsorbate–image edge-to-edge spacing (`≥ ~5 Å` soft routine target unless high coverage is justified).
- **Flags & labels:** verify `Selective dynamics` (`F F F` / `T T T`), atom counts, stoichiometry, and POSCAR species ordering survived every conversion.
- **Scientific check before expensive runs:** confirm Miller index, exposed termination, coverage, and motif match the source paper or stated experimental environment (otherwise label `exploratory`).

## Molecular Checks

- Valence, formal charges, and fragments/counterions are explicit and consistent.
- Charge **and** multiplicity have a stated origin before QC handoff.
- Canonical SMILES and stereochemistry match before and after 3D embedding/conversion; conformer scope (single vs ensemble) is stated.
