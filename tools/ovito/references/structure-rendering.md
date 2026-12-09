# Structure Rendering

> Load this when: making static atomistic figures from POSCAR/CONTCAR/CIF/XYZ/trajectory frames, especially CPK-filled views, ball-and-stick views, or quick ASE comparison renders.

This note covers reproducible static structure figures on Linux, including headless runs. Prefer OVITO Python when the figure needs explicit visual style control, bonds, particle type colors, trajectory frames, or a renderer such as Tachyon. ASE's built-in image writer is useful for quick side/top/isometric previews and cross-checking whether the camera/view is sensible.

## Choose the rendering path

| Need | Recommended path | Notes |
|---|---|---|
| quick structure preview | ASE PNG writer | Fast and simple; good for side/top/isometric checks before spending time on styling |
| filled atomic spheres / CPK-like figure | OVITO Python, no bond modifier | Keep type radii at OVITO defaults unless a smaller visual radius is needed |
| ball-and-stick structure figure | OVITO Python + `CreateBondsModifier` | Set pairwise cutoffs, shrink particle type radii, and use particle-colored bonds |
| trajectory frame or animation | OVITO Python | Fix frame, camera, renderer, image size, and modifier parameters |
| ray-traced publication-style image | OVITO Tachyon or ASE -> POV-Ray | OVITO Tachyon is usually easier to automate; ASE -> POV-Ray may need camera and `.ini` cleanup |

Do not commit rendered figures unless they are deliberately small, verified examples. For normal work, record the script, input path, OVITO/ASE versions, view, style parameters, and output path.

## Headless checks

Check the Python packages and OVITO version:

```bash
python - <<'PY'
import ovito
import ase
print("ovito", ovito.version_string)
print("ase", ase.__version__)
PY
```

For headless rendering, a GUI display is not required when OVITO's Tachyon renderer works:

```python
from ovito.vis import TachyonRenderer, Viewport
```

If importing OVITO in a conda environment emits a PyPI/Qt warning but headless rendering succeeds, record the warning in local notes. If rendering later fails with Qt/OpenGL errors, reinstall OVITO using the package source recommended by the official OVITO installation page.

## OVITO CPK-filled view

Use this for a compact, filled-sphere structure figure. It is often the first useful OVITO render for a slab or cluster.

```python
import warnings
warnings.filterwarnings("ignore", message=".*OVITO.*PyPI")

from ovito.io import import_file
from ovito.vis import TachyonRenderer, Viewport

pipeline = import_file("CONTCAR")
pipeline.add_to_scene()

viewport = Viewport(type=Viewport.Type.Front)
viewport.zoom_all()
viewport.render_image(
    filename="structure_cpk_front.png",
    size=(1200, 850),
    renderer=TachyonRenderer(),
)
```

Use `Viewport.Type.Top`, `Viewport.Type.Front`, and `Viewport.Type.Perspective` for quick alternatives. For final figures, save exactly which view was used.

## OVITO ball-and-stick view

Ball-and-stick figures require bonds. For chemical systems, prefer pairwise cutoffs over one global cutoff; a single global cutoff can create unphysical bonds in multi-element slabs or clusters.

```python
import warnings
warnings.filterwarnings("ignore", message=".*OVITO.*PyPI")

from ovito.io import import_file
from ovito.modifiers import CreateBondsModifier
from ovito.vis import TachyonRenderer, Viewport

pipeline = import_file("CONTCAR")

# OVITO uses per-particle-type radii when they exist. Mutate the type radii
# directly; changing particles.vis.radius alone may not affect the render.
ptype_prop = pipeline.source.data.particles_.particle_types_
for particle_type in ptype_prop.types:
    mutable_type = ptype_prop.make_mutable(particle_type)
    if mutable_type.name == "O":
        mutable_type.radius = 0.22
    elif mutable_type.name in {"Ti", "Pt"}:
        mutable_type.radius = 0.32 if mutable_type.name == "Ti" else 0.36

bonds = CreateBondsModifier(mode=CreateBondsModifier.Mode.Pairwise)
bonds.set_pairwise_cutoff("Ti", "O", 2.25)
bonds.set_pairwise_cutoff("Pt", "O", 2.45)

# OVITO can color a bond by its endpoint particles. Leave this enabled for
# two-color bonds instead of forcing all bonds to one color.
bonds.vis.width = 0.14
bonds.vis.use_particle_colors = True
bonds.vis.coloring_mode = bonds.vis.ColoringMode.ByParticle

pipeline.modifiers.append(bonds)
data = pipeline.compute()
print("atoms", data.particles.count)
print("bonds", data.particles.bonds.count if data.particles.bonds else 0)

pipeline.add_to_scene()
viewport = Viewport(type=Viewport.Type.Front)
viewport.zoom_all()
viewport.render_image(
    filename="structure_ballstick_front.png",
    size=(1200, 850),
    renderer=TachyonRenderer(),
)
```

Tune radii and bond widths together:

- if bonds disappear behind atoms, shrink the per-type radii first
- if atoms look too small, increase type radii and reduce bond width slightly
- if the figure is too dense, remove same-metal or long metal-metal cutoffs unless those bonds are chemically meaningful
- if colored bonds become single-color, check that `use_particle_colors=True` and `coloring_mode=ColoringMode.ByParticle`
- if two species render in near-identical default colors (common for a supported metal vs. the substrate cation — e.g. both grey), override the per-type color so the active species stands out

Always report the pairwise cutoffs used to create bonds. They are figure parameters, not proof of bonding.

## Model figures for a report: useful views and property coloring

Use the structure that supports the result (see `tools/report` and
`knowledge/scientific-visualization.md`). For a relaxed VASP model, use final `CONTCAR`
or a documented copy; label initial or diagnostic views as such. Orthographic top +
side views (`Viewport.Type.Top`, `Viewport.Type.Front`, `projection_matrix` / standard
orthographic views) are often useful for slabs, but choose the projection and number of
views for the question. Perspective can clarify a 3D arrangement, not provide a
quantitative distance scale.

One useful report layout combines top and side renders with panel labels; separate
figures or a single informative view may suit another question better:

```text
left: (a) orthographic top view    right: (b) zoomed orthographic side view
```

The side view should usually be zoomed or cropped to the slab, adsorbate, and active
site; crop out empty vacuum for ordinary model figures. Empty vacuum often dominates a
side view while adding no information. Keep the full vacuum/cell height only when the
figure is about vacuum spacing, dipole correction, work-function plateaus, or
periodic-boundary geometry. Record any crop/zoom operation with the figure provenance,
and do not crop away periodic images or artifacts that are relevant to the claim.

**Show a per-atom quantity where spatial context matters** by storing the quantity as a
particle property (e.g., an extra column `Charge` in extended XYZ written from `ACF.dat`
via ASE/pymatgen) and applying OVITO's `ColorCodingModifier` with a colorbar legend. A
table or numerical plot is also appropriate when it communicates the result more clearly.

**Use a diverging red-white-blue scale for signed charge maps** (e.g., symmetric range
about `0`, red = positive, white = 0, blue = negative) so the *sign* is read directly —
far clearer than a sequential map (viridis) for signed charge. Label the decisive atoms
cleanly (or add a `PythonViewportOverlay`) without overlapping text. Always state the
colorbar property, units, and range in the caption; a charge color map is not proof of
charge transfer (`knowledge/electronic-structure.md`).

**Keep element identity clear in property-colored views.** A same-view plain companion
is useful when property colors obscure element identity; readable labels or a key may
suffice for a simple figure. When pairing `(a)` plain element colors and `(b)`
property-colored atoms, match camera, projection, ball-stick setting, crop/zoom, and
atom labels so the comparison is interpretable.

## ASE quick side/top/isometric preview

ASE's PNG writer is a good lightweight check before final OVITO styling. For VASP
relaxation outputs, preview `CONTCAR`; use `POSCAR` only for input/model-review
previews or when it is a documented copy of `CONTCAR`.

```python
from ase.io import read, write

atoms = read("CONTCAR")

write(
    "structure_side.png",
    atoms,
    rotation="90x,0y,0z",
    show_unit_cell=2,
    radii=0.55,
    scale=80,
)

write(
    "structure_top.png",
    atoms,
    rotation="0x,0y,0z",
    show_unit_cell=2,
    radii=0.55,
    scale=80,
)

write(
    "structure_iso.png",
    atoms,
    rotation="60x,0y,35z",
    show_unit_cell=2,
    radii=0.55,
    scale=80,
)
```

ASE previews are especially useful for slab orientation. If the ASE side view and OVITO front view disagree about what is visible, inspect the cell axes and chosen viewport before using either figure.

## Image sanity checks

Programmatic image existence is not enough; a render can complete and still be visually blank or misframed. At minimum, check file size and color range:

```python
from PIL import Image, ImageStat

image = Image.open("structure_ballstick_front.png").convert("RGB")
print(image.size, ImageStat.Stat(image).extrema)
```

An extrema range of `(255, 255)` for all RGB channels usually means a blank white image. A nonblank range does not guarantee a good figure; still inspect the image before reporting or committing it as an example.

## ASE -> POV-Ray caveats

ASE can write POV-Ray scenes, but the path is less robust than OVITO Tachyon in automated headless use. Known issues to check:

- the generated `.ini` may contain floating-point `Width=` or `Height=` values; POV-Ray expects integers
- the generated camera may need an explicit viewing angle
- rendering can finish successfully while the object is outside the camera frame

Use ASE -> POV-Ray only when the wrapper script verifies the final PNG is nonblank and visually framed. For routine structure figures, prefer OVITO Tachyon or ASE's direct PNG writer.
