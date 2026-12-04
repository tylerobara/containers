#!/bin/sh
# Smoke test for the metrics-server image.
# Usage: IMAGE=<ref> VERSION=<e.g. 0.9.1> ./test.sh
# The /openapi/v2 protobuf check needs the source tree, so it runs in the
# melange build rather than here.
set -eu
: "${IMAGE:?set IMAGE}" "${VERSION:?set VERSION}"

fail() { echo "FAIL: $1"; exit 1; }

for p in /bin/sh /bin/bash /usr/bin/apk; do
  docker run --rm --entrypoint "$p" "$IMAGE" true >/dev/null 2>&1 \
    && fail "$p present in prod image" || true
done

echo "Testing --version reports v$VERSION..."
out=$(docker run --rm "$IMAGE" --version 2>&1 || true)
echo "$out" | grep -qx "v$VERSION" || fail "--version does not report v$VERSION: $out"

echo "Testing startup reaches the in-cluster config step..."
out=$(docker run --rm "$IMAGE" --cert-dir=/tmp 2>&1 || true)
echo "$out" | grep -q "unable to load in-cluster configuration" \
  || fail "startup does not reach its API-server step: $out"

echo "Testing entrypoint and user..."
ep=$(docker inspect --format '{{.Config.Entrypoint}}' "$IMAGE")
[ "$ep" = "[/usr/bin/metrics-server]" ] || fail "entrypoint is '$ep'"
user=$(docker inspect --format '{{.Config.User}}' "$IMAGE")
[ "$user" = "65532" ] || fail "user is '$user', expected 65532"

echo "All metrics-server tests passed!"
