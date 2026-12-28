#!/bin/sh
set -eu
test "$(id -un)" = goose
test "$(id -u)" = 1000
test -w /workspace
test -w "$HOME/.local/state/goose/logs"
test -w "$HOME/.local/share/goose"
test ! -f "$HOME/.config/goose/config.yaml"
test "$GOOSE_PROVIDER" = vercel_ai_gateway_cached
test "$GOOSE_MODE" = auto
test "$GOOSE_TELEMETRY_ENABLED" = false
test -z "${GOOSE_MODEL+x}"
provider="$HOME/.config/goose/custom_providers/vercel_ai_gateway_cached.json"
test ! -w "$provider"
python3 -c "import json, sys; assert json.load(open(sys.argv[1]))[\"name\"] == \"vercel_ai_gateway_cached\"" "$provider"
GOOSE_MODEL=anthropic/claude-sonnet-5.5 is-model-allowed
GOOSE_MODEL=google/gemini-helium is-model-allowed
if GOOSE_MODEL=anthropic/unlisted-smoke-test-model is-model-allowed 2>/dev/null; then
  echo 'FAIL: model check allowed an unlisted Anthropic model' >&2
  exit 1
fi
if command -v sudo >/dev/null 2>&1 && sudo -n true 2>/dev/null; then
  echo 'FAIL: runtime user can sudo' >&2
  exit 1
fi
goose --version
python3 --version
python3 -c 'import bz2, ctypes, lzma, readline, sqlite3, ssl; print("Python shared libraries: OK")'
uv --version
node --version
npm --version
tsc --version
tsx --version
gh --version
terraform version
jq --version
make --version
rg --version
git --version
gpg --version
python3 -m venv /tmp/agent-smoke-venv
/tmp/agent-smoke-venv/bin/python -m pip --version
rm -rf /tmp/agent-smoke-venv
npm --cache /tmp/agent-smoke-npm-cache cache verify
rm -rf /tmp/agent-smoke-npm-cache
goose recipe validate /recipes/smoke-test.yaml
echo 'Image smoke checks passed (no model call).'
