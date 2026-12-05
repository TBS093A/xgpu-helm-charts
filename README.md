# xgpu Helm chart

Deploys the xgpu control plane: the FastAPI backend (`render-app-backend`, `application_v2`), the
web frontend (`render-app-frontend`) and, optionally, PostgreSQL, Redis and MinIO in the cluster.
GPU nodes are not part of the chart: each node runs the xgpu agent (`render-app-scripts`) and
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
| `backend.config` | see values.yaml | Non-secret settings (`XGPU_*`), see `application_v2/xgpu/config.py` |
| `secrets.values` / `secrets.existingSecret` | | `SECRET_KEY`, super admin, `POSTGRESQL_PASSWORD`, `MINIO_ADMIN_SECRET_KEY`; or an existing Secret with these keys |
| `postgresql.enabled`, `redis.enabled`, `minio.enabled` | true | In-cluster dependencies (official images, one StatefulSet each). Disable and fill `external.*` for managed services |
| `ingress.backend/frontend/minio` | disabled | One Ingress per component |
| `serviceMonitor.enabled` | false | Scrape `/metrics` with the Prometheus Operator |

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

## CI

`.github/workflows/chart.yml` runs `helm lint` and validates three rendered variants (default,
exposed, external services) with kubeconform.
