# containers

CloudNativePG-compatible images built the Chainguard way — binaries compiled
from upstream source by [melange](https://github.com/chainguard-dev/melange),
images assembled by [apko](https://github.com/chainguard-dev/apko) on a Wolfi
base. **No Dockerfiles anywhere.**

| Image | Registry | Source |
|---|---|---|
| PostgreSQL 15–18 (PGDG source) | `ghcr.io/tylerobara/containers/cnpg-postgres` | [`images/cloudnative-pg/`](images/cloudnative-pg/) |
| Bitnami-compatible PostgreSQL 15–18 (PGDG source + pinned Bitnami scripts) | `ghcr.io/tylerobara/containers/bitnami-postgres` | [`images/bitnami-postgres/`](images/bitnami-postgres/) |
| CloudNativePG operator | `ghcr.io/tylerobara/containers/cloudnative-pg` | [`images/cloudnative-pg-operator/`](images/cloudnative-pg-operator/) |
| OpenBao | `ghcr.io/tylerobara/containers/openbao` | [`images/openbao/`](images/openbao/) |
| os-shell (bitnami os-shell counterpart) | `ghcr.io/tylerobara/containers/os-shell` | [`images/os-shell/`](images/os-shell/) |
| DokuWiki | `ghcr.io/tylerobara/containers/dokuwiki` | [`images/dokuwiki/`](images/dokuwiki/) |
| Grafana Image Renderer | `ghcr.io/tylerobara/containers/grafana-image-renderer` | [`images/grafana-image-renderer/`](images/grafana-image-renderer/) |
| Cilium (cilium, cilium-operator-generic, cilium-envoy) | `ghcr.io/tylerobara/containers/cilium` (+ `-operator-generic`, `-envoy`) | [`images/cilium/`](images/cilium/) |
| cert-manager (controller, cainjector, webhook) | `ghcr.io/tylerobara/containers/cert-manager-controller` (+ `-cainjector`, `-webhook`) | [`images/cert-manager/`](images/cert-manager/) |
| MetalLB (controller, speaker, frr-k8s) | `ghcr.io/tylerobara/containers/metallb-controller` (+ `-speaker`, `-frr-k8s`) | [`images/metallb/`](images/metallb/) |
| k8s-sidecar (Grafana dashboards sidecar) | `ghcr.io/tylerobara/containers/k8s-sidecar` | [`images/k8s-sidecar/`](images/k8s-sidecar/) |
| Homepage | `ghcr.io/tylerobara/containers/homepage` | [`images/homepage/`](images/homepage/) |
| Web-Check | `ghcr.io/tylerobara/containers/web-check` | [`images/web-check/`](images/web-check/) |
| Local Path Provisioner | `ghcr.io/tylerobara/containers/local-path-provisioner` | [`images/local-path-provisioner/`](images/local-path-provisioner/) |
| Metrics Server | `ghcr.io/tylerobara/containers/metrics-server` | [`images/metrics-server/`](images/metrics-server/) |
| Gatus | `ghcr.io/tylerobara/containers/gatus` | [`images/gatus/`](images/gatus/) |
| Kubernetes Reflector | `ghcr.io/tylerobara/containers/kubernetes-reflector` | [`images/kubernetes-reflector/`](images/kubernetes-reflector/) |
| Dozzle | `ghcr.io/tylerobara/containers/dozzle` | [`images/dozzle/`](images/dozzle/) |
| alpine-k8s (alpine/k8s counterpart) | `ghcr.io/tylerobara/containers/alpine-k8s` | [`images/alpine-k8s/`](images/alpine-k8s/) |
| FRRouting (BGP suite for Cilium/MetalLB) | `ghcr.io/tylerobara/containers/frr` | [`images/frr/`](images/frr/) |
| Traefik (reverse proxy / ingress) | `ghcr.io/tylerobara/containers/traefik` | [`images/traefik/`](images/traefik/) |
| Pocket ID (pocket-id, pocket-id-operator) | `ghcr.io/tylerobara/containers/pocket-id` (+ `-operator`) | [`images/pocket-id/`](images/pocket-id/) |
| Flux (helm, kustomize, notification, source controllers) | `ghcr.io/tylerobara/containers/helm-controller` (+ `kustomize-controller`, `notification-controller`, `source-controller`) | [`images/flux/`](images/flux/) |
| Valkey (Redis-compatible key-value store) | `ghcr.io/tylerobara/containers/valkey` | [`images/valkey/`](images/valkey/) |
| Valkey operator (ValkeyCluster/ValkeyNode) | `ghcr.io/tylerobara/containers/valkey-operator` | [`images/valkey-operator/`](images/valkey-operator/) |
| External Secrets Operator (controller/webhook/certcontroller) | `ghcr.io/tylerobara/containers/external-secrets` | [`images/external-secrets/`](images/external-secrets/) |
| Cloudflare Tunnel (cloudflared) | `ghcr.io/tylerobara/containers/cloudflared` | [`images/cloudflared/`](images/cloudflared/) |
| Keycloak (IAM/SSO) | `ghcr.io/tylerobara/containers/keycloak` | [`images/keycloak/`](images/keycloak/) |
| Apache Guacamole (guacd remote-desktop gateway) | `ghcr.io/tylerobara/containers/guacamole-server` | [`images/guacamole-server/`](images/guacamole-server/) |
| vLLM Semantic Router Dashboard | `ghcr.io/tylerobara/containers/vllm-sr-dashboard` | [`images/semantic-router/`](images/semantic-router/) |

Catalog + grype scan results: <https://tylerobara.github.io/containers/> — an
Astro site (`site/`) with a page per image (specs, tags, advisories, cosign
verify commands), a sha-pinned `ClusterImageCatalog` for CNPG, and the raw
build/scan data at `data/index.json`. See [`site/README.md`](site/README.md).

## CI

One workflow per image family — `alpine-k8s.yml`, `bitnami-postgres.yml`, `cert-manager.yml`, `cilium.yml`, `cloudflared.yml`, `cloudnative-pg-operator.yml`, `dokuwiki.yml`, `dozzle.yml`, `external-secrets.yml`, `frr.yml`, `gatus.yml`, `grafana-image-renderer.yml`, `guacamole-server.yml`, `homepage.yml`, `k8s-sidecar.yml`, `keycloak.yml`, `kubernetes-reflector.yml`, `local-path-provisioner.yml`, `metallb.yml`, `metrics-server.yml`, `openbao.yml`, `os-shell.yml`, `pocket-id.yml`, `postgres.yml`, `traefik.yml`, `flux.yml`, `valkey.yml`, `valkey-operator.yml`, `vllm-sr-dashboard.yml`, `web-check.yml` — so a change to one image can never rebuild or cancel another.
Routing is the native `on.push.paths` filter: a bump PR/push rebuilds **only
the image whose directory moved**; each workflow's daily schedule rebuilds just
its own image (fresh Wolfi CVE patches), staggered 06:00/06:05/06:10/06:15/06:20/06:25/06:30/06:35/06:40/06:45/06:50/06:55/07:00/07:05/07:10/07:15/07:20/07:25/07:35/07:40/07:45/07:50/07:55/08:00/08:05/08:30 UTC.

Postgres additionally keeps a `detect-changes` job that turns the diff into its
per-major matrix. Publish → smoke test → grype → cosign keyless sign **only
when the scan has 0 findings Low or above**. The cosign cert identity is each
workflow's own filename (see the verify commands on the Pages catalog). PRs run
the whole pipeline except publish/sign/pages (build, lock guard, local
assemble, smoke test, scan) — see `lint.yml` and `update-versions.yml`
alongside these. Every image workflow's `pages` job calls the reusable
`site.yml`, which merges the run's fresh entries into `data/index.json`,
rebuilds the site and publishes gh-pages; `site.yml` also runs on its own for
`site/**` / `catalog.json` changes (rebuild from the live index, no image
build).

## Version updates

The **update-versions** workflow checks upstream daily (PGDG ftp for each
tracked `postgresql-<major>`, GitHub releases for the operator, openbao,
homepage, dokuwiki, grafana-image-renderer, cilium, cert-manager, frr-k8s,
k8s-sidecar, local-path-provisioner, metrics-server, gatus, dozzle, kubernetes-reflector,
alpine-k8s (whose row bumps the image VERSION on new kubectl patches),
alpine-k8s helm (the helm binary the alpine-k8s image builds from source,
3.x line only — releases/latest is helm 4, so the row filters the tag list),
frr, traefik, pocket-id, pocket-id-operator, valkey, web-check (GitHub tags,
not releases — its releases/latest lags the tag list, so the row takes the
highest semver-shaped tag), external-secrets
(the operator repo's releases/latest returns the CHART tag `helm-chart-X.Y.Z`,
so that row filters the tag list for plain `vX.Y.Z` tags, traefik-style),
keycloak (plain-semver tags with NO v prefix, e.g. 26.8.1 — the row filters
the tag list for that shape and bumps the sha256-pinned release DIST asset
`keycloak-<ver>.tar.gz` (releases/download/…), the artifact upstream's own
container builds from, rather than a source archive),
and cloudflared (date-style `YYYY.M.N` tags with no v prefix,
e.g. 2026.10.5 — the row still filters the tag list with a strict date-shape
grep so non-version tags can never hijack the bump),
and guacamole-server (GitHub TAGS, not releases — upstream publishes no GitHub
releases at all, so the row takes the highest strict `X.Y.Z` tag, which drops
the `1.6.0-RC*` candidates) — cilium-envoy follows the pin in
cilium's own `images/cilium/Dockerfile`, cert-manager's three configs share
one tarball so they bump together in a single PR, and so do metallb's
controller + speaker (frr-k8s is its own upstream repo with its own version
line)) and opens a PR bumping `version` + `vars.sha256` in the melange
config. Review the PR, then:

1. *(optional pre-merge check)* Run **that image's workflow** (`postgres.yml`
   / `cloudnative-pg-operator.yml` / `openbao.yml` / `dokuwiki.yml` /
   `grafana-image-renderer.yml` / `cilium.yml` / `cert-manager.yml` /
   `metallb.yml` / `k8s-sidecar.yml` / `local-path-provisioner.yml` /
   `metrics-server.yml` /
   `gatus.yml` / `homepage.yml` / `dozzle.yml` / `kubernetes-reflector.yml` /
   `alpine-k8s.yml` / `frr.yml` / `traefik.yml` / `pocket-id.yml` /
   `valkey.yml` / `external-secrets.yml` / `cloudflared.yml` /
   `guacamole-server.yml`) manually
   with `ref = <bump branch>` and **validate_only** checked — builds + scans
   the branch without publishing anything. (Needed because
   GITHUB_TOKEN-authored PRs don't run checks automatically; a GitHub App
   fixes that if it gets annoying.)
2. Merge. The push to main rebuilds and republishes just that image, rescans,
   resigns if clean, and updates the catalog entry in place.

Manual bumps work the same way — just edit `version` + `vars.sha256` yourself.

## Adding an image

Add the image to [`catalog.json`](catalog.json) (name, category, apko file,
summary) so it gets a page on the site, then drop a directory at `images/<name>/` with `melange/*.yaml`, `apko/*.yaml` and
`test.sh`, and clone `.github/workflows/openbao.yml` — the thinnest complete
example (keygen → melange per-arch → apko lock guard + publish → test → grype
→ cosign → Pages merge) — adjusting the trigger paths, artifact names, package
and image name (matrix legs run native per-arch runners; keep the
`epoch: 100` + version-guard convention so a Wolfi same-version package can
never win resolution). Postgres majors are detected from the melange config
filenames — adding `postgresql-19.yaml` alone slots it into every matrix.
An image with nothing to compile from source (like `os-shell`, pure Wolfi
packages) skips melange/keygen entirely: clone `os-shell.yml` instead — one
apko build job, version from `VERSION`, tag = image version.
