# Architecture decisions

| ADR | Decision | Status |
|---|---|---|
| [001](001-agent-base-image.md) | Official Goose/Debian base for `agent-base` | Accepted |
| [002](002-github-cli.md) | GitHub CLI instead of GitHub MCP | Accepted |
| [003](003-light-harness.md) | Goose as a light harness around capable models | Accepted |

## Decision log

| Date/context | Decision and reasoning |
|---|---|
| 2026-10-22 bootstrap | Review repository guidance separately from the first Dockerfile PR. |
| 2026-10-22 image contract | Name the image `agent-base`; keep the project prefix in the registry/organization namespace. |
| 2026-10-22 runtime | `goose`, UID 1000, on AMD64; environment variables select provider/model. Goose calls model providers without additional coding harness CLIs. |
| 2026-10-22 base accepted | Use official Goose/Debian; remove Microsoft-specific build paths. [ADR-001](001-agent-base-image.md) preserves the comparison and tradeoffs. |
| 2026-10-22 Node LTS | Upgrade Node 22 to the latest verified LTS, 24.22.1, with bundled npm 11.19.1; pin the image digest. |
| 2026-10-22 GitHub-only demo | Remove GitLab CLI from installation and smoke checks; this demo only needs GitHub. |
| 2026-10-22 remaining defaults | Python 3.12 with venv/uv, TypeScript/tsx and GPG. Keys arrive at runtime. Role skills/task recipes are deferred; ship only an optional smoke recipe. |
| 2026-11-10 issue #7 | Load optional CSI files at startup; keep credentials out of image layers and use a fresh private GPG home to select only the mounted signing key. |
| 2026-11-19 issue #10 | Get the GitHub token from the token broker (`GH_TOKEN_BROKER_URL`) using the projected ServiceAccount token. The broker takes precedence; the mounted PAT path stays for one release so this can merge before the workflow switches, then is removed. MVP: no retry or refresh, since installation tokens outlast an agent step. |
| 2026-11-20 issue #12 | Remove mounted GitHub PAT support after the workflow switched to the broker and the infrastructure removed the PAT mount. |
| 2026-12-23 issue #31 | Bake the `vercel_ai_gateway_cached` provider definition into the image as the default, replacing the ConfigMap in flok-ai/workflows (flok-ai/workflows#38). Every run of the image gets gateway caching without fetching or copying the file. The definition does not select a provider or model. |
| [Issue #39](https://github.com/flok-ai/agent-images/issues/39) | Build and check versioned images independently of the `main` build so releases can publish without waiting for it. The two builds can produce different digests. Downstream consumers track the digest of the published versioned image. |
