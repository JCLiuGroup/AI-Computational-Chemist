# Structure Preparation: pymatgen, ASE & RDKit Gotchas

> Load this when: writing Python scripts with `pymatgen`, ASE, or `RDKit` to build slabs, supercells, defects, adsorbates, or molecular conformers. Code-agnostic slab modeling choices (symmetry, stoichiometry, lateral size, economy) live in `knowledge/periodic-dft-modeling.md`.

## Periodic Structures (`pymatgen` / ASE)

- **Symmetry:** `SpacegroupAnalyzer(structure, symprec=1e-3)` — always report the `symprec` used and whether the cell is primitive or conventional.
- **Slabs (`SlabGenerator`):**
  ```python
  SlabGenerator(bulk, miller_index, min_slab_size, min_vacuum_size,
                center_slab=True, primitive=False,
                max_normal_search=max(abs(h), abs(k), abs(l), 1),
                reorient_lattice=True)
  ```
  - Pass a **conventional** bulk cell and keep `primitive=False` unless reduction is intentional.
  - Keep slab `c` perpendicular to `a` and `b` (`alpha ≈ beta ≈ 90°`). If `c` is tilted, re-check the input cell and `max_normal_search` first; use `Slab.get_orthogonal_c_slab()` only as a documented fallback and re-audit geometry because it can break slab symmetries.
  - **Pick terminations by top-layer coordination signature + z-layer count**, never by `get_slabs()` list index (e.g. anatase(101): 2-coord O over 5-coord Ti).
  - **`get_slabs()` is NOT exhaustive:** it enumerates symmetric/stoichiometric cuts and frequently omits polar or non-stoichiometric terminations (e.g. perovskite `BX2`, metal- or O-rich oxide, hydroxylated surfaces). Build those explicitly from a stoichiometric slab by adding/removing surface layers and re-applying vacuum.
  - **"N-layer slab" ambiguity:** verify by counting metal z-planes and comparing thickness to `N × d(hkl)`; do not trust `min_slab_size` blindly to match a paper.
- **Adsorbates & sites:** use `AdsorbateSiteFinder` (or ASE placement) to enumerate symmetry-distinct ontop/bridge/hollow sites into fresh directories with `Selective dynamics` (bottom ~half fixed as a starting point). Test multiple chemically plausible coordinations rather than assuming the first/lowest-coordination site (a singly-coordinated metal atom can miss a lower-energy higher-coordination minimum that changes oxidation state). Keep H atoms `≥ ~2 Å` from bare metal sites unless explicitly seeding a surface hydride.
- **Defects & disorder:** enumerate symmetry-distinct defect/substitution sites rather than random placement; resolve partially occupied CIFs with `OrderDisorderedStructureTransformation` instead of silently rounding occupancies.
- **Species order:** report exact POSCAR species order after every edit so it matches `POTCAR`.

## Molecules (`RDKit`)

1. Parse SMILES/SDF/MOL/XYZ; verify valence, formal charge, stereochemistry, and counterions/salts (never drop fragments silently).
2. 3D embedding: `AllChem.EmbedMolecule(mol, AllChem.ETKDGv3())` (use `params.useRandomCoords = True` and higher `maxAttempts` for macrocycles/fused rings), followed by MMFF94 (fallback UFF) cleanup.
3. Conformers: for flexible molecules use `EmbedMultipleConfs` (`numConfs` ~20–200 scaled by rotatable bonds), rank with MMFF94, and report the energy spread; label a single conformer explicitly.
4. Charge & multiplicity: derive formal charge from the graph and multiplicity = unpaired electrons + 1; for open-shell/radicals/TM complexes, confirm with the user or source paper—never guess silently.
