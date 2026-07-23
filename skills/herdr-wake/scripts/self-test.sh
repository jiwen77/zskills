#!/usr/bin/env bash
set -euo pipefail
umask 077

script_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
tmp_root=$(mktemp -d "${TMPDIR:-/tmp}/herdr-wake-test.XXXXXX")

cleanup() {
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

mkdir -m 700 "$tmp_root/bin" "$tmp_root/custom tmp"
cat >"$tmp_root/bin/herdr" <<'FAKE'
#!/usr/bin/env bash
set -euo pipefail
printf '%q ' "$@" >>"${HERDR_TEST_LOG:?}"
printf '\n' >>"$HERDR_TEST_LOG"

case "${1:-} ${2:-}" in
  'agent get')
    [[ ${3:-} == named-agent ]] || {
      printf '%s\n' '{"error":{"code":"agent_not_found"}}' >&2
      exit 1
    }
    printf '%s\n' '{"id":"test","result":{"type":"agent"}}'
    ;;
  'pane get')
    [[ ${3:-} == w1:p1 ]] || {
      printf '%s\n' '{"error":{"code":"pane_not_found"}}' >&2
      exit 1
    }
    printf '%s\n' '{"id":"test","result":{"type":"pane"}}'
    ;;
  'tab create')
    printf '%s\n' '{"id":"test","result":{"tab":{"tab_id":"w1:t9"},"root_pane":{"pane_id":"w1:p9"}}}'
    ;;
  'pane run')
    bash -c "${4:?}" >/dev/null 2>&1 &
    ;;
  'notification show'|'agent prompt'|'tab close')
    printf '%s\n' '{"id":"test","result":{"type":"ok"}}'
    ;;
  *)
    printf 'unexpected fake herdr call: %q\n' "$*" >&2
    exit 2
    ;;
esac
FAKE
chmod 700 "$tmp_root/bin/herdr"

export HERDR_PANE_ID=w1:p1
export HERDR_WORKSPACE_ID=w1
export HERDR_TEST_LOG="$tmp_root/herdr.log"
export PATH="$tmp_root/bin:$PATH"

outside_control="$tmp_root/outside-control"
if env -u HERDR_ENV "$script_dir/run-and-notify.py" \
  --name outside \
  --control-dir "$outside_control" \
  -- true >"$tmp_root/outside.out" 2>"$tmp_root/outside.err"; then
  fail 'launcher ran outside Herdr'
fi
grep -Fq 'HERDR_ENV=1 is required' "$tmp_root/outside.err" \
  || fail 'launcher omitted its outside-Herdr diagnostic'
[[ ! -e $outside_control ]] || fail 'launcher created state outside Herdr'
[[ ! -s $HERDR_TEST_LOG ]] || fail 'launcher contacted Herdr outside Herdr'

export HERDR_ENV=1

not_directory="$tmp_root/not-a-directory"
: >"$not_directory"
if "$script_dir/run-and-notify.py" \
  --name bad-control-dir \
  --control-dir "$not_directory/control" \
  -- true >"$tmp_root/bad-control-dir.out" 2>"$tmp_root/bad-control-dir.err"; then
  fail 'launcher accepted an unusable control directory'
fi
grep -Fq 'run-and-notify:' "$tmp_root/bad-control-dir.err" \
  || fail 'launcher omitted its control-directory diagnostic'
if grep -Fq 'Traceback' "$tmp_root/bad-control-dir.err"; then
  fail 'launcher leaked a traceback for a routine filesystem error'
fi

unsafe_control="$tmp_root/unsafe-control"
if "$script_dir/run-and-notify.py" \
  --name unsafe \
  --control-dir "$unsafe_control" \
  --message $'unsafe\nmessage' \
  -- true >"$tmp_root/unsafe.out" 2>"$tmp_root/unsafe.err"; then
  fail 'launcher accepted a control-bearing message'
fi
grep -Fq -- '--message must not contain control characters' "$tmp_root/unsafe.err" \
  || fail 'launcher omitted its unsafe-message diagnostic'
[[ ! -e $unsafe_control ]] || fail 'launcher created state for rejected input'

if "$script_dir/run-and-notify.py" \
  --name missing \
  --target-agent missing \
  -- true >"$tmp_root/missing.out" 2>"$tmp_root/missing.err"; then
  fail 'launcher accepted an unavailable agent'
fi
grep -Fq 'target is not a live Herdr agent or pane' "$tmp_root/missing.err" \
  || fail 'launcher omitted its unavailable-target diagnostic'
if grep -Fq 'tab create' "$HERDR_TEST_LOG"; then
  fail 'launcher created a tab before validating the target agent'
fi

launch_json=$(TMPDIR="$tmp_root/custom tmp" "$script_dir/run-and-notify.py" \
  --name training \
  --cwd "$tmp_root" \
  --artifact output/model.bin \
  -- bash -c 'printf "job-output\n"; exit 7')
control_dir=$(printf '%s' "$launch_json" | python3 -c \
  'import json, sys; print(json.load(sys.stdin)["control_dir"])')

wait_for_file "$control_dir/exit_status"
wait_for_file "$control_dir/notification_sent"
[[ $(<"$control_dir/exit_status") == 7 ]] || fail 'runner lost the command exit status'
grep -Fq 'job-output' "$control_dir/runner.log" || fail 'runner log is incomplete'
grep -Fq '"job_tab": "w1:t9"' "$control_dir/launch_info.json" \
  || fail 'launch info omitted the Herdr tab'
grep -Fq '"job_pane": "w1:p9"' "$control_dir/launch_info.json" \
  || fail 'launch info omitted the Herdr pane'
grep -Fq "$tmp_root/output/model.bin" "$control_dir/launch_info.json" \
  || fail 'launch info omitted the artifact path'
[[ $(stat -c '%a' "$control_dir") == 700 ]] || fail 'control directory is not private'
grep -Fq 'notification show' "$HERDR_TEST_LOG" || fail 'runner omitted the Herdr notification'
grep -Fq 'agent prompt' "$HERDR_TEST_LOG" || fail 'runner omitted the agent wake-up prompt'

printf 'PASS: herdr-wake scripts\n'
