# Repository Structure Convention

How this collection is organized and how to extend it.

## Top-level taxonomy

```text
AGENTS.md        global agent playbook (agent.md symlinks here)
knowledge/       tool-agnostic science, modeling & visualization pitfalls (18 guides; NOT skills)
tools/           12 focused code/platform/deliverable skills:
                 vasp (incl. VASPKIT & LOBSTER), cp2k, gaussian (incl. Multiwfn),
                 gromacs, lammps, deepmd, phonopy, catmap, structure-prep, ovito,
                 hpc-submit (incl. remote rsess), report (reports & peer-review responses)
benchmark/       published v1.1 peer-review benchmark archive (cases, prompt, rubric, evaluations)
```

**Two shipped content layers — stop there:**

- **`knowledge/`** — *the science itself*: what to calculate, equations, sign conventions, modeling traps, and figure/interpretation standards. Survives switching codes. Flat Markdown docs with `knowledge/README.md` as the index (not skills).
- **`tools/<name>/`** — *how to operate one code, platform, or deliverable*: setup starting points, API/engine traps, validation criteria, and `references/errors.md` troubleshooting.

The test for `tools/` vs. `knowledge/`: **"would this still be true if you switched codes?"** Yes → `knowledge/`; no → `tools/<code>/`.

## Three loading tiers (for skills in `tools/`)

1. **Frontmatter `description`** — concise routing key (`name` must match the folder name and stay globally unique).
2. **`SKILL.md`** — short table of contents: when to use, required inputs, situation-indexed route map, and key guardrails.
3. **`references/` (+ optional verified `examples/`)** — loaded selectively on demand. Keep references dense and front-loaded so agents never lose critical traps to output truncation.

## Canonical per-tool layout

```text
tools/<name>/
  SKILL.md                # short TOC + situation map
  references/
    running.md            # templates, parameter starting points, task rules
    validation.md         # preflight + post-run convergence & physical checks
    errors.md             # symptom -> cause -> fix troubleshooting
    <topic>.md            # focused topic files as needed (add resources.md only for curated external indexes)
  examples/               # optional — ONLY when verified real examples exist (no empty stub dirs)
```

Write guidance that helps a capable model decide what to do and write its own clean task-specific scripts—do not add brittle wrapper scripts, mandatory state schemas, or heavy orchestration frameworks. Only genuine runtime utilities that cannot be replaced by short inline code (e.g., `tools/hpc-submit/scripts/wait_for_job.sh` or `tools/hpc-submit/scripts/rsess`) belong under `scripts/`.

## File & example conventions

- **Canonical names stay consistent across tool skills** (`running.md`, `validation.md`, `errors.md`).
- Open every reference file with a one-line `> Load this when: ...` (or `> Covers: ...` in `knowledge/`) scope header.
- **Verified examples only:** create `examples/<case>/` only when an example was actually run and verified, with compact inputs, `README.md` (recording software version/date/demonstrated point), and `expected-output.md` (never bulky raw outputs, `POTCAR`s, or empty placeholder directories).
- **Index discipline:** whenever adding, moving, or removing files, update `SKILL.md`, `knowledge/README.md`, `AGENTS.md`, and `install.sh` so no dead references remain.
- **Cross-references are repo-root-relative:** pointers leaving the current skill (`knowledge/...`, `tools/<skill>/...`) start from repo root so `install.sh` rewrites them cleanly. Paths within a skill stay skill-relative (`references/running.md`).
- **Site neutrality:** never commit hostnames, partitions, module names, accounts, or private paths. Use placeholders (`<PARTITION>`, `<LOAD_CODE>`, `<MPI_LAUNCH>`) in templates and keep real site facts in `~/.cluster-agents.md`.
- **Licensing and large files:** never commit `POTCAR`, licensed force fields/potentials, copyrighted manuals, or bulky binaries (`WAVECAR`, `CHGCAR`, `.chk`, trajectories). Local manual copies go in gitignored `manuals/`.
- **Defaults are starting points, not endorsements:** published source settings and established group conventions always override defaults in `references/`.
