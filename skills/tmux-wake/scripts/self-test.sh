#!/usr/bin/env bash
set -euo pipefail
umask 077

script_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
tmp_root=$(mktemp -d "${TMPDIR:-/tmp}/tmux-wake-test.XXXXXX")
receiver_session="tw-receiver-${BASHPID}"
dead_session="tw-dead-${BASHPID}"
runner_session="tw-runner-${BASHPID}"
success_session="tw-success-${BASHPID}"
invalid_session="tw-invalid-${BASHPID}"
unsafe_run_session="tw-unsafe-run-${BASHPID}"

cleanup() {
  tmux kill-session -t "$unsafe_run_session" 2>/dev/null || true
  tmux kill-session -t "$invalid_session" 2>/dev/null || true
  tmux kill-session -t "$success_session" 2>/dev/null || true
  tmux kill-session -t "$runner_session" 2>/dev/null || true
  tmux kill-session -t "$dead_session" 2>/dev/null || true
  tmux kill-session -t "$receiver_session" 2>/dev/null || true
  rm -rf -- "$tmp_root"
}
trap cleanup EXIT

fail() {
  printf 'FAIL: %s\n' "$*" >&2
  exit 1
}

wait_for_file() {
  local path=$1
  local attempt
  for attempt in {1..100}; do
    [[ -e $path ]] && return 0
    sleep 0.05
  done
  fail "timed out waiting for $path"
}

command -v tmux >/dev/null || fail 'tmux is required'
tmux new-session -d -s "$receiver_session" cat
receiver_pane=$(tmux display-message -p -t "$receiver_session":0.0 '#{pane_id}')

direct_marker="$tmp_root/direct.sent"
direct_message="direct-notify-${BASHPID}"
"$script_dir/notify-pane.sh" \
  --target-pane "$receiver_pane" \
  --message "$direct_message" \
  --marker "$direct_marker"
[[ -f $direct_marker ]] || fail 'notify-pane did not write its success marker'
grep -Fqx 'submit_key=Enter' "$direct_marker" \
  || fail 'notify-pane did not use the composer submit key'
tmux capture-pane -p -t "$receiver_pane" -S -100 | grep -Fq "$direct_message" \
  || fail 'notify-pane did not submit its message'

copy_mode_marker="$tmp_root/copy-mode.sent"
copy_mode_message="copy-mode-notify-${BASHPID}"
tmux copy-mode -t "$receiver_pane"
"$script_dir/notify-pane.sh" \
  --target-pane "$receiver_pane" \
  --message "$copy_mode_message" \
  --marker "$copy_mode_marker"
[[ $(tmux display-message -p -t "$receiver_pane" '#{pane_in_mode}') == 0 ]] \
  || fail 'notify-pane left the receiver in copy mode'
tmux capture-pane -p -t "$receiver_pane" -S -100 | grep -Fq "$copy_mode_message" \
  || fail 'notify-pane did not submit after leaving copy mode'

duplicate_message="must-not-be-sent-${BASHPID}"
"$script_dir/notify-pane.sh" \
  --target-pane "$receiver_pane" \
  --message "$duplicate_message" \
  --marker "$direct_marker"
if tmux capture-pane -p -t "$receiver_pane" -S -100 | grep -Fq "$duplicate_message"; then
  fail 'notify-pane ignored marker idempotency'
fi

unsafe_marker="$tmp_root/unsafe.sent"
unsafe_prefix="unsafe-notify-${BASHPID}"
if "$script_dir/notify-pane.sh" \
  --target-pane "$receiver_pane" \
  --message "$unsafe_prefix"$'\nsecond-line' \
  --marker "$unsafe_marker"; then
  fail 'notify-pane accepted a control-bearing message'
fi
[[ ! -e $unsafe_marker ]] || fail 'notify-pane marked an unsafe message as sent'
grep -Fq 'reason=message contains control characters' "$unsafe_marker.failed" \
  || fail 'notify-pane did not record unsafe-message failure'
if tmux capture-pane -p -t "$receiver_pane" -S -100 | grep -Fq "$unsafe_prefix"; then
  fail 'notify-pane injected an unsafe message'
fi
if TMPDIR="$tmp_root" "$script_dir/run-and-notify.sh" \
  --session "$unsafe_run_session" \
  --target-pane "$receiver_pane" \
  --message $'unsafe\tmessage' \
  -- true >"$tmp_root/unsafe-run.stdout" 2>"$tmp_root/unsafe-run.stderr"; then
  fail 'run-and-notify accepted a control-bearing message'
fi
grep -Fq 'message must not contain control characters' "$tmp_root/unsafe-run.stderr" \
  || fail 'run-and-notify omitted its unsafe-message diagnostic'
[[ ! -e $tmp_root/$unsafe_run_session ]] \
  || fail 'run-and-notify left control state for rejected input'

tmux new-session -d -s "$dead_session" 'sleep 30'
dead_pane=$(tmux display-message -p -t "$dead_session":0.0 '#{pane_id}')
tmux kill-session -t "$dead_session"
for attempt in {1..100}; do
  pane_check=$(tmux display-message -p -t "$dead_pane" '#{pane_id}' 2>/dev/null || true)
  if [[ -z $pane_check ]]; then
    break
  fi
  sleep 0.01
done
pane_check=$(tmux display-message -p -t "$dead_pane" '#{pane_id}' 2>/dev/null || true)
if [[ -n $pane_check ]]; then
  fail 'disposable target pane did not exit'
fi
dead_marker="$tmp_root/dead.sent"
if "$script_dir/notify-pane.sh" \
  --target-pane "$dead_pane" \
  --message "dead-target-${BASHPID}" \
  --marker "$dead_marker"; then
  fail 'notify-pane accepted an unavailable target'
fi
grep -Fq 'reason=target pane unavailable' "$dead_marker.failed" \
  || fail 'notify-pane did not record target failure'
if TMPDIR="$tmp_root" "$script_dir/run-and-notify.sh" \
  --session "$invalid_session" \
  --target-pane "$dead_pane" \
  -- true >"$tmp_root/invalid.stdout" 2>"$tmp_root/invalid.stderr"; then
  fail 'run-and-notify accepted an unavailable target'
fi
grep -Fq 'target pane is unavailable' "$tmp_root/invalid.stderr" \
  || fail 'run-and-notify omitted its unavailable-target diagnostic'
if tmux has-session -t "=$invalid_session" 2>/dev/null; then
  fail 'run-and-notify launched a session for an unavailable target'
fi

pid_message="pid-notify-${BASHPID}"
(sleep 0.1) &
wait_pid=$!
"$script_dir/notify-after-pid.sh" \
  --pid "$wait_pid" \
  --target-pane "$receiver_pane" \
  --message "$pid_message" \
  --marker "$tmp_root/pid.sent"
tmux capture-pane -p -t "$receiver_pane" -S -100 | grep -Fq "$pid_message" \
  || fail 'notify-after-pid did not submit its message'

[[ -x $script_dir/run-and-notify.sh ]] || fail 'run-and-notify.sh is missing'
custom_tmp="$tmp_root/custom tmp"
mkdir -m 700 "$custom_tmp"
runner_message="[$runner_session completed]"
TMUX_PANE="$receiver_pane" TMPDIR="$custom_tmp" \
  "$script_dir/run-and-notify.sh" \
  --session "$runner_session" \
  --cwd "$tmp_root" \
  --artifact artifact \
  -- bash -c 'printf "job-output\n"; exit 7'

control_dir="$custom_tmp/$runner_session"
wait_for_file "$control_dir/exit_status"
wait_for_file "$control_dir/notification_sent"
[[ $(<"$control_dir/exit_status") == 7 ]] || fail 'runner did not preserve command exit status'
grep -Fq 'job-output' "$control_dir/runner.log" || fail 'runner log is incomplete'
grep -Fq "artifact=$tmp_root/artifact" "$control_dir/launch_info" \
  || fail 'launch info omitted the artifact path'
[[ $(stat -c '%a' "$control_dir") == 700 ]] || fail 'control directory is not private'
tmux capture-pane -p -t "$receiver_pane" -S -100 | grep -Fq "$runner_message" \
  || fail 'runner completion message was not submitted'

success_control="$tmp_root/explicit control"
success_message="success-notify-${BASHPID}"
"$script_dir/run-and-notify.sh" \
  --session "$success_session" \
  --target-pane "$receiver_pane" \
  --control-dir "$success_control" \
  --message "$success_message" \
  -- bash -c 'printf "success-output\n"'
wait_for_file "$success_control/exit_status"
wait_for_file "$success_control/notification_sent"
[[ $(<"$success_control/exit_status") == 0 ]] || fail 'successful runner status changed'
grep -Fq 'success-output' "$success_control/runner.log" || fail 'successful runner log is incomplete'
tmux capture-pane -p -t "$receiver_pane" -S -100 | grep -Fq "$success_message" \
  || fail 'custom completion message was not submitted'

printf 'PASS: tmux-wake scripts\n'
