# Changelog

All notable changes to this project are documented here. The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and versions follow [Semantic Versioning](https://semver.org/).

## [Unreleased]

## [0.7.0] - 2027-01-02

### Added

- Added Vercel Token Pass models to give tests and evals more low-cost model options.

## [0.6.0] - 2026-12-28

### Added

- Added `make check` to build the AMD64 image and run the toolchain, runtime configuration, and entrypoint checks locally. The pull request build uses the same Makefile targets.

### Changed

- `agent-base` defaults to the `vercel_ai_gateway_cached` provider, automatic tool approval, and disabled Goose telemetry. Workflows can override all three defaults and supply their model at runtime. [#36](https://github.com/flok-ai/agent-images/pull/36)

### Fixed

- Copy uv and uvx 0.13.13 from Astral's pinned image to avoid the PyPI binary's crash under AMD64 QEMU on ARM64. [#36](https://github.com/flok-ai/agent-images/pull/36)

## [0.5.0] - 2026-12-24

### Added

- Baked the `vercel_ai_gateway_cached` provider into `agent-base`. It lists Claude, OpenAI, and Gemini generation models with a 250,000-token context limit and enables automatic prompt caching for the listed Claude models. [#32](https://github.com/flok-ai/agent-images/pull/32)
- Added `is-model-allowed`, a workflow preflight that requires an exact model entry with automatic prompt caching for Anthropic selections. [#32](https://github.com/flok-ai/agent-images/pull/32)

## [0.4.0] - 2026-12-04

Make available in the image.

### Added

- `make` (Debian package only, no compiler toolchain), so agent steps can run repositories that use Makefiles.

## [0.3.0] - 2026-12-04

Dependency upgrades, Terraform CLI and versioned image tags.

### Added

- Terraform CLI 1.17.3 in the image, with the release zip verified against a pinned sha256 ([#24](https://github.com/flok-ai/agent-images/pull/24)).
- Pull request build check: builds the AMD64 image and runs the offline runtime checks without publishing ([#24](https://github.com/flok-ai/agent-images/pull/24)).
- Semver image tags: pushing a `vMAJOR.MINOR.PATCH` git tag adds the matching `MAJOR.MINOR.PATCH` tag to the image already published for that commit, without rebuilding or moving `latest` ([#25](https://github.com/flok-ai/agent-images/pull/25)).

### Changed

- Goose 1.48.0 to 1.61.1, Python 3.12.12 to 3.12.16, Node 24.22.1 to 24.23.0 (npm 11.21.3), uv 0.9.4 to 0.13.13, gh 2.99.0 to 2.106.1 and tsx 4.20.6 to 4.23.15 ([#24](https://github.com/flok-ai/agent-images/pull/24)). TypeScript stays at 5.9.3.
- Image publishing workflow hardened ([#20](https://github.com/flok-ai/agent-images/pull/20)).

## [0.2.0] - 2026-11-20

Relicensed for the move to [flok](https://github.com/flok-ai).

### Changed

- License changed from MIT to the GNU Affero General Public License v3.0 only (AGPL-3.0-only). Copies, modified versions and network deployments must keep the attribution in `NOTICE`. Versions up to and including 0.1.0 remain MIT.

### Added

- `NOTICE` with the attribution term, `REUSE.toml` and `CONTRIBUTING.md`.

## [0.1.0] - 2026-11-20

Initial release: the shared `agent-base` image used by every agent step in the cluster.

### Added

- `agent-base` image: goose on Debian with Python, Node and the GitHub CLI, running as a non-root user ([#3](https://github.com/julie-ng/ai-native-sdlc-agent-images/pull/3)).
- CI publishing to the container registry through GitHub OIDC, after an offline entrypoint check.
- Runtime entrypoint: loads mounted secrets, sets the Git identity and imports the commit-signing key into a fresh private GPG home ([#8](https://github.com/julie-ng/ai-native-sdlc-agent-images/pull/8)).
- GitHub token from the token broker: the entrypoint exchanges the pod's projected ServiceAccount token for a short-lived, role-scoped GitHub token, failing fast without printing secrets ([#11](https://github.com/julie-ng/ai-native-sdlc-agent-images/pull/11)).
- Decision records: GitHub CLI over MCP, and goose as a light harness over provider SDKs ([#4](https://github.com/julie-ng/ai-native-sdlc-agent-images/pull/4)).

### Removed

- Mounted shared GitHub token (PAT) support: GitHub access now comes only from the token broker ([#13](https://github.com/julie-ng/ai-native-sdlc-agent-images/pull/13)).

[Unreleased]: https://github.com/flok-ai/agent-images/compare/v0.7.0...HEAD
[0.7.0]: https://github.com/flok-ai/agent-images/compare/v0.6.0...v0.7.0
[0.6.0]: https://github.com/flok-ai/agent-images/compare/v0.5.0...v0.6.0
[0.5.0]: https://github.com/flok-ai/agent-images/compare/v0.4.0...v0.5.0
[0.4.0]: https://github.com/flok-ai/agent-images/compare/v0.3.0...v0.4.0
[0.3.0]: https://github.com/flok-ai/agent-images/compare/v0.2.0...v0.3.0
[0.2.0]: https://github.com/julie-ng/ai-native-sdlc-agent-images/compare/v0.1.0...v0.2.0
[0.1.0]: https://github.com/julie-ng/ai-native-sdlc-agent-images/releases/tag/v0.1.0
