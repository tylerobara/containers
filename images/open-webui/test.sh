#!/bin/sh
# Smoke test for the Open WebUI slim image.
# Usage: IMAGE=ghcr.io/tylerobara/containers/open-webui:0.14.3 \
#   VERSION=0.14.3 PLATFORM=linux/amd64 ./test.sh
set -eu
: "${IMAGE:?set IMAGE}" "${VERSION:?set VERSION}"
PLATFORM=${PLATFORM:-linux/amd64}

fail() { echo "FAIL: $1"; exit 1; }
run() { docker run --rm --platform "$PLATFORM" "$@"; }

[ "$(docker inspect --format '{{.Config.User}}' "$IMAGE")" = "65532" ] \
  || fail "image is not running as uid 65532"
[ "$(docker inspect --format '{{.Config.WorkingDir}}' "$IMAGE")" = "/app/backend" ] \
  || fail "working directory is not /app/backend"
docker inspect --format '{{json .Config.Cmd}}' "$IMAGE" | grep -q 'start.sh' \
  || fail "default command does not run start.sh"
docker inspect --format '{{range .Config.Env}}{{println .}}{{end}}' "$IMAGE" \
  | grep -qx 'USE_SLIM_DOCKER=true' || fail "slim runtime flag missing"
docker inspect --format '{{range .Config.Env}}{{println .}}{{end}}' "$IMAGE" \
  | grep -qx 'PORT=8080' || fail "port 8080 default missing"

# shellcheck disable=SC2016 # the snippet runs inside the container
run --user 65532 --entrypoint /bin/sh "$IMAGE" -ec '
  test -s /app/build/index.html
  test -x /app/backend/.venv/bin/python
  test -f /app/backend/start.sh
  test -w /app/backend/data
  test -w /app/backend/open_webui/static
  test -w "$HOME"
  for f in LICENSE LICENSE_HISTORY LICENSE_NOTICE CONTRIBUTOR_LICENSE_AGREEMENT; do
    test -s "/app/$f"
  done
  ! command -v node >/dev/null 2>&1
  ! command -v apk >/dev/null 2>&1
  ! command -v uv >/dev/null 2>&1
' || fail "layout, writable directories, licenses, or prod restraint"

run --user 65532 --entrypoint /app/backend/.venv/bin/python "$IMAGE" -c \
  'import open_webui, fastapi, uvicorn, pydantic, cryptography, xmlsec, lxml, psycopg, psycopg2, re2, numpy, PIL' \
  || fail "locked Python/native imports failed as nonroot"
run --user 65532 --entrypoint /app/backend/.venv/bin/python "$IMAGE" -c \
  'import sys; from importlib.metadata import version; from packaging.version import Version; assert sys.version_info[:2] == (3, 14), sys.version; assert Version(version("cryptography")) >= Version("50.0.0")' \
  || fail "Python 3.14 or the cryptography security floor is missing"

run --user 65532 --entrypoint /app/backend/.venv/bin/python "$IMAGE" -c \
  'import json,sys; assert json.load(open("/app/package.json"))["version"] == sys.argv[1]' "$VERSION" \
  || fail "packaged version does not match $VERSION"
run --user 65532 -e WEBUI_SECRET_KEY=test --entrypoint /app/backend/.venv/bin/python "$IMAGE" -c \
  'from pathlib import Path; from open_webui.env import WEBUI_BUILD_HASH; assert WEBUI_BUILD_HASH == Path("/app/.env").read_text().strip().split("=", 1)[1]; assert WEBUI_BUILD_HASH != "dev-build"' \
  || fail "runtime build hash was not loaded from /app/.env"
# shellcheck disable=SC2016 # the snippet runs inside the container
run --entrypoint /bin/sh "$IMAGE" -ec \
  'lock=$(find /app/build -name pyodide-lock.json -print -quit); test -n "$lock"; grep -q "https://cdn.jsdelivr.net/pyodide/" "$lock"' \
  || fail "slim Pyodide lock was not built with CDN URLs"

# Let upstream start.sh generate its secret in the writable data directory;
# this also exercises the nonroot runtime rather than a root-only smoke.
cid=$(docker run -d --rm --platform "$PLATFORM" -p 127.0.0.1::8080 \
  -e OFFLINE_MODE=true -e ENABLE_VERSION_UPDATE_CHECK=false \
  -e ENABLE_OLLAMA_API=false "$IMAGE")
# shellcheck disable=SC2064
trap "docker stop $cid >/dev/null 2>&1 || true" EXIT
port=$(docker port "$cid" 8080/tcp | head -1 | awk -F: '{print $NF}')
i=0
until body=$(curl -fsS "http://127.0.0.1:${port}/health" 2>/dev/null) \
  && echo "$body" | grep -q '"status"[[:space:]]*:[[:space:]]*true'; do
  i=$((i + 1))
  if [ "$i" -gt 120 ]; then
    docker logs "$cid" 2>&1 | tail -40
    fail "/health never became healthy"
  fi
  docker inspect "$cid" >/dev/null 2>&1 || { docker logs "$cid" 2>&1 | tail -40; fail "container exited during startup"; }
  sleep 1
done
docker exec "$cid" test -s /app/backend/data/.webui_secret_key \
  || fail "start.sh did not generate its secret key"
curl -fsS "http://127.0.0.1:${port}/" >/dev/null \
  || fail "frontend did not serve index.html"
curl -fsS "http://127.0.0.1:${port}/pyodide/pyodide-lock.json" \
  | grep -q 'https://cdn.jsdelivr.net/pyodide/' \
  || fail "slim Pyodide endpoint is missing or not using CDN URLs"
docker stop "$cid" >/dev/null
trap - EXIT

echo "All Open WebUI slim tests passed ($PLATFORM)!"
