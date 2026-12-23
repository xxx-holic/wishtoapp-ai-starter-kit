#!/usr/bin/env bash
# List models available to your key (each key is bound to one group).
BASE="${OPENAI_BASE_URL:-https://sub2api.wishtoapp.com/v1}"
curl -sS "${BASE}/models" -H "Authorization: Bearer ${OPENAI_API_KEY}" | python3 -c 'import json,sys; [print(m["id"]) for m in json.load(sys.stdin).get("data",[])]'
