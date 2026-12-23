#!/bin/sh
set -eu

if [ -z "${GOOSE_PROVIDER:-}" ] || [ -z "${GOOSE_MODEL:-}" ]; then
  printf '%s\n' 'is-model-allowed: set GOOSE_PROVIDER and GOOSE_MODEL before running Goose' >&2
  exit 1
fi

case $(printf '%s' "$GOOSE_MODEL" | tr '[:upper:]' '[:lower:]') in
  anthropic/*|claude-*) ;;
  *) exit 0 ;;
esac

if [ "$GOOSE_PROVIDER" != vercel_ai_gateway_cached ]; then
  printf 'is-model-allowed: %s requires GOOSE_PROVIDER=vercel_ai_gateway_cached for prompt caching\n' "$GOOSE_MODEL" >&2
  exit 1
fi

case ${GOOSE_PATH_ROOT:-} in
  /*) config_dir=$GOOSE_PATH_ROOT/config ;;
  *) config_dir=${XDG_CONFIG_HOME:-"$HOME/.config"}/goose ;;
esac
provider_file=$config_dir/custom_providers/vercel_ai_gateway_cached.json

if ! jq -es --arg provider "$GOOSE_PROVIDER" --arg model "$GOOSE_MODEL" '
  length == 1 and (.[0] |
    .name == $provider and
    (first(.models[] | select(.name == $model)) |
      .request_params.providerOptions.gateway.caching == "auto"))
' "$provider_file" >/dev/null 2>&1; then
  printf 'is-model-allowed: %s requires an exact model entry with caching set to "auto" in %s\n' \
    "$GOOSE_MODEL" "$provider_file" >&2
  exit 1
fi
