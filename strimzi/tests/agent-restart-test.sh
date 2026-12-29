#!/usr/bin/env bash
# Run as a non-root user: bash strimzi/tests/agent-restart-test.sh
# The fixture uses only the supervisor from the wrapper, with the agent and
# log paths redirected to a throwaway directory. Nothing in /var/log or
# /usr/share is changed, and the Kafka startup steps are not run.
set -euo pipefail

if [ "$(id -u)" -eq 0 ]; then
  echo 'Run this test as a non-root user to exercise the permissions failure.' >&2
  exit 1
fi
wrapper=$(cd "$(dirname "$0")/../files" && pwd)/axonops-wrapper.sh
work=$(mktemp -d)
trap 'chmod u+w "$work"/logs 2>/dev/null || true; rm -rf "$work"' EXIT
mkdir "$work/logs"

cat > "$work/axon-agent" <<'SH'
#!/usr/bin/env bash
printf '%s\n' start >> "$AGENT_STARTS"
echo 'fake axon-agent stdout'
echo 'fake axon-agent stderr' >&2
exit 7
SH
chmod +x "$work/axon-agent"
export AGENT_STARTS="$work/starts"
# Keep the supervisor body unchanged except for the two fixed paths. Load
# only the function, rather than running all of the wrapper's startup code.
sed -n '/^supervise_axon_agent() {$/,/^}$/p' "$wrapper" |
  sed 's|/var/log/axonops/axon-agent.log|${TEST_LOG}|g; s|/usr/share/axonops/axon-agent|"${TEST_AGENT}"|g' > "$work/supervisor.sh"
export TEST_LOG="$work/logs/axon-agent.log" TEST_AGENT="$work/axon-agent"

# Emulate the strict shell which sources the wrapper. Stub only sleep so the
# supervisor finishes after the second agent exit instead of looping forever.
# The timeout is a safety net if the loop stops reaching sleep.
run_case() {
  local label=$1 pipefail=$2
  : > "$AGENT_STARTS"
  : > "$AGENT_STARTS.sleep"
  if ! timeout 10 bash -e -c '
    [ "$2" = off ] || set -o pipefail
    source "$1"
    AGENT_ARGS=""
    sleep() {
      printf "sleep %s\n" "$1" >> "$AGENT_STARTS.sleep"
      if [ "$(wc -l < "$AGENT_STARTS")" -ge 7 ]; then exit 0; fi
    }
    supervise_axon_agent
  ' _ "$work/supervisor.sh" "$pipefail" > "$work/output" 2>&1; then
    cat "$work/output" >&2
    echo "$label: supervisor stopped early or timed out" >&2
    exit 1
  fi
  [ "$(wc -l < "$AGENT_STARTS")" -eq 7 ]
  [ "$(grep -c 'starting axon-agent' "$work/output")" -eq 7 ]
  [ "$(grep -c 'axon-agent exited rc=7, restarting' "$work/output")" -eq 7 ]
  [ "$(grep -c 'fake axon-agent stdout' "$work/output")" -eq 7 ]
  [ "$(grep -c 'fake axon-agent stderr' "$work/output")" -eq 7 ]
  [ "$(grep -c 'backing off 30s' "$work/output")" -eq 1 ]
  [ "$(grep -c 'sleep 30' "$AGENT_STARTS.sleep")" -eq 1 ]
  [ "$(grep -c 'sleep 2' "$AGENT_STARTS.sleep")" -eq 6 ]
  printf '%s: passed\n' "$label"
}

chmod 0555 "$work/logs"
[ ! -w "$work/logs" ]
run_case 'unwritable log, errexit' off
run_case 'unwritable log, errexit and pipefail' on
[ ! -e "$TEST_LOG" ]
chmod 0755 "$work/logs"
run_case 'writable log, errexit and pipefail' on
cmp "$work/output" "$TEST_LOG"
