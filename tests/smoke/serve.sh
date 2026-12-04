#!/usr/bin/env bash
# Start the built server for the gates, in the background, from the project's
# root. The agents gate runs it again after it kills the server mid review
# (FLOWLINE_GATE_RESTART="bash tests/smoke/serve.sh"). Each gate account says a
# client address of its own in X-Gate-Client, so the server is told to read
# the caller's address from that header: the registration limit then counts
# the gate's accounts apart.
set -euo pipefail
art="$(ls -d dist/flowline-*/ | head -n 1)"
mkdir -p "${FLOWLINE_GATE_DATA:=$PWD/.gate-data}"
JAC_TRANSPORT_CLIENT_HEADER=x-gate-client \
JAC_FLOWLINE_LISTEN="127.0.0.1:${FLOWLINE_GATE_PORT:-8000}" \
JAC_FLOWLINE_DATA="$FLOWLINE_GATE_DATA" \
    nohup "${art}flowline" >> serve.log 2>&1 &
echo $! > serve.pid
