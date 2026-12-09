# GROMACS System Preparation (Biomolecules, Ligands, Liquids, Interfaces & Membranes)

> Load this when: turning structures into a solvated/ionized GROMACS system across biomolecules, protein–ligand complexes, bulk liquids/mixtures, interfaces, or lipid membranes. Topology directive rules (`[ defaults ]`, `[ atomtypes ]` include order) live in `references/topology-and-force-fields.md`.

## 1. Intake & Standard Biomolecular Route (`pdb2gmx`)

A syntactically valid PDB is not automatically a chemically complete model. Before converting, resolve and record: biological assembly/chains, missing residues/atoms, alternate locations, retained crystallographic waters/ions, protonation/histidine tautomers (e.g. PROPKA/H++/PDB2PQR evidence), termini, and disulfides. Preserve source PDBs untouched.

```bash
gmx pdb2gmx -f clean.pdb -o processed.gro -p topol.top -i posre.itp -water tip3p
gmx editconf -f processed.gro -o boxed.gro -bt dodecahedron -d <edge_distance_nm>
gmx solvate -cp boxed.gro -cs spc216.gro -o solvated.gro -p topol.top
gmx grompp -f ions.mdp -c solvated.gro -p topol.top -o ions.tpr -po ions-mdout.mdp -pp ions-processed.top
gmx genion -s ions.tpr -o ionized.gro -p topol.top -pname <CATION> -nname <ANION> -neutral -conc <MOLARITY>
```

- Use `-ignh` only when input hydrogens should be regenerated; use `-ter` / `-inter` when explicit termini/protonation selections are needed, and record all interactive selections and reported net charge.
- **Nucleic acids:** sensitive to cation/salt model, water model, and force field; equilibrate with staged restraints and record strand/termini definitions.
- **Index groups (`gmx make_ndx`):** keep temperature-coupling groups physically meaningful and non-overlapping (avoid tiny isolated groups); use separate fit vs measurement groups during analysis (e.g. fit backbone, measure ligand RMSD).

## 2. Ligands, Cofactors & Non-Standard Residues

`pdb2gmx` is a residue-template converter, **not** a small-molecule parameterizer. Choose a parameterization route strictly compatible with the host force field (never mix AMBER/CHARMM/GROMOS/OPLS 1-4 rules or water/ion sets):

| Route | Host FF family | Watch-outs |
|---|---|---|
| GAFF/GAFF2 (AmberTools / Antechamber / ACPYPE) | AMBER | Record charge method (RESP vs AM1-BCC), net charge, GAFF version |
| CGenFF / CHARMM-GUI / ParamChem | CHARMM | Inspect penalty scores—high penalties require validation or QM dihedral/charge fitting |
| ATB / GROMOS or OPLS routes | GROMOS / OPLS | Match water/ion/1-4 conventions strictly |

**Merging a ligand into `topol.top`:**
1. Verify bond order, protonation, stereochemistry, net charge, and atom order against the `.itp` (converters can reorder atoms).
2. Include any new **`[ atomtypes ]` immediately after the parent force field and BEFORE ALL `[ moleculetype ]` blocks**, then `#include "ligand.itp"` before `[ system ]`, and append coordinates in the **exact molecule-block order** listed in `[ molecules ]`.
3. Generate ligand restraints (`gmx genrestr -f ligand.gro -n ligand.ndx -o posre_ligand.itp`) and `#include` inside the ligand `[ moleculetype ]` under `#ifdef POSRES_LIGAND`.
4. Metal centers, covalent inhibitors, and redox cofactors are scientific choices—do not patch them with ad hoc LJ + arbitrary bonds.

## 3. Bulk Liquids, Mixtures & Interfaces

- **`gmx insert-molecules`** alters coordinates only—verify molecule-block order and update `[ molecules ]` explicitly.
- **Packmol unit trap:** Packmol uses **Å**, whereas GROMACS `.gro` uses **nm** (10× factor). Convert once, check box dimensions numerically, and preserve exact `[ molecules ]` order.
- **Liquid/vapor or solid/liquid slabs:** never apply isotropic pressure coupling across a vacuum direction (use NVT or appropriate directional coupling); center on the slab before `gmx density -s md.tpr -f centered.xtc -d Z -sl 200`, and disclose whether profiles average one or two interfaces. Treat ad hoc classical LJ nanomaterial surfaces as exploratory; use `lammps`, `vasp`, or `cp2k` for many-body metals, charge transfer, or reactive surfaces.

## 4. Lipid Membranes & MARTINI Coarse-Grained Models

- Align the bilayer normal along **`z`**, center the membrane with sufficient hydration/salt to avoid periodic-image interactions, and **remove any waters/ions trapped inside the hydrophobic core** as complete molecules before production.
- **Pressure coupling:** use **`pcoupltype = semiisotropic`** (`ref-p = 1.0 1.0`, `compressibility = 4.5e-5 4.5e-5` as starting form; follow FF/CHARMM-GUI recommendations, avoiding Berendsen in production).
- **Equilibration & checks:** mixed/asymmetric membranes and embedded membrane proteins need long equilibration—verify plateau in area per lipid (`Lx * Ly / N_leaflet`, stating leaflet handling), bilayer thickness (`gmx density -d Z`), protein tilt/depth, and zero leaflet collapse before production analysis (`gmx msd -lateral z` on `-pbc nojump` for lateral diffusion; `gmx order` for tail order).
- **MARTINI / CG:** uses larger timesteps, elastic networks, and scaled kinetics—never compare CG timescales directly to all-atom kinetics without stating the scaling convention and limitations.
