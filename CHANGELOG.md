# Changelog

All notable changes to this project are documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

### Security
- **security:** add SECURITY.md, CODEOWNERS, Dependabot, and SLSA/Cosign release attestations (#34)

## [v0.4.6] - 2026-12-30

### Other
- **license:** relicense to GNU AGPL-3.0 (#33)

## [v0.4.5] - 2026-12-30

### Other
- **charts:** pin unified blessed release stack 0.4.5 (backend 0.96.0, frontend 0.52.0, harness 0.8.1, artex 0.9.0) (#32)

## [v0.4.4] - 2026-12-30

### Other
- **charts:** bump chart to 0.4.4 (frontend 0.51.0, harness/artex 0.8.0 + persistence & coreApi) (#31)

## [v0.4.3] - 2026-12-30

### Other
- **charts:** bump chart 0.4.3 (backend 0.95.0, frontend 0.50.0, agent 0.19.1, infra 0.14.0, harness 0.6.0, artex 0.6.0) (#30)

## [v0.4.2] - 2026-12-29

### Other
- **charts:** bump chart 0.4.2 (backend 0.93.0, frontend 0.48.0, agent 0.19.0 + auto-cleanup env) (#29)

## [v0.4.1] - 2026-12-29

### Other
- **charts:** bump chart 0.4.1 (backend 0.92.0, frontend 0.47.0, agent 0.18.0) (#28)

## [v0.4.0] - 2026-12-29

### Added
- **charts:** add NVIDIA GPU Operator worker templates (Deployment/DaemonSet) and KEDA queue-driven autoscaling (#27)

## [v0.3.12] - 2026-12-29

### Other
- **charts:** bump chart 0.3.12 (backend 0.91.0, frontend 0.46.0) (#26)

## [v0.3.11] - 2026-12-29

### Other
- **charts:** bump chart 0.3.11 (backend 0.90.2, frontend 0.45.0) (#25)

## [v0.3.10] - 2026-12-29

### Other
- **charts:** bump chart 0.3.10 (backend 0.90.1, frontend 0.45.0) (#24)

## [v0.3.9] - 2026-12-29

### Other
- **charts:** bump chart 0.3.9 (backend 0.89.3, frontend 0.44.0) (#23)

## [v0.3.8] - 2026-12-29

### Other
- **release:** bump backend 0.89.1 (chart 0.3.8) (#22)

## [v0.3.7] - 2026-12-29

### Other
- **release:** bump backend 0.89.0 and frontend 0.43.0 (chart 0.3.7) (#21)

## [v0.3.6] - 2026-12-29

### Other
- **release:** bump backend 0.88.0 and frontend 0.42.0 (chart 0.3.6) (#20)

## [v0.3.5] - 2026-12-29

### Other
- **helm:** bump backend to 0.87.0 and frontend to 0.41.0 (#19)

## [v0.3.4] - 2026-12-29

### Other
- **helm:** bump backend to 0.86.2 (#18)

## [v0.3.3] - 2026-12-29

### Other
- **helm:** bump release tags (backend 0.86.0, frontend 0.40.0) (#17)

## [v0.3.2] - 2026-12-29

### Other
- **helm:** bump backend to 0.84.0 and frontend to 0.38.0 (#16)

## [v0.3.1] - 2026-12-17

### Other
- **helm:** align default release tags and GHCR workload image refs (#15)

## [v0.3.0] - 2026-12-17

### Added
- **gitops:** add ArgoCD Application manifest and document XGPU_PROMETHEUS_URL (#14)

## [v0.2.2] - 2026-12-17

### Other
- **helm:** pin latest verified release tags (backend 0.59.0, frontend 0.23.2, plugins 0.12.3/0.5.1) (#13)

## [v0.2.1] - 2026-12-17

### Other
- Merge pull request #11 from TBS093A/chore/ai-workflow
- **ci:** take the gate scripts from TBS093A/xgpu-ci (d0849f63) (#12)
- **ai:** let the reviewer navigate with rag-local
- **ai:** CLAUDE.md and reviewer subagent

## [v0.2.0] - 2026-12-14

### Added
- **chart:** run the infra, harness and artex plugin services

### Other
- Merge pull request #10 from TBS093A/feat/plugin-services

## [v0.1.4] - 2026-12-11

### Fixed
- **chart:** backend 0.46.0, separate delegation/vault keys, production env and new settings

### Other
- Merge pull request #9 from TBS093A/fix/backend-bump-and-security-values

## [v0.1.3] - 2026-12-11

### Other
- **pre-merge:** upload merged gate-results.json artifact for async agent callbacks (#8)
