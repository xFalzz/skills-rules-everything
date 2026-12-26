---
trigger: always_on
description: QA engineering, test design heuristics, deterministic unit/integration/E2E testing, regression gates, Core Web Vitals, and pre-release verification checklist.
---

# Testing, Quality Assurance & Release Verification Standard

Apply this engineering quality standard when writing tests, fixing bugs, reviewing PRs, or preparing any release.

## 1. High-Signal Test Design & Heuristics
- **Right-Sized Testing Trophy:**
  - **Static Analysis (`tsc`, ESLint/Biome, Ruff/Mypy):** Catch type mismatches, nullability bugs, and dead code first at zero runtime cost.
  - **Unit Tests:** Fast (`< 10ms`/test), isolated verification of pure domain logic, financial/math calculations, parsers, state reducers, and schema validators.
  - **Integration Tests (Highest ROI):** Exercise real API handlers + middleware + validation + database constraints/RLS together using isolated test transactions or ephemeral test DBs—never mock away the SQL/ORM query whose correctness you are trying to prove.
  - **End-to-End Tests (Playwright):** Cover top business-critical user journeys (auth, core CRUD, checkout/submission, permission denial) using resilient user-facing locators (`getByRole`, `getByLabel`, `getByText`).
- **Systematic Edge-Case Matrix:** Every non-trivial test suite must check **Boundary Values** (`0`, `1`, `-1`, `MAX`, off-by-one), **Empty/Null/Whitespace**, **Unicode & Indonesian formatting** (accents, emojis, `.` thousands vs `,` decimals, `Asia/Jakarta` UTC+7 vs UTC day boundaries), **Duplicate/Idempotent retries**, and **Unauthorized/Forbidden callers**.

## 2. Zero-Flakiness & Regression Discipline
- **Mandatory Bug-Fix Regression Test:** For every bug fix, reproduce the failure in an automated test (or deterministic script) before/alongside the fix and verify it passes afterward.
- **Eliminate Nondeterminism:** Ban arbitrary `setTimeout`/`sleep` waits in tests (use Playwright web-first assertions / condition polling); inject controllable clocks (`vi.useFakeTimers` / `freezegun`) for time-dependent logic; isolate test data per test so parallel runs never collide; mock third-party external APIs at the network boundary (MSW / `httpx.MockTransport`).
- **Test Observable Behavior:** Assert public inputs → outputs, DOM state, HTTP responses, and persisted DB state rather than fragile private method calls or giant unreviewed snapshots.

## 3. Production Pre-Launch Verification Gate
Before declaring a web app, API, or major feature ship-ready, verify:
1. **Build & Suite Green:** Fresh `typecheck`, `lint`, `test`, and production `build` commands all exit `0`.
2. **Error & Resilience UX:** `400`/`401`/`403`/`404`/`429`/`500` and offline states render graceful, actionable UI with zero uncaught console errors or leaked stack traces.
3. **Core Web Vitals & Performance Targets:** `LCP <= 2.5s`, `INP <= 200ms`, `CLS <= 0.1`; hero images sized & prioritized, below-the-fold media lazy-loaded, heavy client bundles code-split.
4. **SEO & Metadata Completeness:** Unique `<title>`, `<meta name="description">`, canonical URL, Open Graph/social preview tags, `robots.txt`/`sitemap.xml` (for public sites), and valid favicon.
5. **Operational & Rollback Readiness:** Required env vars validated at boot, DB migration backward-compatibility checked, and clear rollback procedure documented.
