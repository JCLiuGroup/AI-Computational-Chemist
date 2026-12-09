---
name: hpc-submit
description: Submit, monitor, and recover computational chemistry jobs locally, over approved SSH targets (including persistent remote tmux sessions via rsess), or through Slurm/PBS schedulers. Use for job scripts, dry runs, queue checks, job arrays, log monitoring, resume decisions, remote tmux sessions, and durable execution of long-running calculations.
---

# HPC Submit & Remote Sessions

Use this skill to plan, submit, monitor, and recover jobs—and manage persistent SSH/tmux remote sessions (`rsess`) when operating a cluster from another host—after checking the producing engine's inputs and the scientific model.

## Required inputs

- Target execution context (already local or an explicitly approved remote), scheduler, site operating guide (`~/.cluster-agents.md`), and transfer route when remote.
- Checked engine inputs, launch command, resources, wall time, work directory, and expected logs/outputs.
- User approval for expensive or long batches (unless already authorized).

## Route map

| Need | Load or run |
|---|---|
| discover the site, draft Slurm/PBS/local jobs, arrays, monitoring, or scheduler-free long runs | `references/running.md` |
| create/update the private cluster operating guide | `references/cluster-guide-template.md` |
| run execution preflight and check completion/recovery evidence | `references/validation.md` |
| persistent remote SSH/tmux sessions (`rsess`), remote transfer, and remote troubleshooting | `references/remote-sessions.md`; `scripts/rsess`; `rsess.config.example` |
| wait for a terminal Slurm state in a chained workflow | `scripts/wait_for_job.sh` |
| diagnose queue, resource, MPI/module, transfer, or session failures | `references/errors.md` |

## Workflow

1. Determine whether execution is local or remote. Read the target machine's MOTD and `~/.cluster-agents.md` before drafting any job script (`references/running.md`). For remote targets, open a persistent session via `scripts/rsess` (`references/remote-sessions.md`).
2. Verify engine inputs and execution preflight (`references/validation.md`). Confirm with the user before submitting expensive/long batches unless already authorized, without pausing for mechanical confirmation on routine preflight or low-cost diagnostics.
3. Before submitting or resuming, reconcile live scheduler queue/accounting state (`squeue`/`sacct`) with existing files in the target workdir so you never launch duplicate jobs into the same directory. Immediately record command, job ID, script, workdir, and log path in a lightweight plain-text ledger (e.g., `RUNLOG.md`—no schema required).
4. Monitor through scheduler accounting (`sacct`/`squeue`, or `scripts/wait_for_job.sh` for chained Slurm workflows). When asked for progress, run one bounded check (`squeue`/`sacct` + relevant log tail) rather than entering a continuous polling loop. After a terminal state, inspect actual engine outputs for convergence (`tools/<engine>/references/validation.md`). On failure, consult `references/errors.md`, fix one cause, and reconcile files/jobs before rerunning.

## Hard guardrails

- Never guess a host, partition, account, module, launcher, resource request, or licensed-data path. Confirm from the approved target and `~/.cluster-agents.md`.
- For remote work, use persistent sessions (`scripts/rsess`/tmux) and proper file-transfer routes (`scp`/`rsync`); never transfer files through a terminal pane or expose secrets in commands/logs.
- Scheduler `COMPLETED` means process exit, **not** scientific convergence. Inspect engine logs, convergence criteria, and final structures directly.
- Run long work through the site scheduler when one exists. On a scheduler-free machine, use managed tmux/`nohup` with recorded PID, log, workdir, and stop/recovery procedure; never leave an untracked heavy process on a login shell.
- Never resubmit blindly or poll `squeue` in tight loops. Keep site facts in `~/.cluster-agents.md`, never in the repository or reports.
