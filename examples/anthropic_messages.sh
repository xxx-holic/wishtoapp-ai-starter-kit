#!/usr/bin/env bash
# Anthropic Messages protocol via gateway. Usage: ANTHROPIC_AUTH_TOKEN=sk-... ./anthropic_messages.sh
BASE="${ANTHROPIC_BASE_URL:-https://sub2api.wishtoapp.com}"
curl -sS "${BASE}/v1/messages" \
  -H "x-api-key: ${ANTHROPIC_AUTH_TOKEN}" \
  -H "anthropic-version: 2023-06-01" \
  -H "content-type: application/json" \
  -d '{"model":"'"${MODEL:-claude-sonnet-5-5}"'","max_tokens":256,"messages":[{"role":"user","content":"Hi"}]}'
echo
