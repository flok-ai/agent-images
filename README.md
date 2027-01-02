# Flok Agent Base Image

Shared base for headless agents of the [flok](https://github.com/flok-ai) platform.

[![Maintainability](https://qlty.sh/gh/flok-ai/projects/agent-images/maintainability.svg)](https://qlty.sh/gh/flok-ai/projects/agent-images)

> [!IMPORTANT]
> Please note, the individual customizations via Goose recipes for our planner, coder, and reviewer agents are found in the [flok-ai/workflows](https://github.com/flok-ai/workflows) repository. This image is tooling only.

## Built on Goose

The flok image is built on top of [Goose](https://goose-docs.ai/), an Agentic AI Foundation (AAIF) governed project. Goose was also chosen for its ability to run _without_ a harness, providing maximum flexibility for an agnostic AI stack, incl. model families and optionally harnesses.

| Item | Details |
|---|---|
| Image | `aisdlctb1fcr.azurecr.io/agent-base`, published in private Azure Container Registry |
| Base Image | Official Goose on Debian, e.g. `ghcr.io/aaif-goose/goose` |
| Target | `linux/amd64`. Development hosts may be ARM64. |
| Runtime | `goose` (UID/GID 1000) with home `/home/goose` and working directory `/workspace`. No usable sudo. |
| Default Command | `bash` |

## Build defaults

This base image is largely used to pre-install tools for the agent.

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
- Python, Node and uv come from pinned official distribution images. Astral's statically linked uv binaries work under AMD64 QEMU on the tested ARM64 host, where the PyPI binary segfaults. System tools include git, GPG, curl, jq, make and ripgrep from Debian packages (`make` only, no compiler toolchain).
- Source images are digest-pinned. Debian repositories and transitive npm dependencies are not snapshot-locked; the `gh` archive is version-pinned but not checksum-verified (Terraform is). Builds are not fully reproducible.
- The build-context allowlist excludes Git metadata, credentials, handoffs and unrelated local files. It does not audit upstream images.

The current AMD64 image measures **0.956 GB** uncompressed. Build measurements and their limits are in [the comparison report](./architecture/decisions/001-appendix-base-image-comparison.md). The historical 46.7% comparison predates Node 24 and GitLab removal.

## How to Use

Below are instructions for building and testing the image locally.

> [!IMPORTANT]
> The image is published to a private registry and not available publicly.

Pull the latest image (or use a version tag)

```sh
az acr login --name aisdlctb1fcr
docker pull --platform linux/amd64 aisdlctb1fcr.azurecr.io/agent-base:latest
```

Open an interactive shell inside the container to test the tooling, e.g. `node`, `uv`, etc.

```sh
docker run \
  --rm \
  -it \
  --platform linux/amd64 \
  --entrypoint sh \
  aisdlctb1fcr.azurecr.io/agent-base:latest
```

Type `exit` to close terminal.

### Goose runtime configuration

The [Dockerfile](./Dockerfile) sets the image defaults as `ENV`. Override them with Docker `-e` or `--env-file`, or set `env` in the workflow's container spec. The image ships without a Goose `config.yaml`. Goose reads these environment variables before file settings.

To audit the defaults in a built image, run `docker image inspect agent-base:dev --format '{{json .Config.Env}}'`.

| Variable | Image default | Purpose |
|---|---|---|
| `GOOSE_PROVIDER` | `vercel_ai_gateway_cached` | Uses the bundled [Vercel AI Gateway provider](./providers/vercel_ai_gateway_cached.json). |
| `GOOSE_MODE` | `auto` | Automatically approves tool calls in unattended runs. |
| `GOOSE_TELEMETRY_ENABLED` | `false` | Disables Goose's anonymous usage telemetry. |
| `GOOSE_MODEL` | Set at runtime | Selects the model for the run. |

For lower-cost testing and evals, set `GOOSE_MODEL` to a Token Pass model such as `zai/glm-5.3-flash`. See the [bundled provider config](./providers/vercel_ai_gateway_cached.json) for model IDs. To use [Token Pass credits](https://vercel.com/docs/ai-gateway/token-pass), supply an `AI_GATEWAY_API_KEY` from a Vercel team with an active subscription.

### Headless Execution

Use `goose run` for headless execution. This example uses the default provider with a model and API key supplied at runtime.

```sh
# Export your AI Gateway key
export AI_GATEWAY_API_KEY="…"

# Then run
docker run \
  --rm \
  --platform linux/amd64 \
  -e AI_GATEWAY_API_KEY \
  -e GOOSE_MODEL=openai/gpt-5.4 \
  aisdlctb1fcr.azurecr.io/agent-base:latest \
  goose run --text 'Reply with OK.'
```

## Development

### Build and check

> [!IMPORTANT]
> These checks make no real-model calls and do not verify gateway authentication.

Run `make check` to build `agent-base:dev` for `linux/amd64` and run all three offline checks.

> [!TIP]
> On arm64 hosts, e.g. macs, if `make check` returns a **QEMU error**, this is a known [qemu amd64 emulation bug](https://gitlab.com/qemu-project/qemu/-/issues/3130). Just remove every `--platform linux/amd64` and try again.

| Command | Purpose |
|---|---|
| `make build` | Build the local test image. |
| `make check-smoke` | Check the toolchain, runtime permissions and recipe validation. |
| `make check-runtime-config` | Verify environment-only provider and model routing without a config file, using a loopback mock API and a synthetic key. |
| `make check-entrypoint` | Check runtime secret loading and commit signing with fake credentials. |

The individual checks use the local image from `make build`.

## Runtime secrets and Git setup

The entrypoint runs as `goose`.

[CI](./.github/workflows/build-check.yml) checks secret loading and Git signing with fake credentials, and token exchange with a local stub.

> [!IMPORTANT]
> Git setup requires a writable `$HOME`. Keep the runtime home out of image builds.

### Environment Variables

- `AGENT_SECRETS_DIR`: optional files read before starting. Defaults to `/mnt/agent-secrets`.
- `GIT_USER_NAME`: global Git identity, username
- `GIT_USER_EMAIL`: global Git identity, email
- `GH_TOKEN_BROKER_URL`: enables the broker. The entrypoint exchanges the ServiceAccount token for `GH_TOKEN` and configures GitHub HTTPS credentials. If unset, any existing `GH_TOKEN` is preserved.
- `GH_TOKEN_BROKER_TOKEN_PATH`: points to the projected ServiceAccount token. Defaults to `/var/run/secrets/broker/token`.

Broker failures stop startup. See the [token broker reference](https://github.com/flok-ai/flok/blob/main/architecture/reference/token-broker.md).

### Configuration Files

- `vercel-ai-gateway-api-key` overrides `AI_GATEWAY_API_KEY` when mounted.
- `agent-gpg-private-key` enables Git commit signing. Use an unencrypted ASCII-armored key. An invalid key stops startup.

## License

[flok](https://github.com/flok-ai) agent images are licensed under the [GNU Affero General Public License v3.0 only](./LICENSE) (AGPL-3.0-only). Copies, modified versions and network deployments must keep the attribution described in [NOTICE](./NOTICE).

Versions up to and including v0.1.0 were released under the MIT License.
