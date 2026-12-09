# AI Computational Chemist (AICC 2.0)

Lightweight scientific playbooks and domain references for computational chemistry and materials science agents.

AICC gives capable models **what to calculate**, **how to avoid common physical and methodological traps**, and **practical rough how-to starting points**—without imposing heavy workflow state machines, rigid checklists, multi-hop procedure wrappers, or brittle scripts. The model adapts the guidance and writes clean Python/shell code directly for the system, evidence, and computing environment.

The collection supports general computational chemistry work (DFT, quantum chemistry, MD, machine-learning potentials, phonons, microkinetics, HPC execution) as well as **semi-automatic peer-review-driven computational research** (`tools/report/`). Harness-neutral: works with any agent that reads `AGENTS.md` and plain-text skills (`Claude Code`, `Codex`, `OpenCode`, `Pi`, `Cursor`, `Kimi Code`, `Qwen Code`, or custom loops).

## Layout

```text
AGENTS.md                      global agent playbook (agent.md symlinks here)
VERSION                        release version stamp (2.0.0)
STRUCTURE.md                   repository layout and contribution conventions
install.sh                     multi-harness installer (copies collection + rewrites paths)
knowledge/                     tool-agnostic science, modeling & visualization pitfalls (18 guides; NOT skills)
  README.md                    topic index across 18 domain guides
tools/                         12 focused code, platform, and deliverable skills
  vasp/                        periodic DFT + VASPKIT helpers + LOBSTER COHP/COOP bonding
  cp2k/                        Quickstep GPW/GAPW, opt/cell-opt, MD/PIMD, electronic analysis, NEB, spectroscopy
  gaussian/                    molecular QC + GaussView/formchk utilities + Multiwfn post-processing
  gromacs/                     biomolecular, ligand, liquid/interface, membrane/MARTINI MD & VMD handoff
  lammps/                      classical, reactive (ReaxFF), and MLP-driven MD (DeePMD, MACE)
  deepmd/                      DeePMD-kit datasets, training, validation, descriptor PCA, LAMMPS deployment
  phonopy/                     finite-displacement phonon calculations
  catmap/                      microkinetic modeling, TOF maps, volcano plots
  structure-prep/              periodic (pymatgen/ASE) & molecular (RDKit) structure prep & geometry checks
  ovito/                       headless atomistic rendering (Tachyon) and trajectory analysis
  hpc-submit/                  local / SSH / Slurm / PBS job submission, monitoring, and remote tmux (rsess)
  report/                      editable .docx calculation reports & peer-review response packages
benchmark/                     published v1.1 peer-review benchmark archive (cases, prompt, rubric, evaluations)
LICENSE                        license terms (CC BY-NC 4.0)
CITATION.cff                   citation metadata
```

Two shipped content layers stay cleanly separated (see `STRUCTURE.md`):

- **`knowledge/`** — tool-agnostic science, modeling traps, and publication figure standards that survive switching codes (start here).
- **`tools/`** — 12 focused operational skills covering engine templates, version/API traps, `references/errors.md` troubleshooting, cluster execution, and reports/peer-review responses.

## Installation

Run `./install.sh` from a target project directory for a self-contained install, or pass `--target` for a shared skills directory:

```bash
# Self-contained install in a working directory (wires .agents/skills + AGENTS.md + harness aliases)
cd /path/to/work && /path/to/AI-Computational-Chemist/install.sh

# Shared install into one harness skills directory
./install.sh --target ~/.codex/skills --harness codex --project /path/to/work
./install.sh --target ~/.claude/skills --harness claude --project /path/to/work
```

`install.sh` copies `knowledge/`, `tools/`, and `VERSION`, installs `AGENTS.md` (including linking `<harness>/AGENTS.md` in shared installs without overwriting custom non-AICC user files), rewrites cross-directory references to absolute paths, and cleans up obsolete v1/retired skills on `--force`. It does not install simulation codes, pseudopotentials, basis sets, or modify `~/.local/bin`.

**Python runtime:** scripts and inline analysis rely on standard `python3` or your site's scientific `conda`/`venv` environment (no hard dependency on `uv`).

**Manual install:** for harnesses that read `AGENTS.md` (or `CLAUDE.md`) and discover `tools/*/SKILL.md`, copy or symlink the 12 skill directories under `tools/` into your harness's skill path and place `AGENTS.md` in your working directory (`knowledge/` is a flat reference library, not a skill).

## Site environment (never committed)

This collection is site-agnostic: never assume hostnames, partitions, modules, accounts, or software paths. On any cluster, keep machine-specific operating details (scheduler, partitions, modules, code paths, Python/conda env, job templates) in **`~/.cluster-agents.md`** on the cluster itself (template: `tools/hpc-submit/references/cluster-guide-template.md`).

## Design principles

1. **Science over workflow bureaucracy**: focus on deciding the right observable, model, scale, and interpretation limits rather than enforcing rigid schemas or multi-skill router hops.
2. **Load selectively and adapt**: read only the `knowledge/` and `tools/` references relevant to the current decision.
3. **Let capable models code**: agents write clean, task-specific Python/shell scripts directly instead of fighting brittle wrapper scripts.
4. **Honesty and provenance are non-negotiable**: never fabricate inputs or convergence, keep method comparisons consistent, distinguish `reproduction` from `exploration`, report relative energies with units and file paths, and surface negative or contradictory results prominently.
5. **Reference values are starting points, not endorsements**: defaults in `tools/*/references/` are community starting points; published source settings and group conventions always override them.

## What changed in 2.0

- **Two clean layers (`knowledge/` + `tools/`):** removed the heavy `.research/` state-machine orchestrator, standalone `aicc` CLI, rigid wrapper scripts, and the separate `procedures/` routing layer (folding workflow/reproduction guardrails into `AGENTS.md` and merging peer-review response guidance into `tools/report/`).
- **Consolidated 12 high-signal skills:** folded `vaspkit` and `lobster` into `tools/vasp/`, `rsess` into `tools/hpc-submit/`, `multiwfn` into `tools/gaussian/`, and `mlp` into `knowledge/machine-learning-potentials.md` + `tools/lammps/`; deduplicated `cp2k`, `gromacs`, `deepmd`, and `structure-prep`, and removed empty example stubs. Existing v1 users upgrade cleanly with `./install.sh --force`.
- **Science-first routing:** elevated `knowledge/` (18 domain guides, now including publication figure composition and visual QA) to upfront reading before designing models or writing engine inputs.
- **Standard Python/conda support:** removed the hard `uv` runtime requirement so workflows work smoothly on HPC clusters using system `python3` or `conda`/`venv`.
- **Preserved v1.1 archive:** the original v1.1 orchestrator framework remains available at git tag `v1.1.0`, and `benchmark/` preserves the published v1.1 benchmark artifacts unmodified.

## Peer-review-replication benchmark

`benchmark/` preserves the published v1.1 evaluation archive reported in the AICC paper: five published Nature Communications papers whose review files contain explicit computational requests, redacted so the referees' questions remain answerable but the authors' computational answers are removed. Agents equipped with this skill collection answered the original referees' requests autonomously; a fixed six-dimension rubric with seven mandatory red flags then scored the agent reports head-to-head against the original authors' own calculations, executed end-to-end by independent LLM evaluators. The case fixtures, agent reports, task prompt, rubric, orchestration protocol, design rationale, and complete evaluator rating files are all included — see `benchmark/README.md`.

## License

This repository is licensed under [CC BY-NC 4.0](https://creativecommons.org/licenses/by-nc/4.0/) (see `LICENSE`). The redacted benchmark fixtures under `benchmark/cases/` are derivatives of open-access Nature Communications articles published under CC BY 4.0; original attribution is given by DOI in `benchmark/README.md`.

## Citation

If you use this collection or the benchmark, please cite the repository (see `CITATION.cff`) and the accompanying paper:

> R. Wang, J. Cai & J.-C. Liu. *A harness-neutral skill framework for agentic computational chemistry evaluated on peer-review-derived tasks.* Manuscript in preparation (2026).
