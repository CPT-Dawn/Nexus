#!/usr/bin/env bash
# Starts the installed Nexus and checks that it answers, on a machine with no
# network manager running and nothing else of a desktop.
#
#   start_installed.sh VERSION
#
# The Daemon gets a private bus in place of the system's. It has to link, start,
# serve its socket and say that NetworkManager isn't there. How it behaves with
# one is what the tests and the rig cover.
set -euo pipefail

version=$1
dir=$(mktemp -d)
cleanup() {
  status=$?
  [ "$status" = 0 ] || tail -n 50 "$dir"/*.log >&2 || true
  jobs -p | xargs -r kill 2> /dev/null || true
  wait
  rm -rf "$dir"
}
trap cleanup EXIT

[ "$(nexus --version)" = "nexus $version" ]

export HOME="$dir" XDG_RUNTIME_DIR="$dir/run" XDG_CONFIG_HOME="$dir/config" XDG_STATE_HOME="$dir/state"
mkdir -m 700 "$XDG_RUNTIME_DIR"
export DBUS_SYSTEM_BUS_ADDRESS="unix:path=$dir/bus" DBUS_SESSION_BUS_ADDRESS="unix:path=$dir/none"
dbus-daemon --session --nofork --address="$DBUS_SYSTEM_BUS_ADDRESS" > "$dir/bus.log" 2>&1 &
until [ -S "$dir/bus" ]; do sleep 0.1; done

nexus daemon > "$dir/daemon.log" 2>&1 &
daemon=$!
for _ in $(seq 100); do
  answer=$(nexus status 2> "$dir/status.log") || true
  [ "$answer" != "NetworkManager is not running" ] || break
  kill -0 "$daemon" # still up
  sleep 0.1
done
echo "$answer"
[ "$answer" = "NetworkManager is not running" ]
