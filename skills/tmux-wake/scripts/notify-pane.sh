#!/usr/bin/env bash
set -euo pipefail
umask 077

usage() {
  cat >&2 <<'EOF'
Usage: notify-pane.sh --target-pane TARGET --message TEXT [--marker PATH]
EOF
  exit 2
}

target_pane=''
message=''
marker=''
resolved_target=''

while (($#)); do
  case "$1" in
    --target-pane)
      (($# >= 2)) || usage
      target_pane=$2
      shift 2
      ;;
    --message)
      (($# >= 2)) || usage
      message=$2
      shift 2
      ;;
    --marker)
      (($# >= 2)) || usage
      marker=$2
      shift 2
      ;;
    *)
      usage
      ;;
  esac
done

[[ -n $target_pane && -n $message ]] || usage

record_failure() {
  local reason=$1
  if [[ -n $marker ]]; then
    mkdir -p "$(dirname "$marker")" 2>/dev/null || return 0
    printf 'failed_at=%s\nreason=%s\ntarget_pane=%s\n' \
      "$(date -Is)" "$reason" "$target_pane" >"$marker.failed"
  fi
}

fail() {
  local reason=$1
  local status=${2:-1}
  record_failure "$reason"
  printf 'notify-pane: %s\n' "$reason" >&2
  exit "$status"
}

if [[ $message =~ [[:cntrl:]] ]]; then
  fail 'message contains control characters' 2
fi
command -v tmux >/dev/null || fail 'tmux is required' 127
command -v flock >/dev/null || fail 'flock is required' 127

if [[ -n $marker ]]; then
  mkdir -p "$(dirname "$marker")"
  exec 9>"$marker.lock"
  if ! flock -w 5 9; then
    fail 'notification lock timed out'
  fi
  [[ ! -e $marker ]] || exit 0
fi

if ! resolved_target=$(tmux display-message -p -t "$target_pane" '#{pane_id}' 2>/dev/null) \
  || [[ ! $resolved_target =~ ^%[0-9]+$ ]]; then
  fail 'target pane unavailable'
fi
target_pane=$resolved_target

# A completion can arrive while the receiver is inspecting scrollback.  Literal
# keys are consumed by copy mode instead of the Codex composer, so leave that
# mode before injecting the notification.
if [[ $(tmux display-message -p -t "$target_pane" '#{pane_in_mode}') == 1 ]]; then
  tmux send-keys -t "$target_pane" -X cancel 2>/dev/null || true
fi
if [[ $(tmux display-message -p -t "$target_pane" '#{pane_in_mode}') != 0 ]]; then
  fail 'target pane remained in a tmux mode'
fi

if ! tmux send-keys -t "$target_pane" -l -- "$message"; then
  fail 'message injection failed'
fi
# Let Codex flush its rapid-input paste buffer before submitting the message.
sleep 0.8
if ! tmux send-keys -t "$target_pane" Enter; then
  fail 'message submission failed'
fi

if [[ -n $marker ]]; then
  rm -f -- "$marker.failed"
  printf 'sent_at=%s\ntarget_pane=%s\nsubmit_key=Enter\n' \
    "$(date -Is)" "$target_pane" >"$marker"
fi
