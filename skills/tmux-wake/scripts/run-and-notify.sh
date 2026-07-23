#!/usr/bin/env bash
set -euo pipefail
umask 077

usage() {
  cat >&2 <<'EOF'
Usage: run-and-notify.sh --session NAME [OPTIONS] -- COMMAND [ARG...]

Options:
  --target-pane TARGET  Receiving pane; defaults to the current TMUX_PANE.
  --control-dir PATH    Status directory; defaults to ${TMPDIR:-/tmp}/NAME.
  --cwd PATH            Command working directory; defaults to the current directory.
  --artifact PATH       Expected artifact path to record; may be repeated.
  --message TEXT        Completion message; defaults to a short artifact pointer.
  -h, --help            Show this help.
EOF
  exit "${1:-2}"
}

die() {
  printf 'run-and-notify: %s\n' "$*" >&2
  exit 2
}

session=''
target_pane=''
control_dir=''
working_dir=$PWD
message=''
artifacts=()
command_args=()

while (($#)); do
  case "$1" in
    --session)
      (($# >= 2)) || usage
      session=$2
      shift 2
      ;;
    --target-pane)
      (($# >= 2)) || usage
      target_pane=$2
      shift 2
      ;;
    --control-dir)
      (($# >= 2)) || usage
      control_dir=$2
      shift 2
      ;;
    --cwd)
      (($# >= 2)) || usage
      working_dir=$2
      shift 2
      ;;
    --artifact)
      (($# >= 2)) || usage
      artifacts+=("$2")
      shift 2
      ;;
    --message)
      (($# >= 2)) || usage
      message=$2
      shift 2
      ;;
    -h|--help)
      usage 0
      ;;
    --)
      shift
      command_args=("$@")
      break
      ;;
    *)
      usage
      ;;
  esac
done

[[ $session =~ ^[A-Za-z0-9_.-]+$ ]] \
  || die '--session must contain only letters, digits, dot, underscore, or hyphen'
((${#command_args[@]})) || die 'COMMAND is required after --'
command -v tmux >/dev/null || die 'tmux is required'
command -v flock >/dev/null || die 'flock is required'
command -v tee >/dev/null || die 'tee is required'

working_dir=$(cd -- "$working_dir" 2>/dev/null && pwd -P) \
  || die "working directory is unavailable: $working_dir"
if [[ -n $message && $message =~ [[:cntrl:]] ]]; then
  die '--message must not contain control characters'
fi
for artifact in "${artifacts[@]}"; do
  [[ ! $artifact =~ [[:cntrl:]] ]] \
    || die '--artifact must not contain control characters'
done

if [[ -z $target_pane ]]; then
  target_pane=${TMUX_PANE:-}
  [[ -n $target_pane ]] || die '--target-pane is required outside tmux'
fi
target_pane=$(tmux display-message -p -t "$target_pane" '#{pane_id}' 2>/dev/null) \
  || die 'target pane is unavailable'
[[ $target_pane =~ ^%[0-9]+$ ]] || die 'target pane is unavailable'

if tmux has-session -t "=$session" 2>/dev/null; then
  die "tmux session already exists: $session"
fi

if [[ -z $control_dir ]]; then
  tmp_root=${TMPDIR:-/tmp}
  [[ -d $tmp_root && -w $tmp_root ]] || die "temporary directory is unavailable: $tmp_root"
  control_dir=${tmp_root%/}/$session
elif [[ $control_dir != /* ]]; then
  control_dir=$PWD/$control_dir
fi
[[ ! -e $control_dir ]] || die "control directory already exists: $control_dir"
mkdir -p -m 700 -- "$control_dir"
control_dir=$(cd -- "$control_dir" && pwd -P)

if [[ -z $message ]]; then
  message="[$session completed] Read $control_dir/exit_status, $control_dir/runner.log, and $control_dir/launch_info; verify artifacts and continue the current task."
fi

resolved_artifacts=()
for artifact in "${artifacts[@]}"; do
  if [[ $artifact == /* ]]; then
    resolved_artifacts+=("$artifact")
  else
    resolved_artifacts+=("$working_dir/$artifact")
  fi
done

script_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
notify_script=$script_dir/notify-pane.sh
[[ -x $notify_script ]] || die "notification helper is unavailable: $notify_script"

runner=$control_dir/run.sh
printf '%s\n' "$message" >"$control_dir/notification_message"

{
  printf '%s\n' '#!/usr/bin/env bash' 'set -uo pipefail' 'umask 077'
  printf 'CONTROL_DIR=%q\n' "$control_dir"
  printf 'WORKING_DIR=%q\n' "$working_dir"
  printf 'RUN_SESSION=%q\n' "$session"
  printf 'TARGET_PANE=%q\n' "$target_pane"
  printf 'NOTIFY_SCRIPT=%q\n' "$notify_script"
  printf 'COMMAND=('
  printf ' %q' "${command_args[@]}"
  printf ' )\n'
  cat <<'EOF'
export CONTROL_DIR RUN_SESSION

notify_on_exit() {
  local status=$?
  local completion_message
  trap - EXIT
  printf '%s\n' "$status" >"$CONTROL_DIR/exit_status"
  printf 'finished_at=%s\n' "$(date -Is)" >"$CONTROL_DIR/finished_at"
  completion_message=$(<"$CONTROL_DIR/notification_message")
  "$NOTIFY_SCRIPT" \
    --target-pane "$TARGET_PANE" \
    --message "$completion_message" \
    --marker "$CONTROL_DIR/notification_sent" \
    >>"$CONTROL_DIR/notifier.log" 2>&1 || true
  exit "$status"
}
trap notify_on_exit EXIT

printf 'started_at=%s\n' "$(date -Is)" >"$CONTROL_DIR/started_at"
cd -- "$WORKING_DIR" 2>"$CONTROL_DIR/runner.log" || exit 1
"${COMMAND[@]}" 2>&1 | tee -a "$CONTROL_DIR/runner.log"
pipeline_status=("${PIPESTATUS[@]}")
status=${pipeline_status[0]}
if ((status == 0 && pipeline_status[1] != 0)); then
  status=${pipeline_status[1]}
fi
exit "$status"
EOF
} >"$runner"
chmod 700 "$runner"

{
  printf 'session=%s\n' "$session"
  printf 'control_dir=%s\n' "$control_dir"
  printf 'cwd=%s\n' "$working_dir"
  printf 'target_pane=%s\n' "$target_pane"
  printf 'runner_log=%s\n' "$control_dir/runner.log"
  for artifact in "${resolved_artifacts[@]}"; do
    printf 'artifact=%s\n' "$artifact"
  done
  printf 'command='
  printf '%q ' "${command_args[@]}"
  printf '\n'
} >"$control_dir/launch_info"

printf -v runner_command 'exec %q' "$runner"
if ! tmux new-session -d -s "$session" "$runner_command"; then
  printf 'launch_failed_at=%s\n' "$(date -Is)" >"$control_dir/launch_failed"
  exit 1
fi
printf 'launched_at=%s\n' "$(date -Is)" >"$control_dir/launched_at"

printf 'session=%s\ncontrol_dir=%s\ntarget_pane=%s\n' \
  "$session" "$control_dir" "$target_pane"
