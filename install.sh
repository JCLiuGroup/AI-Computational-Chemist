#!/usr/bin/env sh
set -eu

usage() {
  cat <<'USAGE'
Usage: ./install.sh [options]

Install the AI Computational Chemist (AICC) skill and knowledge collection for
one or more agent harnesses. It does not install VASP, CP2K, Gaussian, GROMACS,
LAMMPS, pseudopotentials, basis sets, or licensed data.

Both modes COPY the collection to a stable location, REWRITE cross-references
(knowledge/..., tools/...) inside the copy to ABSOLUTE paths,
and SYMLINK (or copy) the skills into each harness's discovery directory.

  OUTSIDE the repo, no --target  -> self-contained install in the CURRENT directory,
      wired for every harness in --harness (default: all). One canonical skill store
      (.agents/skills/) + one AGENTS.md, with thin per-harness aliases:
        codex / kimi / pi / opencode : .agents/skills/   + AGENTS.md
        qwen (Qwen Code)             : .qwen/skills/      + QWEN.md
        claude (Claude Code)         : .claude/skills/    + CLAUDE.md
        zcode (ZCode)                : .zcode/skills/     + AGENTS.md (unverified)
      collection copy -> ./.auto-computational-chemist/

  INSIDE the repo, or with --target  -> shared install into one skills dir:
      copy   -> <dir-of-target>/.auto-computational-chemist/  (refs rewritten absolute)
      skills -> the target dir (default $CODEX_HOME/skills, ~/.codex/skills, ~/.claude/skills)
      guide  -> <dir-of-target>/{AGENTS,CLAUDE,QWEN}.md (installed if absent, or refreshed
                on --force when the existing file is AICC-managed; custom user files are
                never overwritten)

Absolute-path rewriting uses python3; without it, refs stay relative (with a warning).
An existing collection directory is never overwritten unless --force is passed.
With --force, obsolete v1/retired skills (e.g. research-orchestrator, comp-chem-workflow, vaspkit, lobster, rsess) are cleaned up.

Options:
  --harness LIST     Comma-separated harnesses, or "all" (default outside the repo).
                     Known: claude, codex, zcode, kimi, qwen, pi, opencode, generic.
                     (claudecode = claude.)
  --target DIR       Skill directory to install into (forces shared mode).
  --mode link|copy   Place each skill by symlink (link, default) or copy (copy).
  --project DIR      Also link instruction file(s) (AGENTS.md / CLAUDE.md / QWEN.md
                     per --harness, from the rewritten copy) into DIR.
  --force            Refresh an existing collection copy / replace existing skills.
  --dry-run          Print actions without changing files.
  -h, --help         Show this help.

Examples:
  cd /path/to/project && /path/to/install.sh                 # self-contained, all harnesses
  cd /path/to/project && /path/to/install.sh --harness claude,codex,pi,opencode
  ./install.sh --target ~/.codex/skills                      # shared install
USAGE
}

script_dir() {
  cd "$(dirname "$0")" >/dev/null 2>&1
  pwd -P
}

die() {
  printf '%s\n' "install.sh: $*" >&2
  exit 1
}

ALL_HARNESSES="claude codex zcode kimi qwen pi opencode"

harness_list() {
  case "$HARNESS" in
    all|"") printf '%s' "$ALL_HARNESSES" ;;
    *) printf '%s' "$HARNESS" | tr ',' ' ' ;;
  esac
}

has_harness() {
  for _h in $(harness_list); do
    [ "$_h" = "claudecode" ] && _h="claude"
    [ "$_h" = "$1" ] && return 0
  done
  return 1
}

TARGET_DIR=""
TARGET_EXPLICIT=0
MODE="link"
PROJECT_DIR=""
HARNESS="generic"
HARNESS_EXPLICIT=0
FORCE=0
DRY_RUN=0
COPIED=0
REPO_DIR="$(script_dir)"

while [ "$#" -gt 0 ]; do
  case "$1" in
    --target)
      [ "$#" -ge 2 ] || die "--target requires a directory"
      TARGET_DIR="$2"
      TARGET_EXPLICIT=1
      shift 2
      ;;
    --mode)
      [ "$#" -ge 2 ] || die "--mode requires link or copy"
      MODE="$2"
      shift 2
      ;;
    --project)
      [ "$#" -ge 2 ] || die "--project requires a directory"
      PROJECT_DIR="$2"
      shift 2
      ;;
    --harness)
      [ "$#" -ge 2 ] || die "--harness requires a comma-separated list or 'all'"
      HARNESS="$2"
      HARNESS_EXPLICIT=1
      shift 2
      ;;
    --force)
      FORCE=1
      shift
      ;;
    --dry-run)
      DRY_RUN=1
      shift
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      die "unknown option: $1"
      ;;
  esac
done

{ [ -d "$REPO_DIR/tools" ] || [ -d "$REPO_DIR/knowledge" ]; } \
  || die "cannot find tools/ or knowledge/ under $REPO_DIR"

PWD_RESOLVED="$(pwd -P)"
case "$PWD_RESOLVED/" in
  "$REPO_DIR/"*) INSIDE_REPO=1 ;;
  *) INSIDE_REPO=0 ;;
esac

case "$MODE" in
  link|copy) ;;
  *) die "--mode must be link or copy" ;;
esac

for _h in $(harness_list); do
  case "$_h" in
    claude|claudecode|codex|zcode|kimi|qwen|pi|opencode|generic) ;;
    *) die "unknown harness '$_h' (valid: $ALL_HARNESSES generic, or all)" ;;
  esac
done

if [ -z "$TARGET_DIR" ]; then
  if [ -n "${CODEX_HOME:-}" ]; then
    TARGET_DIR="$CODEX_HOME/skills"
    [ "$HARNESS_EXPLICIT" -eq 1 ] || HARNESS="codex"
  elif [ -d "$HOME/.codex" ]; then
    TARGET_DIR="$HOME/.codex/skills"
    [ "$HARNESS_EXPLICIT" -eq 1 ] || HARNESS="codex"
  else
    TARGET_DIR="$HOME/.claude/skills"
    [ "$HARNESS_EXPLICIT" -eq 1 ] || HARNESS="claude"
  fi
fi

absolute_from_original_cwd() {
  case "$1" in
    /*) printf '%s\n' "$1" ;;
    *) printf '%s/%s\n' "$PWD_RESOLVED" "$1" ;;
  esac
}

TARGET_DIR="$(absolute_from_original_cwd "$TARGET_DIR")"
if [ -n "$PROJECT_DIR" ]; then
  PROJECT_DIR="$(absolute_from_original_cwd "$PROJECT_DIR")"
fi

run() {
  printf '%s\n' "$*"
  if [ "$DRY_RUN" -eq 0 ]; then
    "$@"
  fi
}

mkdir_if_needed() {
  if [ ! -d "$1" ]; then
    run mkdir -p "$1"
  fi
}

link_rel() {
  _dest="$1"
  _target="$2"
  if [ -e "$_dest" ] || [ -L "$_dest" ]; then
    if [ "$FORCE" -eq 1 ]; then
      run rm -rf "$_dest"
    else
      printf 'skip existing: %s (use --force to replace)\n' "$_dest"
      return 1
    fi
  fi
  run ln -s "$_target" "$_dest"
  return 0
}

# copy_collection <dest> : copy tools/ knowledge/ + shipped AGENTS.md + top docs.
copy_collection() {
  _dest="$1"
  COPIED=0
  _planned_remove=0
  if [ -e "$_dest" ] && [ "$FORCE" -eq 1 ]; then
    run rm -rf "$_dest"
    _planned_remove=1
  fi
  if [ -e "$_dest" ] && [ "$_planned_remove" -eq 0 ]; then
    printf 'ERROR: refusing to reuse existing collection: %s\n' "$_dest" >&2
    printf '%s\n' 'Re-run with --force to replace it from this source.' >&2
    return 1
  fi
  run mkdir -p "$_dest"
  for item in tools knowledge STRUCTURE.md README.md VERSION; do
    [ -e "$REPO_DIR/$item" ] || continue
    run cp -R "$REPO_DIR/$item" "$_dest/$item"
  done
  if [ -f "$REPO_DIR/AICC_AGENTS.md" ]; then
    run cp "$REPO_DIR/AICC_AGENTS.md" "$_dest/AGENTS.md"
  elif [ -f "$REPO_DIR/AGENTS.md" ]; then
    run cp "$REPO_DIR/AGENTS.md" "$_dest/AGENTS.md"
  fi
  COPIED=1
}

OBSOLETE_SKILLS="research-orchestrator comp-chem-workflow literature-to-calculation review-response mlp vaspkit lobster rsess multiwfn"

cleanup_obsolete_skills() {
  _into="$1"
  [ "$FORCE" -eq 1 ] || return 0
  [ -d "$_into" ] || return 0
  for _obs in $OBSOLETE_SKILLS; do
    _path="$_into/$_obs"
    if [ -L "$_path" ]; then
      _ltgt="$(readlink "$_path" 2>/dev/null || true)"
      case "$_ltgt" in
        *.auto-computational-chemist*|*auto-computational-chemist*|*AI-Computational-Chemist*)
          printf 'removing obsolete v1 skill symlink: %s\n' "$_path"
          run rm -f "$_path"
          ;;
      esac
    elif [ -d "$_path" ] && [ -f "$_path/SKILL.md" ]; then
      if grep -q "name: $_obs" "$_path/SKILL.md" 2>/dev/null; then
        printf 'removing obsolete v1 skill directory: %s\n' "$_path"
        run rm -rf "$_path"
      fi
    fi
  done
}

is_aicc_instruction_file() {
  _f="$1"
  if [ -L "$_f" ]; then
    _ltgt="$(readlink "$_f" 2>/dev/null || true)"
    case "$_ltgt" in
      *.auto-computational-chemist*|*auto-computational-chemist*|*AI-Computational-Chemist*|AGENTS.md)
        return 0
        ;;
    esac
  fi
  if [ -f "$_f" ]; then
    if grep -qE 'Computational Chemistry — Agent Instructions|AI Computational Chemist \(AICC|<!-- aicc-version:' "$_f" 2>/dev/null; then
      return 0
    fi
  fi
  return 1
}

install_harness_instructions() {
  _hroot="$1"
  _coll="$2"
  # Only manage harness-root guide when TARGET_DIR is a standard ".../skills" directory.
  [ "$(basename "$TARGET_DIR")" = "skills" ] || return 0
  case "$HARNESS" in
    claude|claudecode) _iname="CLAUDE.md" ;;
    qwen)              _iname="QWEN.md" ;;
    *)                 _iname="AGENTS.md" ;;
  esac
  _dest="$_hroot/$_iname"
  if [ ! -e "$_dest" ] && [ ! -L "$_dest" ]; then
    run ln -s "$_coll/AGENTS.md" "$_dest"
    return 0
  fi
  if is_aicc_instruction_file "$_dest"; then
    if [ "$FORCE" -eq 1 ]; then
      run rm -f "$_dest"
      run ln -s "$_coll/AGENTS.md" "$_dest"
    else
      printf 'skip existing AICC instruction file: %s (use --force to upgrade)\n' "$_dest"
    fi
  else
    printf 'WARNING: preserving custom non-AICC %s (not overwritten).\n' "$_dest"
    printf '         To enable AICC 2.0 rules, include %s/AGENTS.md or pass --project DIR.\n' "$_coll"
  fi
}

warn_legacy_cli() {
  _aicc_bin=""
  if [ -e "${HOME:-}/.local/bin/aicc" ]; then
    _aicc_bin="$HOME/.local/bin/aicc"
  elif command -v aicc >/dev/null 2>&1; then
    _aicc_bin="$(command -v aicc)"
  fi
  if [ -n "$_aicc_bin" ]; then
    printf 'NOTE: legacy v1 CLI detected at %s. AICC 2.0 does not use the v1 orchestrator CLI; consider removing it.\n' "$_aicc_bin"
  fi
}

aicc_version() {
  if [ -f "$REPO_DIR/VERSION" ]; then
    tr -d ' \t\r\n' < "$REPO_DIR/VERSION"
  else
    printf '%s' "2.0"
  fi
}

# rewrite_refs <collection_dir> : rewrite root-relative knowledge/ and tools/
# refs in the copy's *.md files to absolute paths based at <collection_dir>.
rewrite_refs() {
  _coll="$1"
  if ! command -v python3 >/dev/null 2>&1; then
    printf 'WARNING: python3 not found; skipping absolute-path rewrite -- refs stay relative.\n' >&2
    return 0
  fi
  printf 'rewriting cross-refs to absolute base: %s\n' "$_coll"
  if [ "$DRY_RUN" -eq 1 ]; then
    printf '(dry-run: would rewrite knowledge/ and tools/ refs in *.md)\n'
    return 0
  fi
  python3 - "$_coll" <<'PY'
import os, re, sys
base = os.path.realpath(sys.argv[1])
pat = re.compile(r'(?<![\w./-])(knowledge|tools)/')
changed = 0
for root, _dirs, files in os.walk(base):
    for f in files:
        if not f.endswith(".md"):
            continue
        p = os.path.join(root, f)
        try:
            s = open(p, encoding="utf-8").read()
        except Exception:
            continue
        n = pat.sub(lambda m: base + "/" + m.group(1) + "/", s)
        if n != s:
            open(p, "w", encoding="utf-8").write(n)
            changed += 1
print("  rewrote refs in %d markdown file(s)" % changed)
PY
}

install_skill_into() {
  _src="$1"
  _into="$2"
  _name="$(basename "$_src")"
  _dest="$_into/$_name"
  if [ -e "$_dest" ] || [ -L "$_dest" ]; then
    if [ "$FORCE" -eq 1 ]; then
      run rm -rf "$_dest"
    else
      printf 'skip existing skill: %s (use --force to replace)\n' "$_dest"
      return 1
    fi
  fi
  if [ "$MODE" = "link" ]; then
    run ln -s "$_src" "$_dest"
  else
    run cp -R "$_src" "$_dest"
  fi
  return 0
}

install_project_file() {
  [ -n "$PROJECT_DIR" ] || return 0
  [ -d "$PROJECT_DIR" ] || die "--project directory does not exist: $PROJECT_DIR"
  _coll="$1"
  link_rel "$PROJECT_DIR/AGENTS.md" "$_coll/AGENTS.md" || :
  if has_harness claude; then link_rel "$PROJECT_DIR/CLAUDE.md" "$_coll/AGENTS.md" || :; fi
  if has_harness qwen; then link_rel "$PROJECT_DIR/QWEN.md" "$_coll/AGENTS.md" || :; fi
}

install_to_cwd() {
  collection_dir="$PWD_RESOLVED/.auto-computational-chemist"
  skills_dir="$PWD_RESOLVED/.agents/skills"

  printf 'Self-contained install into %s\n' "$PWD_RESOLVED"
  printf '  collection copy : %s\n' "$collection_dir"
  printf '  harnesses       : %s\n\n' "$(harness_list)"

  copy_collection "$collection_dir" || die "could not create collection copy"
  [ "$COPIED" -eq 1 ] && rewrite_refs "$collection_dir"

  mkdir_if_needed "$skills_dir"
  cleanup_obsolete_skills "$skills_dir"
  count=0
  for skill_dir in "$REPO_DIR"/tools/*; do
    [ -f "$skill_dir/SKILL.md" ] || continue
    name="$(basename "$skill_dir")"
    if install_skill_into "$collection_dir/tools/$name" "$skills_dir"; then
      count=$((count + 1))
    fi
  done
  link_rel "$PWD_RESOLVED/AGENTS.md" "$collection_dir/AGENTS.md" || :

  if has_harness claude; then
    mkdir_if_needed "$PWD_RESOLVED/.claude"
    link_rel "$PWD_RESOLVED/.claude/skills" "../.agents/skills" || :
    link_rel "$PWD_RESOLVED/CLAUDE.md" "AGENTS.md" || :
  fi
  if has_harness qwen; then
    mkdir_if_needed "$PWD_RESOLVED/.qwen"
    link_rel "$PWD_RESOLVED/.qwen/skills" "../.agents/skills" || :
    link_rel "$PWD_RESOLVED/QWEN.md" "AGENTS.md" || :
  fi
  if has_harness zcode; then
    mkdir_if_needed "$PWD_RESOLVED/.zcode"
    link_rel "$PWD_RESOLVED/.zcode/skills" "../.agents/skills" || :
  fi

  install_project_file "$collection_dir"

  printf '\nInstalled AICC %s (%s skills); canonical store: .agents/skills/ ; refs rewritten absolute under %s\n' "$(aicc_version)" "$count" "$collection_dir"
  printf 'NOTE: absolute refs mean the directory is not movable (re-run install if relocated).\n'
  warn_legacy_cli
  printf 'Next: restart/refresh your agent session so it reloads skill metadata.\n'
}

# ---- Outside the repo with no explicit --target: self-contained, multi-harness. ----
if [ "$INSIDE_REPO" -eq 0 ] && [ "$TARGET_EXPLICIT" -eq 0 ]; then
  [ "$HARNESS_EXPLICIT" -eq 1 ] || HARNESS="all"
  install_to_cwd
  exit 0
fi

# ---- Shared install (inside the repo, or explicit --target). ----
harness_root="$(dirname "$TARGET_DIR")"
collection_dir="$harness_root/.auto-computational-chemist"
printf 'Shared install (AICC %s)\n' "$(aicc_version)"
printf '  skills target   : %s\n' "$TARGET_DIR"
printf '  collection copy : %s\n\n' "$collection_dir"

copy_collection "$collection_dir" || die "could not create collection copy"
[ "$COPIED" -eq 1 ] && rewrite_refs "$collection_dir"

mkdir_if_needed "$TARGET_DIR"
cleanup_obsolete_skills "$TARGET_DIR"
installed=0
for skill_dir in "$REPO_DIR"/tools/*; do
  [ -f "$skill_dir/SKILL.md" ] || continue
  name="$(basename "$skill_dir")"
  if install_skill_into "$collection_dir/tools/$name" "$TARGET_DIR"; then
    installed=$((installed + 1))
  fi
done

install_harness_instructions "$harness_root" "$collection_dir"
install_project_file "$collection_dir"

printf '\nInstalled AICC %s (%s skills) into %s\n' "$(aicc_version)" "$installed" "$TARGET_DIR"
printf 'Collection copy : %s  (cross-refs rewritten to absolute)\n' "$collection_dir"
printf 'Mode: %s   Harness: %s\n' "$MODE" "$HARNESS"
printf 'NOTE: re-run install with --force after updating this repository.\n'
warn_legacy_cli
printf 'Next: restart or refresh your agent session so it reloads skill metadata.\n'
