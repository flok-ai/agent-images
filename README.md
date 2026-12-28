# Agent images

[![Maintainability](https://qlty.sh/gh/flok-ai/projects/agent-images/maintainability.svg)](https://qlty.sh/gh/flok-ai/projects/agent-images)

Shared base for headless Goose agents in the [flok](https://github.com/flok-ai). Contributors: read [AGENTS.md](AGENTS.md).

- **Image:** `agent-base`, published to Azure Container Registry; see [Publishing](#publishing).
- **Base:** official Goose on Debian 12. [ADR-001](architecture/decisions/001-agent-base-image.md) records the choice and historical size comparison.
- **Target:** `linux/amd64`; development hosts may be ARM64.
- **Runtime:** `goose`, UID/GID 1000; home `/home/goose`; working directory `/workspace`; no usable sudo.
- **Configuration:** provider/model and secrets arrive at runtime. No baked `config.yaml` or automatic model invocation. Goose provider definitions are baked in; see [Provider definitions](#provider-definitions).
- **Default command:** `bash`, with runtime secret setup before command execution.
- **Demo scope:** GitHub only. Role images and skills are later work.
- **In use:** every agent step of the flok workflow runs `agent-base`. The [workflows repository](https://github.com/flok-ai/workflows/blob/main/agent-images.versions.yaml) pins the tag and resolves it to a digest.

## Build and check

```sh
docker build --platform linux/amd64 -t agent-base:dev .
docker run --rm --network none --platform linux/amd64 agent-base:dev sh /usr/local/bin/agent-image-smoke-test
docker run --rm -i --network none --platform linux/amd64 agent-base:dev python3 - < scripts/check-runtime-config.py
docker run --rm -i --network none --platform linux/amd64 -v "$PWD/scripts/stub-token-broker.js:/tmp/stub-token-broker.js:ro" agent-base:dev sh -s < scripts/check-entrypoint.sh
```

- The first check exercises the toolchain, runtime permissions and recipe validation.
- The second uses a loopback mock API with a synthetic key. It verifies environment-only provider/model routing without a config file.
- The third checks runtime secret loading and commit signing with fake credentials.
- These checks make no real-model calls and do not verify gateway authentication.

For a real task:

- Supply `GOOSE_PROVIDER`, `GOOSE_MODEL`, and the chosen provider's runtime authentication.
- Run the optional [model-backed smoke recipe with the model preflight](#provider-definitions). It makes model calls and is separate from the offline checks.
- Clone the repository with writable files and set the process working directory to that checkout.

In the cluster, flok workflow runs exercise what these checks don't:

- Kubernetes execution, CSI secret delivery and real-model calls, since the initial release on 2026-11-11.
- GitHub tokens from the token broker, since 2026-11-20.

## Build defaults

| Component | Version | Description |
|---|---|---|
| Goose | 1.61.1 | Headless agent runtime; inherited from the pinned upstream image. |
| Python | 3.12.16 | Python tasks and virtual environments via `venv`. |
| uv | 0.13.13 | Python package and environment tooling. |
| Node | 24.23.0 | Latest LTS verified on 2026-12-04; JavaScript runtime. |
| npm / npx | 11.21.3 | Bundled Node package manager and package runner. |
| TypeScript | 5.9.3 | TypeScript compiler (`tsc`). |
| tsx | 4.23.15 | Run TypeScript files directly. |
| gh | 2.106.1 | GitHub CLI for issues, pull requests and API access. |
| Terraform | 1.17.3 | Terraform CLI; release zip checksum-verified at build. No cloud credentials or provider config baked in. |

Version and build notes:

- Node follows the [latest LTS release](https://nodejs.org/en/about/previous-releases), pinned to a concrete version and image digest; [official release index](https://nodejs.org/dist/index.json). Upgrade deliberately rather than floating with each build.
- Goose follows the historical spike. Python 3.12 and the other tool versions are initial defaults, customizable later; no claim that every component is the latest or security-approved version.
- Python and Node come from pinned official distribution images. System tools include git, GPG, curl, jq, make and ripgrep from Debian packages (`make` only, no compiler toolchain).
- Source images are digest-pinned. Debian repositories and transitive pip/npm dependencies are not snapshot-locked; the `gh` archive is version-pinned but not checksum-verified (Terraform is). Builds are not fully reproducible.
- The build-context allowlist excludes Git metadata, credentials, handoffs and unrelated local files. It does not audit upstream images.

The current AMD64 image measures **0.956 GB** uncompressed. Build measurements and their limits are in [the comparison report](./architecture/decisions/001-appendix-base-image-comparison.md). The historical 46.7% comparison predates Node 24 and GitLab removal.

## Decision log

| Date/context | Decision and reasoning |
|---|---|
| 2026-10-22 bootstrap | Review repository guidance separately from the first Dockerfile PR. |
| 2026-10-22 image contract | Name the image `agent-base`; keep the project prefix in the registry/organization namespace. |
| 2026-10-22 runtime | `goose`, UID 1000, on AMD64; environment variables select provider/model. Goose calls model providers without additional coding harness CLIs. |
| 2026-10-22 base accepted | Use official Goose/Debian; remove Microsoft-specific build paths. [ADR-001](architecture/decisions/001-agent-base-image.md) preserves the comparison and tradeoffs. |
| 2026-10-22 Node LTS | Upgrade Node 22 to the latest verified LTS, 24.22.1, with bundled npm 11.19.1; pin the image digest. |
| 2026-10-22 GitHub-only demo | Remove GitLab CLI from installation and smoke checks; this demo only needs GitHub. |
| 2026-10-22 remaining defaults | Python 3.12 with venv/uv, TypeScript/tsx and GPG. Keys arrive at runtime. Role skills/task recipes are deferred; ship only an optional smoke recipe. |
| 2026-11-10 issue #7 | Load optional CSI files at startup; keep credentials out of image layers and use a fresh private GPG home to select only the mounted signing key. |
| 2026-11-19 issue #10 | Get the GitHub token from the token broker (`GH_TOKEN_BROKER_URL`) using the projected ServiceAccount token. The broker takes precedence; the mounted PAT path stays for one release so this can merge before the workflow switches, then is removed. MVP: no retry or refresh, since installation tokens outlast an agent step. |
| 2026-11-20 issue #12 | Remove mounted GitHub PAT support after the workflow switched to the broker and the infrastructure removed the PAT mount. |
| 2026-12-23 issue #31 | Bake the `vercel_ai_gateway_cached` provider definition into the image as the default, replacing the ConfigMap in flok-ai/workflows (flok-ai/workflows#38). Every run of the image gets gateway caching without fetching or copying the file. The definition does not select a provider or model. |

## Provider definitions

`providers/vercel_ai_gateway_cached.json` is copied to `/home/goose/.config/goose/custom_providers/`, root-owned and read-only. goose loads every `*.json` there. It defines `vercel_ai_gateway_cached`: Vercel AI Gateway with automatic prompt caching (`caching: "auto"`) for the listed Claude models. OpenAI models use their native caching. A run uses it only when `GOOSE_PROVIDER=vercel_ai_gateway_cached`.

- **Adding a model:** use the catalog model ID as `name` and set `context_limit` to the project’s 250,000-token cap or the model’s supported context window if smaller. Add the caching `request_params` only for Claude models. Declare every model a workflow uses. goose can fall back to 128,000 tokens for undeclared models. Then release the image. [AI Gateway model list](https://ai-gateway.vercel.sh/v1/models)
- **Overriding for one run:** mount a file at `/home/goose/.config/goose/custom_providers/vercel_ai_gateway_cached.json`. It replaces the baked file for that container, for example to try a model before the next release. Add the model here afterwards; do not keep an override as the default.

Run `is-model-allowed` before launching Goose to check that the selected Claude model has an exact entry with `caching: "auto"` in the active provider file. Pass the same provider and model explicitly to Goose so recipe settings cannot change the selection after the check.

```sh
is-model-allowed &&
  goose run --provider "$GOOSE_PROVIDER" --model "$GOOSE_MODEL" --recipe /recipes/smoke-test.yaml
```

## Publishing

Images are published to Azure Container Registry when changes are pushed to `main`; pushing a semver tag such as `v0.3.0` adds the matching `0.3.0` tag to the image already published from that commit.

## Runtime secrets and Git setup

The entrypoint reads optional files from `AGENT_SECRETS_DIR` (default `/mnt/agent-secrets`) as `goose`, then executes the supplied command. With no files or identity variables, it starts `bash` as before. Mounted files override corresponding environment values; absent files leave them unchanged.

| File | Runtime setup |
|---|---|
| `vercel-ai-gateway-api-key` | Exports `AI_GATEWAY_API_KEY`. |
| `agent-gpg-private-key` | Imports an unencrypted ASCII-armored private key into a fresh private `GNUPGHOME` under `$HOME`; sets global Git signing fingerprint and enables commit signing. Invalid keys fail startup. |

The workflow supplies `GIT_USER_NAME` and `GIT_USER_EMAIL`; each nonempty value sets the corresponding global Git identity. `$HOME` must be writable. Provider/model selection remains in `GOOSE_PROVIDER` and `GOOSE_MODEL`. Secrets and signing state are runtime-only; do not persist the runtime home into an image.

### GitHub token broker

| Variable | Purpose |
|---|---|
| `GH_TOKEN_BROKER_URL` | When set, the entrypoint `POST`s to this URL with the projected ServiceAccount token as a bearer token (`curl`, 30-second timeout), exports the returned `token` as `GH_TOKEN` and configures the GitHub HTTPS credential helper. |
| `GH_TOKEN_BROKER_TOKEN_PATH` | Projected token file. Default `/var/run/secrets/broker/token`. |

With `GH_TOKEN_BROKER_URL` unset, the entrypoint leaves any existing `GH_TOKEN` in place and skips GitHub credential helper setup. A missing token file, a non-`200` answer or an unparsable response prints one fixed line with the HTTP status only and exits non-zero; tokens and response bodies are never printed. There is no retry or refresh: installation tokens last one hour, longer than an agent step. See the [token broker reference](https://github.com/flok-ai/flok/blob/main/architecture/reference/token-broker.md).

CI runs the entrypoint check from the checkout via stdin; it exercises missing secrets, environment preservation, fake mounted credentials, a generated throwaway signing key, a verified signed commit and a stub token broker on loopback (success, non-`200`, unparsable response, missing token file, variable unset), with networking disabled. It does not verify CSI delivery, projected-token mounting, the real broker or real GitHub authentication.

Local verification (2026-11-10): AMD64 build, entrypoint signing check, default shell/UID and offline provider routing passed on an ARM64 host. The full smoke check stopped at `uv --version` with a QEMU signal 11; native AMD64 CI validation remains unverified.

## License

[flok](https://github.com/flok-ai) agent images is licensed under the [GNU Affero General Public License v3.0 only](./LICENSE) (AGPL-3.0-only). Copies, modified versions and network deployments must keep the attribution described in [NOTICE](./NOTICE).

Versions up to and including v0.1.0 were released under the MIT License.
