#!/usr/bin/env bash
# Configure Claude Code to use an Anthropic-compatible gateway (default: WishToApp).
# Appends exports to your shell rc file. Your key never leaves this machine.
set -euo pipefail
BASE_URL="${BASE_URL:-https://sub2api.wishtoapp.com}"
echo "== Claude Code gateway setup =="
echo "Base URL: ${BASE_URL}"
printf "Paste your API key (sk-...): "
read -rs KEY < /dev/tty
echo
RC="${HOME}/.bashrc"
[ -n "${ZSH_VERSION:-}" ] || [ "$(basename "${SHELL:-}")" = "zsh" ] && RC="${HOME}/.zshrc"
{
  echo ""
  echo "# Claude Code gateway (added by wishtoapp-ai-starter-kit)"
  echo "export ANTHROPIC_BASE_URL=\"${BASE_URL}\""
  echo "export ANTHROPIC_AUTH_TOKEN=\"${KEY}\""
} >> "${RC}"
if command -v curl >/dev/null 2>&1; then
  if curl -fsS -H "Authorization: Bearer ${KEY}" "${BASE_URL}/v1/models" >/dev/null; then
    echo "Key OK."
  else
    echo "Warning: could not list models. See docs/TROUBLESHOOTING.md"
  fi
fi
echo "Written to ${RC}. Run: source ${RC} && claude"
