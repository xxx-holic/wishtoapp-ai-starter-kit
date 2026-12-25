#!/usr/bin/env bash
# Run as a separate process. Never generate shell source or a config file.
if [[ "${BASH_SOURCE[0]}" != "$0" ]]; then
    printf '%s\n' 'Run the launcher with bash, not source.' >&2
    return 2
fi
set +x
set -euo pipefail
saved_locale=${LC_ALL-}
export LC_ALL=C
die() { printf '%s\n' "$1" >&2; exit 2; }

case "${1:-}" in
    claude) suffix='' ;;
    codex)  suffix='/v1' ;;
    *) die 'Expected claude or codex.' ;;
esac
tool=$1
(( $# == 1 )) || die 'Use BASE_URL and MODEL, not arguments. Never put a key on the command line.'
default="https://sub2api.wishtoapp.com${suffix}"
base=${BASE_URL:-$default}
base=${base%/}
model=${MODEL:-gpt-6-astra}

# An HTTPS origin with DNS labels, optional port, and exactly the expected path.
label='[A-Za-z0-9]([A-Za-z0-9-]{0,61}[A-Za-z0-9])?'
pattern="^https://$label([.]$label)*(:[1-9][0-9]{0,4})?${suffix}$"
[[ ${#base} -le 270 && $base =~ $pattern ]] || die "Expected https://host[:port]${suffix}."
if [[ $base =~ :([0-9]+)(/v1)?$ ]]; then
    (( BASH_REMATCH[1] <= 65535 )) || die 'Invalid port.'
fi
if [[ $tool == codex ]]; then
    [[ $model =~ ^[A-Za-z0-9][A-Za-z0-9._:/-]{0,127}$ ]] || die 'Invalid model identifier.'
fi
binary=$(type -P "$tool") || die "Install $tool first."
printf 'Gateway: %s\n' "$base" >&2
if [[ $base != "$default" ]]; then
    printf 'Use this custom gateway for this session? Type YES: ' >&2
    IFS= read -r answer && [[ $answer == YES ]] || die 'Cancelled.'
fi
printf 'API key (hidden, one session only): ' >&2
IFS= read -rs key || die 'No key provided.'
printf '\n' >&2
[[ ${#key} -le 512 && $key =~ ^[A-Za-z0-9._~+/=-]+$ ]] || die 'Invalid API key format.'
if [[ -n $saved_locale ]]; then export LC_ALL="$saved_locale"; else unset LC_ALL; fi

if [[ $tool == claude ]]; then
    unset ANTHROPIC_API_KEY
    export ANTHROPIC_BASE_URL="$base" ANTHROPIC_AUTH_TOKEN="$key"
    unset key
    exec "$binary"
fi
export WISHTOAPP_API_KEY="$key"
unset key
exec "$binary" -m "$model" \
    -c "model_provider='wishtoapp'" \
    -c "model_providers.wishtoapp.name='WishToApp'" \
    -c "model_providers.wishtoapp.base_url='$base'" \
    -c "model_providers.wishtoapp.env_key='WISHTOAPP_API_KEY'" \
    -c "model_providers.wishtoapp.wire_api='responses'"
