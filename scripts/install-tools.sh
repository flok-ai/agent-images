#!/bin/sh
set -eu
export DEBIAN_FRONTEND=noninteractive
apt-get update
apt-get install -y --no-install-recommends \
  bash ca-certificates curl git gnupg jq make ripgrep unzip \
  libstdc++6 libgcc-s1 libbz2-1.0 libffi8 libexpat1 liblzma5 \
  libsqlite3-0 libreadline8 zlib1g libssl3
rm -rf /var/lib/apt/lists/*
ldconfig

# Release sources: https://github.com/cli/cli/releases
arch="$(dpkg --print-architecture)"
curl -fsSL "https://github.com/cli/cli/releases/download/v${GH_VERSION}/gh_${GH_VERSION}_linux_${arch}.tar.gz" -o /tmp/gh.tar.gz
tar -xzf /tmp/gh.tar.gz -C /tmp
install -m 0755 "/tmp/gh_${GH_VERSION}_linux_${arch}/bin/gh" /usr/local/bin/gh
rm -rf /tmp/gh.tar.gz "/tmp/gh_${GH_VERSION}_linux_${arch}"

# Release sources: https://releases.hashicorp.com/terraform/
# Checksums are pinned from the release's SHA256SUMS file; update them with TERRAFORM_VERSION.
case "$arch" in
  amd64) tf_sha256=c020da3e2b9e6ab1484119034bfe4233aa2b1669fc10e2455edded020ccd0510 ;;
  arm64) tf_sha256=f776c79bfd8ab9c2ddef36a2a2c27b8b44f9cd0ab56f7e6ce1e39e5884a985db ;;
  *) echo "Unsupported architecture for Terraform: $arch" >&2; exit 1 ;;
esac
curl -fsSL "https://releases.hashicorp.com/terraform/${TERRAFORM_VERSION}/terraform_${TERRAFORM_VERSION}_linux_${arch}.zip" -o /tmp/terraform.zip
echo "${tf_sha256}  /tmp/terraform.zip" | sha256sum -c -
unzip -q -o /tmp/terraform.zip terraform -d /usr/local/bin
chmod 0755 /usr/local/bin/terraform
rm -f /tmp/terraform.zip

python3 -m pip install --no-cache-dir "uv==${UV_VERSION}"
npm install --global --cache /tmp/agent-npm-cache \
  "typescript@${TYPESCRIPT_VERSION}" "tsx@${TSX_VERSION}"
rm -rf /tmp/agent-npm-cache
