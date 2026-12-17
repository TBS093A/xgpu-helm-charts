# xgpu-helm-charts

The Helm chart for the xgpu control plane: the backend, the frontend, and optionally PostgreSQL,
Redis, MinIO and the plugin services (infra, harness, artex). GPU nodes are not part of it. The
README documents the values and the things to know.

## Rules

1. **The apps own their configuration.** Every `XGPU_*` value comes from the backend's
   `application_v2/xgpu/config.py` and its README. Do not invent settings in the chart. When the
   backend adds a setting, add it to `backend.config` with the same default and document it in the
   README "Values" table.
2. **Secrets never get defaults.** Secret keys come from `secrets.values` or `existingSecret`. With
   `XGPU_ENV=production`, `SECRET_KEY`, `XGPU_DELEGATION_SECRET` and `XGPU_SECRET_ENCRYPTION_KEY`
   must be distinct and 32+ characters, checked at render time with `fail`. Never ship a secret
   value in `values.yaml`, and never print one in `NOTES.txt`.
3. **Secure pods by default.** Run as non-root with a read-only root filesystem where the image
   allows it, drop capabilities, and set resource requests and limits. Trivy config is a gate, and
   any exception must be justified in the PR.
4. **Every variant renders and validates.** CI renders four variants (default, exposed, external
   services, all plugins) and validates them with kubeconform. A new feature flag either fits one
   of them or gets a new variant in `ci/` and in the workflow.
5. **Image tags are owned by the release pipelines** of the apps (`images.*` is bumped by their
   `release.yml`). Do not edit them by hand in a feature PR.
6. **Stateful data survives upgrades.** Plugin inventory PVCs keep `helm.sh/resource-policy: keep`.
   Single-writer stores (SQLite) run with one replica and the `Recreate` strategy.

## Commands

```bash
helm lint . -f ci/test-values.yaml
helm template t . -f ci/test-values.yaml > /tmp/xgpu.yaml   # inspect what renders
helm template t . -f ci/test-values.yaml --set plugins.infra.enabled=true,plugins.harness.enabled=true,plugins.artex.enabled=true
docker run --rm -v /tmp:/out:ro ghcr.io/yannh/kubeconform:v0.6.7 -strict -summary /out/xgpu.yaml
helm test <release>                                          # in a cluster: templates/tests
```

## Workflow

- `ci-gate.py`, `build-pr-comment.py` and `ci-shared.py` come from
  [TBS093A/xgpu-ci](https://github.com/TBS093A/xgpu-ci), pinned in `.github/ci-shared.lock`.
  Never edit them here: the `shared-ci` check fails on that. Change them in xgpu-ci, then run
  `python3 ci-shared.py update <commit>`. This repository's rows of the PR comment table are in
  `.github/ci-gates.json`.
- Branch from `develop` (`feat/…`, `fix/…`, `chore/…`). PRs target `develop`, and commits follow
  Conventional Commits.
- `pre-merge` is the gate. It runs CI policy, gitleaks, helm lint with the template variants and
  kubeconform, and Trivy config.
- Bump `version` in `Chart.yaml` when the chart changes. `appVersion` follows the backend release.
- The PR description says what changed and why it was done this way. `/review` runs the
  `reviewer` subagent on the diff.
