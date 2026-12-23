#!/usr/bin/env bash
# Configure OpenAI Codex CLI with a custom OpenAI-compatible provider (default: WishToApp).
set -euo pipefail
BASE_URL="${BASE_URL:-https://sub2api.wishtoapp.com/v1}"
MODEL="${MODEL:-gpt-6-astra}"
printf "Paste your API key (sk-...): "
read -rs KEY < /dev/tty
echo
mkdir -p "${HOME}/.codex"
CFG="${HOME}/.codex/config.toml"
[ -f "${CFG}" ] && cp "${CFG}" "${CFG}.bak-$(date +%Y%m%d%H%M%S)"
cat > "${CFG}" <<EOF
model = "${MODEL}"
model_provider = "wishtoapp"

[model_providers.wishtoapp]
name = "WishToApp Relay"
base_url = "${BASE_URL}"
env_key = "OPENAI_API_KEY"
wire_api = "responses"
EOF
RC="${HOME}/.bashrc"
[ "$(basename "${SHELL:-}")" = "zsh" ] && RC="${HOME}/.zshrc"
printf '\nexport OPENAI_API_KEY="%s"\n' "${KEY}" >> "${RC}"
echo "Wrote ${CFG}. Run: source ${RC} && codex"
