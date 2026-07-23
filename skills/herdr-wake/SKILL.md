---
name: herdr-wake
description: Launch long-running local commands in an unfocused Herdr tab so completion writes durable status and logs, shows a Herdr notification, and submits one safe wake-up prompt to the target coding agent. Use for training, experiments, builds, or tests when Herdr-native orchestration should resume an agent without tmux or polling. Requires HERDR_ENV=1 and a live Herdr target.
---

# Herdr Wake

Use Herdr's semantic APIs. Do not reproduce this workflow with `pane send-text`, raw key bytes,
tmux, or a hand-written completion trap.

## Requirements

- Verify `HERDR_ENV=1`; otherwise stop because this process does not own a Herdr caller context.
- The receiver must be a live Herdr agent name or pane. A calling pane may be temporarily
  `unknown` while a tool is running; the launcher validates that pane and lets `agent prompt`
  resolve the agent when the job finishes.
- Use the installed `herdr` CLI as the syntax authority. The launcher requires Python 3 but no
  third-party packages.

## Launch a Job

Run from the receiving agent pane. The launcher defaults the target to `HERDR_PANE_ID` and creates
an unfocused job tab in `HERDR_WORKSPACE_ID`:

```bash
SKILL_DIR="${CODEX_HOME:-$HOME/.codex}/skills/herdr-wake"

"$SKILL_DIR/scripts/run-and-notify.py" \
  --name train \
  --cwd "$PWD" \
  --artifact results/train-output \
  -- command arg1 arg2
```

- Repeat `--artifact PATH` for expected outputs. Paths need not exist at launch.
- Pass exact arguments after `--`; use `bash -lc '...'` only when shell syntax is required.
- Use `--target-agent NAME_OR_PANE` only when the receiver is not the calling agent.
- Use `--control-dir PATH` only when a stable location is necessary. The default is a private,
  unique directory under the active system temporary directory.

The command prints JSON containing `control_dir`, `job_tab`, and `job_pane`, then returns. Do not
poll the job pane.

## Resume on Completion

The runner writes `started_at`, `finished_at`, `exit_status`, `runner.log`, and `launch_info.json`.
It then:

1. shows a Herdr notification with the exit status;
2. calls `herdr agent prompt TARGET MESSAGE` atomically;
3. writes `notification_sent`, or `notification_failed` when the prompt could not be delivered.

On wake-up, inspect the durable files and declared artifacts before claiming success. Close only
the job tab recorded in `launch_info.json`, and remove only that run's control directory after the
result has been reviewed.

## Safety Contract

- Treat the wake-up prompt as a hint, never as proof that the command succeeded.
- Keep prompts single-line, non-destructive, and free of control characters.
- Prefer `agent prompt`; it honors bracketed-paste mode and submits encoded Enter atomically.
- Never guess workspace, pane, tab, or agent identifiers. Use caller environment or Herdr JSON.
- Keep secrets out of command arguments and messages; the private control directory records them.
- A failed agent prompt does not discard job evidence; the Herdr notification and durable files
  remain available.

## Validate the Installation

The isolated self-test uses a fake Herdr CLI and does not alter the live Herdr session:

```bash
"${CODEX_HOME:-$HOME/.codex}/skills/herdr-wake/scripts/self-test.sh"
```
