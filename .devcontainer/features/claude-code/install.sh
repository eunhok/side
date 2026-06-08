#!/usr/bin/env bash
# Installs @anthropic-ai/claude-code globally at the version supplied by
# the feature's `version` option. Runs at image-build time as root, after
# the upstream node feature (per `installsAfter`).
#
# Failing here aborts the image build — that's the parity guarantee.
set -euo pipefail

VERSION="${VERSION:-latest}"

echo "Installing @anthropic-ai/claude-code@${VERSION}..."

if ! command -v npm >/dev/null 2>&1; then
    echo "✗ npm not on PATH — installsAfter ordering broken (expected node feature to run first)" >&2
    exit 1
fi

npm install -g "@anthropic-ai/claude-code@${VERSION}"

if ! command -v claude >/dev/null 2>&1; then
    echo "✗ claude binary not found after install" >&2
    exit 1
fi

INSTALLED_VERSION="$(claude --version 2>/dev/null || echo 'unknown')"
echo "✓ claude-code installed: ${INSTALLED_VERSION}"