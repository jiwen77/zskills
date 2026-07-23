---
name: tmux-wake
description: Launch or retrofit long-running local commands so completion writes durable status and logs, then sends one best-effort wake-up to the originating Codex tmux pane. Use for training, experiments, builds, external model CLIs, or other local jobs that should resume Codex without polling or hand-written tmux orchestration; do not use for Codex-native subagents.
---

# tmux Wake

Use the bundled scripts. Never hand-write pane capture, runner generation, `EXIT` traps, or
`tmux send-keys` when they cover the job.

## Requirements

- Use Linux with Bash 4+, tmux, util-linux `flock`, and GNU userland; the retrofit path requires
  GNU `tail --pid`.
- Run from the receiving tmux pane or pass `--target-pane` explicitly. This is a local tmux
  transport, not a general notification service.

## Launch a New Job

Prefer the high-level runner:

```bash
SKILL_DIR="${CODEX_HOME:-$HOME/.codex}/skills/tmux-wake"
RUN_SESSION="train_$(date +%Y%m%d_%H%M%S)"

"$SKILL_DIR/scripts/run-and-notify.sh" \
  --session "$RUN_SESSION" \
  --cwd "$PWD" \
  --artifact results/train-output \
  -- command arg1 arg2
```

- Repeat `--artifact PATH` for expected outputs. Paths need not exist at launch.
- Let the script resolve `TMUX_PANE`, create a private control directory under `${TMPDIR:-/tmp}`,
  and generate the default artifact-oriented message. Override those defaults only when necessary.
- Pass exact arguments after `--`; use `bash -lc '...'` only for required shell syntax.

## Observe the Lifecycle

1. Inspect `started_at` and the beginning of `runner.log` once for startup failure, then stop polling.
2. On wake-up, re-read `exit_status`, `runner.log`, `launch_info`, and declared artifacts before
   continuing or claiming success.
3. Remove only this run's control directory after analysis. Its runner session normally exits itself.

## Retrofit an Existing Job

Use `notify-after-pid.sh` only when the job is already running. Keep a single notification owner.
The pane-PID shortcut below is valid only when a dedicated non-interactive pane runs the job
directly; otherwise resolve and pass the actual job PID.

```bash
TARGET_PANE=$(tmux display-message -p -t "${TMUX_PANE:?not running in tmux}" '#{pane_id}')
RUN_PID=$(tmux display-message -p -t "$RUN_SESSION":0.0 '#{pane_pid}')
CONTROL_DIR=$(mktemp -d "${TMPDIR:-/tmp}/tmux-wake.XXXXXX")

nohup "${CODEX_HOME:-$HOME/.codex}/skills/tmux-wake/scripts/notify-after-pid.sh" \
  --pid "$RUN_PID" \
  --target-pane "$TARGET_PANE" \
  --message "[$RUN_SESSION completed] Read $CONTROL_DIR and continue the current task." \
  --marker "$CONTROL_DIR/notification_sent" \
  >"$CONTROL_DIR/notifier.log" 2>&1 &
```

## Safety Contract

- Treat notification text as an idempotent wake-up hint, never as proof of success.
- Keep messages plain, non-destructive, free of control characters, and scoped to stable paths.
- Target an idle Codex composer; tmux cannot preserve or distinguish an in-progress draft.
- Never hardcode a Codex session name or pane ID in project files or guidance.
- Keep control state outside repositories under the active `TMPDIR`.
- Keep secrets out of arguments and messages; the private control directory records both.
- Preserve logs and `<marker>.failed` when the target pane, lock, injection, or submission fails.
- Accept that a failed wake-up cannot resume Codex automatically; durable job artifacts remain.
- Keep one notification owner. Do not attach this workflow to Codex-native subagents.

## Validate the Installation

Run the isolated smoke test; it creates and removes only uniquely named disposable tmux sessions:

```bash
"${CODEX_HOME:-$HOME/.codex}/skills/tmux-wake/scripts/self-test.sh"
```
