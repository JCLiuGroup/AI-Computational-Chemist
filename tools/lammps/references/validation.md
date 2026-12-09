# Validating LAMMPS Simulations

> Load this when: judging whether an MD run is usable — setup sanity, equilibration evidence, stability, and what may be computed from which segment.

## Pre-run

- Pair style + potential files exist; atom types map to the intended species (check masses and `pair_coeff` element order!); `units` and `atom_style` are consistent with the pair style (table in `running.md`).
- Check `timestep` and thermostat/barostat damping constants against `units` (`real`: fs, `metal`: ps — a 1000× mismatch causes instant blowup; `Tdamp ≈ 100×dt`, `Pdamp ≈ 1000×dt` in *time* units, not steps).
- Check data-file box bounds, periodic `boundary` flags, and molecular image flags (wrapped molecules across PBC cause `Bond atoms missing`).
- Minimization succeeds before dynamics (`minimize 1.0e-8 1.0e-10 5000 50000`); a structure that won't minimize will not survive MD.
- ReaxFF: `fix qeq/reaxff` present; ffield covers all elements and was fitted for this chemistry.
- MLP pair styles: model validated for this composition/T-range (`tools/deepmd/SKILL.md` for DeePMD; `knowledge/machine-learning-potentials.md` for MACE and other MLPs).

## Post-run

Inspect `log.lammps` directly (or with a short Python script) to verify every `run` segment ended cleanly with a `Loop time` footer (interrupted segments without `Loop time` are incomplete), zero `ERROR` / `Lost atoms` / `Non-numeric` lines, all finite thermo values (no `NaN`/`Inf`), and acceptable `TotEng` relative drift for NVE segments.

## Equilibration evidence (required before any production observable)

- T and P fluctuate around targets with no drift; density plateaued (NPT).
- Observables computed only over the production segment — never across equilibration.
- Statistical honesty: report block averages or standard errors over independent segments, not single-frame values.

## Stability bars

| Check | Bar |
|---|---|
| NVE total-energy drift | ≲ 1e-4 of \|E\| per ns (timestep too large if exceeded) |
| Lost atoms | zero — any loss invalidates the trajectory |
| Temperature spikes at start | tolerate brief equilibration transient only; persistent spikes = bad geometry or timestep |
| Bond/charge blowups (ReaxFF) | inspect species.out; nonsense species = timestep or ffield misuse |

## Provenance to preserve

Input script, data file + its construction provenance, potential file identity (name/version/source — not the contents if licensed), log file, dump files, restart files, and the random seed.
