# Execution-Side Validation

> Load this when: about to submit a job (preflight) or recording what was submitted.

## Preflight (after the engine skill's scientific preflight passed)

- Target `~/.cluster-agents.md` read in the current execution context before preparing
  or submitting the job script; never copy private cluster credentials or host details
  into the repo or reports.
- Working directory confirmed, writable, and on a filesystem visible to compute nodes.
- Executable/module available in the *compute* environment, not just the login node (`module avail`, or a 1-minute test job). For Python analysis/structure scripts, use `python3` or the site's scientific conda/venv Python listed in `~/.cluster-agents.md`—never assume bare `python`, `uv`, or scientific packages (`numpy`/`ase`/`pymatgen`/`matplotlib`) exist on system PATH.
- Slurm scripts make `--dry-run` exit before modules or launchers and reject direct
  execution without `SLURM_JOB_ID`; use `sbatch --test-only job.sh` for the real
  scheduler preflight.
- Resource request matches both the engine's parallelization and partition-specific scheduler rules: VASP `NCORE`/`KPAR` vs cores and k-points; GROMACS MPI/OpenMP/GPU layout; LAMMPS MPI ranks; Gaussian = single node with `%nprocshared` = requested cores. Many GPU partitions auto-bind CPUs/tasks per GPU and reject manual `--cpus-per-task`, `--ntasks`, or multi-partition lists—follow `~/.cluster-agents.md` and verify with `sbatch --test-only`.
- Queue and per-user submission limits (`AssocMaxSubmitJobLimit`, QOS caps) checked before launching large batches; split into staged waves or job arrays rather than flooding the scheduler.
- GPU jobs: the script uses a GPU-enabled build of the engine, requests the intended GPU type/count, matches MPI ranks to the engine's GPU model (see the engine skill's GPU reference), and passes `sbatch --test-only` on the target partition. On mixed GPU partitions, untyped `--gpus=N` is not enough unless the cluster guide says it is safe.
- Walltime ≥ 2× the estimate; checkpointing enabled for runs that might exceed it (CONTCAR/WAVECAR, GROMACS `.cpt`, LAMMPS restart, .chk).
- Scratch/quota checked for WAVECAR-, CHGCAR-, or trajectory-heavy jobs.
- stdout/stderr paths defined and distinct per job.
- On a scheduler-free target, the site guide/probe confirms that no managed scheduler
  exists; the persistent session, workdir, exact command/environment, PID file, log,
  checkpoints, and stop/recovery procedure are recorded before launch. Verify that the
  process is not being placed on a shared login node.

## Immediately after submission or launch (non-optional)

Record into `RUNLOG.md` (if one exists) and the session summary:

- scheduler job ID, or scheduler-free PID plus command/log/workdir
- the first-minutes check: stderr + engine output scanned for input errors — catching a doomed job early saves the whole walltime.

## Before declaring a job "done"

Scheduler `COMPLETED` ≠ success; it only tells you the process exited. Inspect the engine's actual output files (e.g., `OUTCAR`, `md.log`, Gaussian `.log`, `log.lammps`, CP2K `.out`) and verify the convergence evidence relevant to the task and the scientific claim.

For Slurm, `scripts/wait_for_job.sh` confirms the terminal state via `sacct`, so a transient `squeue` hiccup cannot by itself establish "done". Then inspect the engine evidence directly. A job leaving the queue is never, by itself, evidence of convergence.

**Do not hand-roll `until [ -z "$(squeue -h -j ID)" ]; do sleep; done`.** A single transient empty `squeue` poll (ssh drop, slurmctld timeout) then reads as "job done" and fires analysis on a still-running or unconverged job — this is a real failure mode that shipped numbers from an incomplete run. `wait_for_job.sh` already debounces exactly this; use it.

For a scheduler-free run, first verify the recorded PID and command/workdir. A live
process is still running; a missing process is only an exit signal. Inspect its log and
expected output files directly. Never infer convergence from a vanished PID or a closed
tmux/SSH session.
