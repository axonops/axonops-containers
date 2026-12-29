#!/usr/bin/env bash
#
# Start-up test for strimzi/files/axonops-wrapper.sh.
#
# Sources the real wrapper the way Strimzi's kafka_run.sh does, from a script
# running under `set -e`, with a stand-in for axon-agent. Checks that:
#
#   - axon-agent gets only `-o file` when AXONOPS_AGENT_ARGS is unset or empty,
#     and the extra arguments when it is set;
#   - a KRaft controller starts again when /var/log/kafka/controller.log is
#     left over from the previous start, and the link points to server.log.
#
# The wrapper uses absolute paths, so the checks run in a throwaway container.
# Needs Docker. Usage:
#   strimzi/tests/axonops-wrapper.test.sh <image>
# <image> is a built Strimzi image. The wrapper is mounted from this checkout,
# so any image with bash, coreutils, grep and awk works for a quick run.

set -u

if [ "${1:-}" != "--in-container" ]; then
  if [ $# -ne 1 ]; then
    echo "Usage: $0 <image>" >&2
    exit 2
  fi
  STRIMZI_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
  exec docker run --rm --user 0 --network none --entrypoint bash \
    -v "$STRIMZI_DIR:/strimzi:ro" "$1" \
    /strimzi/tests/axonops-wrapper.test.sh --in-container
fi

# Job control: each start gets its own process group, so the supervisor the
# wrapper leaves in the background can be stopped with it.
set -m

WRAPPER=/strimzi/files/axonops-wrapper.sh
LOGS=/var/log/kafka
ARGS_FILE=/tmp/agent.args
OUT=/tmp/start.out

FAILURES=0
pass() { echo "PASS: $*"; }
fail() { echo "FAIL: $*"; FAILURES=$((FAILURES + 1)); }

mkdir -p /usr/share/axonops /var/log/axonops "$LOGS"
touch /usr/share/axonops/axon-kafka4-agent.jar
# Unlinked first: the image's own agent may be a link or in use
rm -f /usr/share/axonops/axon-agent
cat > /usr/share/axonops/axon-agent <<'STUB'
#!/usr/bin/env bash
{ printf '[%s]' "$@"; echo; } > /tmp/agent.args.tmp
mv /tmp/agent.args.tmp /tmp/agent.args
exec sleep 60
STUB
chmod 755 /usr/share/axonops/axon-agent

# start [VAR=value...]: one container start. Sets STATUS to the exit status of
# the run script and AGENT to the arguments axon-agent received.
start() {
  rm -f "$ARGS_FILE"
  # shellcheck disable=SC2016 # expanded by the inner bash
  env "$@" bash -c 'set -e; source "$0"; echo "kafka started"; for _ in $(seq 50); do [ -f "$1" ] && exit 0; sleep 0.1; done; exit 99' \
    "$WRAPPER" "$ARGS_FILE" > "$OUT" 2>&1 &
  local pid=$!
  wait "$pid"
  STATUS=$?
  AGENT="$(cat "$ARGS_FILE" 2>/dev/null)"
  kill -KILL -- "-$pid" 2>/dev/null
}

check_args() { # check_args <label> <expected> [VAR=value...]
  local label="$1" want="$2"; shift 2
  start "$@"
  if [ "$AGENT" = "$want" ]; then
    pass "$label: axon-agent runs with $want"
  else
    fail "$label: axon-agent got '$AGENT', want '$want' (status $STATUS)"
  fi
}

check_controller_start() { # check_controller_start <label>
  start KAFKA_NODE_TYPE=kraft-controller
  if [ "$STATUS" -eq 0 ] && grep -qx "kafka started" "$OUT" && ! grep -q '^ln:' "$OUT"; then
    pass "$1: the controller starts with no ln error"
  else
    fail "$1: status $STATUS, output: $(tr '\n' '|' < "$OUT")"
  fi
  if [ "$(readlink "$LOGS/controller.log")" = "$LOGS/server.log" ]; then
    pass "$1: controller.log points to server.log"
  else
    fail "$1: controller.log does not point to server.log"
  fi
}

check_args "AXONOPS_AGENT_ARGS unset" "[-o][file]" -u AXONOPS_AGENT_ARGS
check_args "AXONOPS_AGENT_ARGS empty" "[-o][file]" AXONOPS_AGENT_ARGS=
check_args "AXONOPS_AGENT_ARGS set" "[-o][file][-v][1]" AXONOPS_AGENT_ARGS="-v 1"

rm -f "$LOGS/controller.log"
check_controller_start "first start"
check_controller_start "restart"

if [ "$FAILURES" -eq 0 ]; then
  echo "all checks passed"
  exit 0
fi
echo "$FAILURES check(s) failed"
exit 1
