# Provider definitions

`providers/vercel_ai_gateway_cached.json` is copied to `/home/goose/.config/goose/custom_providers/`, root-owned and read-only. goose loads every `*.json` there. It defines `vercel_ai_gateway_cached`: Vercel AI Gateway with automatic prompt caching (`caching: "auto"`) for the listed Claude models. OpenAI models use their native caching. The image selects this provider by default through `GOOSE_PROVIDER`, which workflows can override.

- **Adding a model:** use the catalog model ID as `name` and set `context_limit` to the project’s 250,000-token cap or the model’s supported context window if smaller. Add the caching `request_params` only for Claude models. Declare every model a workflow uses. goose can fall back to 128,000 tokens for undeclared models. Then release the image. [AI Gateway model list](https://ai-gateway.vercel.sh/v1/models)
- **Overriding for one run:** mount a file at `/home/goose/.config/goose/custom_providers/vercel_ai_gateway_cached.json`. It replaces the baked file for that container, for example to try a model before the next release. Add the model here afterwards; do not keep an override as the default.

Run `is-model-allowed` before launching Goose to check that the selected Claude model has an exact entry with `caching: "auto"` in the active provider file. Pass the same provider and model explicitly to Goose so recipe settings cannot change the selection after the check.

```sh
is-model-allowed &&
  goose run --provider "$GOOSE_PROVIDER" --model "$GOOSE_MODEL" --recipe /recipes/smoke-test.yaml
```
