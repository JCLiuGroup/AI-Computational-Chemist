---
name: structure-prep
description: Prepare, convert, and sanity-check atomistic structures before calculations using pymatgen, ASE, and RDKit. Use for CIF/POSCAR/CONTCAR/XYZ/PDB/MOL/SDF/SMILES handling, supercells, slabs, surface terminations, defects, substitutions, adsorbate placement, symmetry analysis, conformer generation, and charge/multiplicity determination.
---

# Structure Preparation

Use `pymatgen`/ASE for periodic crystals, slabs, interfaces, and defects, and `RDKit` for finite molecules and conformers. Write clean, task-specific Python scripts directly rather than rigid wrappers; geometric sanity checks and provenance matter most.

## Route map

| Need | Load |
|---|---|
| slab, defect, supercell, termination, stoichiometry, and periodic-modeling science | `knowledge/periodic-dft-modeling.md`; `knowledge/surface-thermodynamics.md`; `knowledge/periodic-electrostatics.md` *(check before building)* |
| `pymatgen`/ASE slab/adsorbate/defect and `RDKit` conformer API gotchas | `references/running.md` |
| geometric sanity checks, covalent-radius contacts, selective dynamics, and molecular checks | `references/validation.md` |
| troubleshoot embedding, disordered CIFs, symmetry, or geometry failures | `references/errors.md` |

## Workflow

1. Search only the current working directory and user-explicit paths (`find . -maxdepth 3`); never scan `$HOME` or `/opt`. Otherwise declare database (MP/COD/ICSD/PubChem), literature, or builder provenance.
2. Enumerate scientifically distinct candidates where termination, site, defect, or conformer is unresolved; always write derived structures to **new** paths (never overwrite a directory with calculation outputs).
3. Run a short Python geometric sanity check after every coordinate/cell edit (`references/validation.md`) before handing off to `vasp`, `cp2k`, `gaussian`, `gromacs`, or `lammps`.

## Hard guardrails

- Never invent lattice vectors, periodicity, atom identities, coordinates, charge, or multiplicity.
- Select slab terminations by top-layer coordination signature rather than builder list index; note that `get_slabs()` misses polar/non-stoichiometric surfaces.
- Preserve originals untouched and record database entry IDs, species ordering, and assumptions.
