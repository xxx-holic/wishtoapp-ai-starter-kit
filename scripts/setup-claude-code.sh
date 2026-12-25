#!/usr/bin/env bash
# Start one Claude Code session. Do not source this file.
bash "$(dirname -- "$0")/launch-gateway.sh" claude "$@"
