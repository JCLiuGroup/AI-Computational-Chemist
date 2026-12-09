# Persistent Remote Shell Sessions (`rsess`)

> Load this when: driving a remote HPC cluster over SSH from a laptop/workstation where state (working directory, loaded modules, conda env, background jobs) must persist across commands without terminal-wrapping corruption. Skip this file when already running natively on the target cluster.

`scripts/rsess` wraps SSH (`ControlMaster`) + remote `tmux` (isolated socket `-L rsess`) + per-command output files (`~/.rsess/runs/<session>/<id>.out`) so commands return clean stdout/stderr and true exit codes.

## Setup & Commands

Put all connection facts (`HostName`, `User`, `Port`, `ProxyJump`, `IdentityFile`, `ControlMaster`) in `~/.ssh/config`. Optional `~/.rsess/config` overrides defaults (see `rsess.config.example`).

```text
scripts/rsess probe  <target>                 check remote tmux availability/version
scripts/rsess open   [--upload-tmux] <topic> <target>
                                              open per-topic session; prints NAME
scripts/rsess run    <session> <cmd...>       run cmd; returns stdout+stderr + real exit code
scripts/rsess send   <session> <keys...>      raw keys + Enter (REPLs, daemons, C-c)
scripts/rsess peek   <session> [lines]        capture last N lines of live pane (default 120)
scripts/rsess list                            list sessions with alive/dead status
scripts/rsess close  <session> [--purge-logs] kill session + clean run files
scripts/rsess gc                              prune locally tracked dead sessions
```

- **One session per topic per host**; close finished sessions (`rsess close`).
- **Default to `run`** for commands; use `RSESS_TIMEOUT=600 scripts/rsess run ...` for slow commands (default `120s`; on timeout the command stays alive—inspect with `peek`). Use `send` + `peek` for interactive prompts or starting scheduler-free background jobs.
- **File transfer:** use standard `scp` / `rsync -avzP` with the same SSH target alias—never paste files through a terminal pane.
- **Missing remote `tmux`:** prefer loading a site `tmux` module or installing `tmux` in the user's conda/home environment (**ask user confirmation before installing on a remote**). No binary is bundled in this repository; if the user supplies a matching static `tmux` binary via `RSESS_LOCAL_TMUX=/path/to/tmux`, `--upload-tmux` installs it to `~/.bin/tmux`.

## Preflight & Troubleshooting

Preflight: `ssh <target> hostname` works without password prompt → `scripts/rsess probe <target>` reports usable `tmux` → `scripts/rsess run <session> hostname` and `peek <session> 5` show a clean shell prompt.

| Symptom | Likely cause | Fix |
|---|---|---|
| `cannot reach <target> over ssh` | `~/.ssh/config` or key/agent issue | Verify `ssh <target> hostname` manually first |
| `no usable tmux on '<target>'` | `tmux` missing or `< 1.8` | Load remote `tmux` module, install via conda (with approval), or supply a matching static binary via `RSESS_LOCAL_TMUX` |
| `run` times out (exit 124) | Command exceeded `RSESS_TIMEOUT` | Command is still running; `peek` to inspect or raise `RSESS_TIMEOUT` |
| Session listed as `DEAD` | Remote reboot, OOM, or `tmux kill-session` | `rsess close <session>` and open a fresh session |
| `Disk quota exceeded` on remote | `~/.rsess` logs accumulated | Run `rsess close <session> --purge-logs` or point `RSESS_REMOTE_DIR` to scratch |
| Corrupted `run` output | Remote `.bashrc` runs `script`/`tee` or `set -e` | Inspect `peek <session> 5` and remove interactive-only rc side effects |
