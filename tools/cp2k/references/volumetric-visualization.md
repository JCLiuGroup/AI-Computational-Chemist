# CP2K Volumetric Visualization and Cube Workflows

> Load this when: printing or rendering CP2K `.cube` fields (electron density, spin density, MOs, ELF, Hartree potential, charge-density differences) or exporting Molden files for Multiwfn. For shared PyVista 3D isosurface / 2D slice plotting patterns, see `tools/vasp/references/volumetric-visualization.md` and `knowledge/scientific-visualization.md`.

## 1. Generating CP2K Fields (`&DFT/&PRINT`)

Verify exact print subsections against the installed CP2K manual:

```text
&DFT
  &PRINT
    &E_DENSITY_CUBE
      STRIDE 1 1 1
    &END E_DENSITY_CUBE
    &V_HARTREE_CUBE
      STRIDE 1 1 1
    &END V_HARTREE_CUBE
    &MO_CUBES
      NHOMO 2
      NLUMO 2
      WRITE_CUBE T
    &END MO_CUBES
    &ELF_CUBE
      STRIDE 1 1 1
    &END ELF_CUBE
  &END PRINT
&END DFT
```

- **File size & grid:** use `STRIDE` or narrow `NHOMO`/`NLUMO` windows during exploration; regenerate at full grid for final figures.
- **Charge-density difference (`Delta rho = rho_AB - rho_A - rho_B`):** compute combined system and frozen fragments in the **identical cell, grid (`CUTOFF`/`REL_CUTOFF`/`STRIDE`), functional, basis/potential, k-policy, and spin settings**—do not relax fragments. Use `cubecruncher`, Multiwfn, or Python subtraction on identical grids, and report equal `±` isosurface magnitudes with explicit accumulation/depletion colors.
- **MO phase & spin sign:** orbital phase is arbitrary across separate runs; state spin-density convention (`rho_alpha - rho_beta`).
- **Molden / Multiwfn trap:** CP2K `MO_MOLDEN` is Gamma-only and often requires adding `[Cell]` and pseudopotential valence metadata before Multiwfn analysis (`tools/gaussian/references/postprocessing-multiwfn.md`).

## 2. Reading & Inspecting `.cube` Files in Python

Use the site's scientific `conda`/`venv` environment (or create a local venv with `python3 -m venv .venv-vis` + `pip install ase pyvista vtk scipy matplotlib pillow numpy`). Always inspect percentiles before picking an isovalue (nuclear/core peaks dominate raw min/max):

```python
from ase.io.cube import read_cube_data
import numpy as np

rho, atoms = read_cube_data("density.cube")
print(atoms.get_chemical_formula(), atoms.cell.array.shape, rho.shape)
print("min/max:", float(np.nanmin(rho)), float(np.nanmax(rho)))
print("percentiles:", np.percentile(rho, [1, 5, 50, 95, 99]))
```

For headless PyVista 3D isosurfaces (`StructuredGrid` with Fortran-order `ravel(order="F")`) and arbitrary-plane 2D slices (`scipy.ndimage.map_coordinates`), adapt the script pattern in `tools/vasp/references/volumetric-visualization.md` using `rho` and `atoms.cell.array` from `read_cube_data`, and run a nonblank PNG check before inserting into reports.
