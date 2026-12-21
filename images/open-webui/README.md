# Open WebUI slim — Wolfi image

`ghcr.io/tylerobara/containers/open-webui:<version>` is the **slim only**
Open WebUI image, built from the upstream `vX.Y.Z` source archive with
**melange + apko** on Wolfi. There is no Dockerfile and no grype ignore list.
The frontend is built with Node 22; the backend uses the upstream CPython 3.14
`requirements-slim.lock` wheel/hash set in a venv at `/app/backend/.venv`.
The build floors `cryptography` at 50.0.0 for published advisories.

Upstream's **Open WebUI License** applies, including its branding restrictions;
this is not an MIT-licensed repackaging. `LICENSE`, `LICENSE_HISTORY`,
`LICENSE_NOTICE`, and `CONTRIBUTOR_LICENSE_AGREEMENT` are preserved in `/app`,
along with the upstream branding assets.

## Run

```bash
docker run -d --name open-webui \
  -p 8080:8080 \
  -v open-webui-data:/app/backend/data \
  ghcr.io/tylerobara/containers/open-webui:0.14.3
```

The image runs as uid/gid **65532**, listens on **8080**, and serves `/health`.
`/app/backend/data`, `/app/backend/open_webui/static`, and the home directory
are writable by that user. The default secret-key file is
`/app/backend/data/.webui_secret_key`; set `WEBUI_SECRET_KEY` to provide one
explicitly. Mounted volumes must be writable by uid/gid 65532 (or use a
Kubernetes `fsGroup` with that value).

This image intentionally does not include the full AI/native dependency set,
Ollama, CUDA, Playwright, or a browser runtime.

## Verify and test

```bash
IMAGE=ghcr.io/tylerobara/containers/open-webui:0.14.3 \
VERSION=0.14.3 ./images/open-webui/test.sh

cosign verify \
  --certificate-identity-regexp '^https://github.com/tylerobara/containers/\.github/workflows/open-webui\.yml@' \
  --certificate-oidc-issuer-regexp '^https://token\.actions\.githubusercontent\.com$' \
  ghcr.io/tylerobara/containers/open-webui:0.14.3
```

CI builds both architectures, smoke-tests them, and runs grype. Cosign signs
only when the scan has **zero Low, Medium, High, or Critical findings**. The
daily wave rebuilds and re-signs after upstream or Wolfi feed fixes.

The update-versions bot tracks upstream `vX.Y.Z` tags and updates the archive
hash and tag commit together.
