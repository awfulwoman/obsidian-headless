#!/bin/sh
# Smoke test for a built image. Usage: tests/smoke.sh <image>
# No network and no Obsidian account: it checks the install and the entrypoint's
# own guards, not a real sync.
set -eu
image="${1:?usage: smoke.sh <image>}"

ver=$(docker run --rm --entrypoint ob "$image" --version)
echo "ob $ver"
node_major=$(docker run --rm --entrypoint node "$image" -p 'process.versions.node.split(".")[0]')
[ "$node_major" -ge 22 ] || { echo "Node $node_major is older than 22" >&2; exit 1; }

# Without a token the entrypoint must refuse to start, and say why.
set +e
out=$(docker run --rm "$image" 2>&1)
rc=$?
set -e
[ "$rc" -ne 0 ] || { echo "entrypoint started without OBSIDIAN_AUTH_TOKEN" >&2; exit 1; }
echo "$out" | grep -q OBSIDIAN_AUTH_TOKEN || { echo "no token message: $out" >&2; exit 1; }

# With a token and name but a missing vault directory, it must say so.
set +e
out=$(docker run --rm -e OBSIDIAN_AUTH_TOKEN=x -e VAULT_NAME=x -e VAULT_PATH=/nope "$image" 2>&1)
rc=$?
set -e
[ "$rc" -eq 64 ] || { echo "expected exit 64 for a missing vault, got $rc: $out" >&2; exit 1; }
# Nothing is syncing in a bare container, so the healthcheck must say unhealthy.
set +e
docker run --rm --entrypoint healthcheck.sh "$image"
rc=$?
set -e
[ "$rc" -eq 1 ] || { echo "healthcheck should fail with no sync running, got $rc" >&2; exit 1; }
echo "smoke ok"
