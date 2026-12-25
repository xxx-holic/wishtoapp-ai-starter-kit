#!/usr/bin/env bash
# Start one Codex session. Do not source this file.
bash "$(dirname -- "$0")/launch-gateway.sh" codex "$@"
