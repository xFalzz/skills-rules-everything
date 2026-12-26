---
trigger: always_on
description: Staff-level full-stack engineering standards for domain modularity, TypeScript/React/Next.js, Python/backend services, database concurrency, and Clean Code.
---

# Full-Stack Software Engineering & Architecture Playbook

Apply these production engineering standards across frontend, backend, database, and repository maintenance tasks.

## 1. Domain Modularity & Clean Code Boundaries
- **Feature/Domain Slices Over Layer Dumps:** Organize code by cohesive domain modules (`features/billing/`, `modules/orders/`) rather than giant catch-all `utils.ts` or `helpers.py` files.
- **Unidirectional Dependencies:** Keep core domain/business logic pure and independent of HTTP frameworks, UI components, or raw ORM transport details so business rules remain trivial to unit-test.
- **Explicit Error Taxonomy:** Distinguish **Validation Errors** (`400`/`422`), **Auth/Permission Errors** (`401`/`403`), **Not Found / Conflict** (`404`/`409`), and **Transient Infrastructure Failures** (`502`/`503`/`504`)—never collapse everything into generic `500` or `return null`.
- **Complexity Budgets:** Keep functions focused on a single level of abstraction; prefer early returns/guard clauses over deep `if/else` nesting (`<= 3` levels); extract named constants for magic numbers, timeouts, and limits.

## 2. TypeScript, React & Next.js Production Standards
- **Strict Type Discipline:** Use discriminated unions for state machines (`status: 'idle' | 'loading' | 'success' | 'error'`), `unknown` + runtime schema parsing (Zod/Valibot) at every I/O boundary (env vars, API payloads, `localStorage`, URL params), and `satisfies` to preserve literal inference without widening.
- **React Rendering & State Hygiene:**
  - Compute derived values during render—never sync derived state inside `useEffect`.
  - Keep `"use client"` boundaries as low down the component tree as possible in Next.js App Router.
  - Eliminate sequential network waterfalls using `Promise.all`, parallel route data loading, or `<Suspense>` streaming.
  - Clean up every `AbortController`, event listener, WebSocket, and timer in effect teardown.

## 3. Backend Services (Node/TypeScript & Python/FastAPI)
- **Resilient Outbound I/O:** Enforce explicit connection and read timeouts on **every** external HTTP, RPC, cache, and DB call; apply bounded retries with exponential backoff + jitter **only** to idempotent or safely keyed operations.
- **Modern Python Rigor:** Enforce full type annotations, Pydantic v2 models, `pathlib.Path`, async non-blocking I/O inside `async def` routes (never call blocking `requests`/`time.sleep` inside an async event loop), and context managers (`with` / `async with`) for all resources.
- **Pagination & Bulk Safety:** Bound all list queries with `limit` caps (e.g., default `20–50`, max `100`), avoid N+1 query loops (use joins/`WHERE IN`/dataloaders), and chunk large batch writes.

## 4. Database Integrity, Concurrency & Migrations
- **Enforce Invariants in the Database:** Back application checks with DB constraints (`PRIMARY KEY`, `FOREIGN KEY`, `UNIQUE`, `NOT NULL`, `CHECK` constraints) and store money as exact integers (minor units) or `NUMERIC`—never `FLOAT`! Store all timestamps in UTC (`timestamptz`).
- **Concurrency & Race Safety:** Prevent lost updates and double-spends using atomic SQL updates (`SET balance = balance - $1 WHERE balance >= $1`), `INSERT ... ON CONFLICT`, `SELECT ... FOR UPDATE`, or versioned optimistic locking—never naive read-modify-write in application memory.
- **Expand-and-Contract Migrations:** For live production tables, evolve schemas safely in phases (add nullable/defaulted column → dual-write/backfill → switch reads → drop legacy column in a later release) rather than destructive lock-heavy rewrites.
