---
name: herdr-wake
description: "Launch long-running local commands in an unfocused Herdr tab so completion writes durable status and logs, shows a Herdr notification, and submits one safe wake-up prompt to the target coding agent. Use automatically when this agent is already running inside Herdr with HERDR_ENV=1 and a long-running local job should wake or resume an agent when it finishes, even if the user does not name Herdr or invoke $herdr-wake. Do not use outside Herdr or for background work that does not require an agent wake-up."
---

# Herdr Wake

Use Herdr's semantic APIs. Do not reproduce this workflow with `pane send-text`, raw key bytes,
tmux, or a hand-written completion trap. This Skill calls the installed `herdr` CLI directly and
does not depend on the official Herdr Skill being installed or loaded.

Invoke this Skill automatically when both conditions hold: `HERDR_ENV=1`, and the requested job
must wake or resume an agent on completion. The user does not need to mention Herdr explicitly.

## Environment Gate

Before any Herdr lookup or mutation, verify that this agent is running inside a Herdr-managed pane:

```bash
test "${HERDR_ENV:-}" = 1
```

If the check fails, say that Herdr Wake is unavailable and stop. Do not inspect the focused Herdr
session from outside Herdr or silently fall back to another transport.

## Requirements

- The receiver must be a live Herdr agent name or pane. A calling pane may be temporarily
  `unknown` while a tool is running; the launcher validates that pane and lets `agent prompt`
  resolve the agent when the job finishes.
- Use the installed `herdr` CLI as the syntax authority. The launcher requires Python 3 but no
  third-party packages.

## Launch a Job

Run from the receiving agent pane. The launcher defaults the target to `HERDR_PANE_ID` and creates
an unfocused job tab in `HERDR_WORKSPACE_ID`:

```bash
SKILLS_ROOT="${CODEX_HOME:-$HOME/.codex}/skills"
SKILL_DIR="$SKILLS_ROOT/herdr-wake"
[[ -x "$SKILL_DIR/scripts/run-and-notify.py" ]] \
  || SKILL_DIR="$SKILLS_ROOT/zskills/skills/herdr-wake"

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
poll the job pane. The dedicated unfocused tab is intentional: it owns this long job's lifecycle
and cleanup, rather than replacing Herdr's normal sibling-pane default for ordinary commands.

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

Using the same resolved `SKILL_DIR`, run the isolated self-test. It uses a fake Herdr CLI and does
not alter the live Herdr session:

```bash
"$SKILL_DIR/scripts/self-test.sh"
```
