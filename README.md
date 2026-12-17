# xgpu Helm chart

Deploys the xgpu control plane: the FastAPI backend (`xgpu-backend`, `application_v2`), the
web frontend (`xgpu-frontend`) and, optionally, PostgreSQL, Redis and MinIO in the cluster.
GPU nodes are not part of the chart: each node runs the xgpu agent (`xgpu-agent`) and
connects to the backend over HTTPS, so nodes can sit behind NAT.

```
                 Ingress (api.*)            Ingress (xgpu.*)          Ingress (storage.*)
                       |                          |                           |
 agents, browsers -> backend (Deployment) <- /api/ proxy - frontend      MinIO (presigned URLs)
                       |        \______________________________________________/
                 PostgreSQL     Redis (event bus)
```

## Install

```bash
helm install xgpu . \
  --set secrets.values.SECRET_KEY=$(openssl rand -hex 32) \
  --set secrets.values.XGPU_DELEGATION_SECRET=$(openssl rand -hex 32) \
  --set secrets.values.XGPU_SECRET_ENCRYPTION_KEY=$(openssl rand -hex 32) \
  --set secrets.values.POSTGRESQL_PASSWORD=$(openssl rand -hex 16) \
  --set secrets.values.MINIO_ADMIN_SECRET_KEY=$(openssl rand -hex 16) \
  --set secrets.values.XGPU_SUPER_ADMIN_USERNAME=admin \
  --set secrets.values.XGPU_SUPER_ADMIN_PASSWORD='change-me' \
  --set secrets.values.XGPU_SUPER_ADMIN_EMAIL=admin@example.com
helm test xgpu
```

Locally, without an Ingress: `kubectl port-forward svc/xgpu-backend 9090:80`, then
http://localhost:9090/docs.

## Values

| Key | Default | Meaning |
|---|---|---|
| `images.backend`, `images.frontend` | ghcr.io/tbs093a/... | Bumped by the release pipelines of both apps |
| `backend.replicaCount` | 2 | Safe to scale: migrations and scheduler passes are serialised with PostgreSQL advisory locks |
| `backend.config` | see values.yaml | Non-secret settings (`XGPU_*`), see `application_v2/xgpu/config.py`: `XGPU_ENV` (production), telemetry (`XGPU_TELEMETRY_BACKEND`, `XGPU_LOKI_URL`, `XGPU_TEMPO_URL`), image admission (`XGPU_IMAGE_ADMISSION`), workload images |
| `secrets.values` / `secrets.existingSecret` | | `SECRET_KEY`, `XGPU_DELEGATION_SECRET`, `XGPU_SECRET_ENCRYPTION_KEY`, super admin, `POSTGRESQL_PASSWORD`, `MINIO_ADMIN_SECRET_KEY`; or an existing Secret with these keys. With `XGPU_ENV=production` the three keys must be distinct and 32+ characters (checked at render time and by the backend at start) |
| `postgresql.enabled`, `redis.enabled`, `minio.enabled` | true | In-cluster dependencies (official images, one StatefulSet each). Disable and fill `external.*` for managed services |
| `ingress.backend/frontend/minio` | disabled | One Ingress per component |
| `serviceMonitor.enabled` | false | Scrape `/metrics` with the Prometheus Operator |
| `plugins.infra/harness/artex.enabled` | false | Out-of-process plugin services, one Deployment + Service each (see below) |

## Things to know

- **Storage must be reachable from outside.** The backend only hands out presigned URLs, and the
  URL host is the MinIO endpoint. With the in-cluster MinIO enable `ingress.minio` (the backend
  then signs for that host); with an external S3/MinIO set `external.minio.endpoint` to its public
  address.
- **Migrations** run at backend startup (`XGPU_AUTO_MIGRATE`). Replicas take turns through an
  advisory lock, so no Helm hook is needed.
- **Frontend API calls** go to `/api/` on the frontend host, proxied by its nginx to the backend
  Service (`XGPU_BACKEND_UPSTREAM`), so the static build does not embed an API URL.
- **Secrets** created by the chart come from values; in production prefer `existingSecret` with
  sealed-secrets or external-secrets.

## Plugins

`plugins.<key>.enabled=true` runs the plugin's image (`ghcr.io/tbs093a/xgpu-plugin-<key>`) next to
the backend, with the backend's `XGPU_ENV` and `XGPU_DELEGATION_SECRET`. The chart only runs the
service: install it in xgpu afterwards (Plugins -> Install) with the URL the release notes print,
`http://<release>-xgpu-plugin-<key>`.

- `infra`: `coreApi: true` points `XGPU_CORE_URL` at the backend Service; set
  `secrets.values.XGPU_PLUGIN_INFRA_CORE_TOKEN` to a project service-account token with
  `servers:write` and `infra:import`. Its inventory lives on a PVC kept on uninstall
  (`helm.sh/resource-policy: keep`); one replica, replaced with `Recreate` (SQLite, one writer).
- `artex`: needs `secrets.values.XGPU_ARTEX_EMITTER_SECRET` (`openssl rand -hex 32`).
- `secretEnv` maps more variables to keys of the chart's Secret (checked at render time), `env`
  adds plain ones.

## GitOps (ArgoCD)

`argocd/application.yaml` provides a ready-to-apply ArgoCD `Application` tracking this repository
(`targetRevision: main`) with `prune: true`, `selfHeal: true`, and `secrets.existingSecret: xgpu-secrets`
so credentials never enter Git. Release pipelines in `xgpu-backend`, `xgpu-frontend`, and the plugin
repos automatically open tag-bump PRs here when `HELM_CHARTS_TOKEN` (PAT with `contents:write` +
`pull_requests:write` on `TBS093A/xgpu-helm-charts`) is configured as a repository/org secret.

```bash
kubectl apply -f argocd/application.yaml
```

## CI

`.github/workflows/pre-merge.yml` runs `helm lint` and validates four rendered variants (default,
exposed, external services, all plugins) with kubeconform.
