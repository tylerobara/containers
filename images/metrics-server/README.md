# metrics-server

[metrics-server](https://github.com/kubernetes-sigs/metrics-server) built from
the sha256-pinned release tarball by **melange** and assembled by **apko** on
Wolfi.

| Image | Upstream | Built | Contents |
|---|---|---|---|
| `ghcr.io/tylerobara/containers/metrics-server` | `registry.k8s.io/metrics-server/metrics-server` | melange from source | `/usr/bin/metrics-server` |

## Usage

Helm chart:

```
helm upgrade --install metrics-server metrics-server/metrics-server -n kube-system \
  --set image.repository=ghcr.io/tylerobara/containers/metrics-server \
  --set image.tag=0.9.1
```

With the upstream `components.yaml`, replace only `image:`. Tags are `0.9.1`,
`0.9` and `latest`, without upstream's `v` prefix. Pin by digest in production
and verify the signature:

```
cosign verify \
  --certificate-oidc-issuer https://token.actions.githubusercontent.com \
  --certificate-identity-regexp '^https://github\.com/tylerobara/containers/\.github/workflows/metrics-server\.yml@refs/heads/main$' \
  ghcr.io/tylerobara/containers/metrics-server:0.9.1
```

Images are signed only when the grype scan reports zero Low+ findings.

## Why it is built with Go 1.26

Built with Go 1.27, whose `encoding/json` uses the v2 implementation,
metrics-server 0.9.1 serves an `/openapi/v2` document containing raw Go struct
fields. The JSON still returns 200, but the API server cannot convert it to
protobuf and answers those requests with 503. Argo CD 3.6 only asks for
protobuf, so cluster cache sync fails and applications show `Unknown`.

The melange build pins `go-1.26` and fails if the metrics API definitions do not
convert to protobuf.

After replacing a broken image, check a cluster with:

```
kubectl get --raw /openapi/v2 >/dev/null && echo json ok
kubectl api-resources >/dev/null && kubectl top nodes
curl -sf -o /dev/null -w '%{http_code}\n' \
  -H 'Accept: application/com.github.proto-openapi.spec.v2@v1.0+protobuf' \
  http://127.0.0.1:8001/openapi/v2   # with `kubectl proxy` running; expect 200
```

## Differences from upstream

- Binary path is `/usr/bin/metrics-server` (upstream: `/metrics-server`). A
  manifest that overrides `command:` needs the new path.
- Image user is 65532 (upstream: 65534). The chart and manifests set
  `runAsUser: 1000` anyway.
- `golang.org/x/net`, gRPC and OpenTelemetry are raised above upstream's pins to
  clear advisories (`vars.*_version` in the melange config).

## Updating

`version` + `vars.sha256` in `melange/metrics-server.yaml`; the update-versions
bot opens bump PRs. Validate one by running `metrics-server.yml` with
`ref = <bump branch>` and **validate_only** checked.
