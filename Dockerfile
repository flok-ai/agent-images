# syntax=docker/dockerfile:1
FROM node:24.23.0-bookworm-slim@sha256:f3690d9da7fcdea20facb2f14f08cbd0f6e442164d8b4bae44f11e850597b48f AS node-source
FROM python:3.12.16-slim-bookworm@sha256:44cf1793efa7c7a476bb0f2cff81443f4a072c90c1cb127e2924933daa3e8c64 AS python-source
FROM ghcr.io/astral-sh/uv:0.13.13@sha256:b22461f453ec935bce4a4c3f81f6a0b108868936a28d19ba268187a561bb27af AS uv-source

FROM ghcr.io/aaif-goose/goose:v1.61.1@sha256:18bc66f8d2c09d739873f1117977a9e69a67c572619fdbb95503f6db7ca8ebad AS base
USER root
ENV HOME=/home/goose PATH=/usr/local/bin:$PATH

COPY --from=python-source /usr/local/ /usr/local/
# The PyPI wheel's uv binary segfaults under AMD64 QEMU on ARM64.
COPY --from=uv-source /uv /uvx /usr/local/bin/
COPY --from=node-source /usr/local/bin/node /usr/local/bin/node
COPY --from=node-source /usr/local/lib/node_modules/npm /usr/local/lib/node_modules/npm
RUN ln -sf ../lib/node_modules/npm/bin/npm-cli.js /usr/local/bin/npm \
    && ln -sf ../lib/node_modules/npm/bin/npx-cli.js /usr/local/bin/npx

ARG GH_VERSION=2.106.1
ARG TYPESCRIPT_VERSION=5.9.3
ARG TSX_VERSION=4.23.15
ARG TERRAFORM_VERSION=1.17.3
RUN --mount=type=bind,source=scripts/install-tools.sh,target=/tmp/install-tools.sh \
    sh /tmp/install-tools.sh

# Upstream supplies goose, UID/GID 1000. Provision writable runtime state.
# https://github.com/aaif-goose/goose/blob/v1.61.1/Dockerfile
RUN set -eu; \
    mkdir -p /workspace /home/goose/.config/goose \
      /home/goose/.local/state/goose/logs /home/goose/.local/share/goose; \
    chown -R goose:goose /workspace /home/goose; \
    install -d -o root -g root -m 0755 /home/goose/.config/goose/custom_providers

COPY --chown=goose:goose recipes/ /recipes/
# Root-owned and read-only; a workflow can override a file by mounting one at the same path.
# Pre-create the directory above so COPY applies mode 0644 only to the file.
COPY --chmod=644 providers/vercel_ai_gateway_cached.json /home/goose/.config/goose/custom_providers/
COPY scripts/smoke-test.sh /usr/local/bin/agent-image-smoke-test
COPY --chmod=755 scripts/agent-entrypoint.sh /usr/local/bin/agent-entrypoint
COPY --chmod=755 scripts/is-model-allowed.sh /usr/local/bin/is-model-allowed
WORKDIR /workspace
USER goose
# Runtime environment can override these defaults and supplies the model and credentials.
ENV GOOSE_PROVIDER=vercel_ai_gateway_cached \
    GOOSE_MODE=auto \
    GOOSE_TELEMETRY_ENABLED=false
ENTRYPOINT ["/usr/local/bin/agent-entrypoint"]
CMD ["bash"]
