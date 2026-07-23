#!/usr/bin/env bash
set -euo pipefail

usage() {
  cat >&2 <<'EOF'
Usage: notify-after-pid.sh --pid PID --target-pane TARGET --message TEXT [--marker PATH]
EOF
  exit 2
}

die() {
  printf 'notify-after-pid: %s\n' "$1" >&2
  exit "${2:-1}"
}

wait_pid=''
notify_args=()
tail_help=''

while (($#)); do
  case "$1" in
    --pid)
      (($# >= 2)) || usage
      wait_pid=$2
      shift 2
      ;;
    --target-pane|--message|--marker)
      (($# >= 2)) || usage
      notify_args+=("$1" "$2")
      shift 2
      ;;
    *)
      usage
      ;;
  esac
done

[[ $wait_pid =~ ^[1-9][0-9]*$ ]] || usage

script_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
notify_script=$script_dir/notify-pane.sh
[[ -x $notify_script ]] || die "notification helper is unavailable: $notify_script"
command -v tail >/dev/null || die 'GNU tail with --pid support is required' 127
tail_help=$(tail --help 2>&1) || die 'GNU tail with --pid support is required' 127
[[ $tail_help == *'--pid=PID'* ]] || die 'GNU tail with --pid support is required' 127

if kill -0 "$wait_pid" 2>/dev/null; then
  tail --pid="$wait_pid" -f /dev/null
fi

exec "$notify_script" "${notify_args[@]}"
