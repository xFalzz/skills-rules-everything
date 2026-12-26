---
trigger: model_decision
description: Production DevOps, hardened Docker/CI-CD, structured observability (logs/metrics/traces), zero-downtime deployment, backups, and incident response runbooks.
---

# DevOps, SRE, Observability & Incident Response Standard

Apply these operational reliability standards when configuring containers, CI/CD pipelines, cloud deployments, monitoring, or troubleshooting production incidents.

## 1. Hardened Containers, CI/CD & Configuration
- **Production Docker Hygiene:** Use pinned minimal base images (e.g., `node:22-slim`, `python:3.12-slim`, distroless/alpine where compatible), multi-stage builds separating build toolchains from runtime artifacts, clean `.dockerignore` (exclude `.git`, `.env*`, `node_modules`), deterministic lockfile installs (`npm ci` / `pnpm install --frozen-lockfile` / `uv sync --frozen`), non-root `USER`, and proper PID 1 signal handling (`SIGTERM` graceful shutdown).
- **Fast, Gated CI/CD Pipelines:** Run `lint` + `typecheck` + `unit/integration tests` + `build` + secret/dependency checks on every PR; pin third-party GitHub Actions to trusted versions/SHAs; use least-privilege `permissions: contents: read`; never print secret env vars in workflow logs.
- **12-Factor Config Validation:** Validate all required environment variables against a strict startup schema (fail fast at boot with a clear missing-key message rather than crashing mid-request in production).

## 2. Structured Observability (`Logs`, `Metrics`, `Traces`)
- **Actionable Structured Logging:** Emit JSON logs in production containing `timestamp`, `level`, `service`, `request_id`/`trace_id`, `operation`, `duration_ms`, and `error` details—never unstructured `console.log("here")` debugging or PII/credential leaks.
- **Golden Signals (RED / USE):** Instrument **Rate** (requests/sec), **Errors** (`5xx` & domain failure rate), and **Duration** (`p50`, `p95`, `p99` latency) on services, plus **Utilization / Saturation / Errors** on DB connections, queues, CPU, and memory.
- **Meaningful Health Endpoints:** Separate **Liveness** (`/healthz` — process alive, cheap, no upstream cascading checks) from **Readiness** (`/readyz` — ready to serve traffic, critical local dependencies initialized).

## 3. Safe Deployments, Backups & Incident Response
- **Zero-Downtime & Reversible Rollouts:** Ensure app and DB changes remain backward-compatible with the currently running N-1 version during rolling deploys; gate risky features behind server-controlled feature flags for instant kill-switch rollback without redeploying.
- **Backup & Recovery Discipline:** Never treat untested backups as backups—ensure automated point-in-time recovery (PITR) / off-site encrypted snapshots and documented restore verification steps for stateful databases.
- **Incident Triage & Blameless Postmortems:**
  1. **Mitigate Customer Impact First:** Roll back bad deploy, toggle feature flag, scale capacity, or rate-limit abusive traffic **before** deep code refactoring.
  2. **Preserve Forensic Evidence:** Capture timestamps, error rates, failing commit/config diff, and affected scope before restarting/wiping ephemeral state when safe.
  3. **Postmortem Structure:** Executive Summary & Impact → UTC/WIB Timeline → Root Cause & Contributing Factors (5 Whys) → What Went Well / Poorly → Concrete Prevention Action Items (with Owner & Due Date).
