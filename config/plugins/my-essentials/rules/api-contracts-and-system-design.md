---
trigger: always_on
description: Principal API contract governance (REST/OpenAPI/GraphQL/Webhooks), RFC 9457 errors, idempotency, caching invalidation, async queues, and ADR system design.
---

# API Contracts, Distributed Systems & Architecture Standard

Apply these architectural standards when designing APIs, webhooks, caching layers, background jobs, microservices, or Architecture Decision Records (ADRs).

## 1. API Contract Design & Versioning (`REST` / `OpenAPI` / `RPC`)
- **Resource & Verb Clarity:** Use plural nouns for REST collections (`/v1/orders`, `/v1/orders/{id}`), consistent casing (`camelCase` JSON or `snake_case` matching repo convention—never mixed), ISO-8601 UTC timestamps (`2026-11-30T03:00:00Z`), and explicit currency codes alongside integer minor-unit amounts (`amount_minor`, `currency: "IDR"`).
- **Standardized Error Envelope (RFC 9457 / Structured JSON):** Return a uniform machine- and human-readable error shape across all endpoints (`code`, `message`, `request_id`, optional `field_errors[]`) with accurate HTTP status codes (`400` malformed, `401` unauthenticated, `403` unauthorized, `404` missing, `409` state/uniqueness conflict, `422` domain validation, `429` rate-limited with `Retry-After`).
- **Idempotency & Safe Retries:** Require or support an `Idempotency-Key` header (persisted with request payload hash + response snapshot) on non-idempotent state-changing endpoints (`POST` payments, orders, transfers, provisioning) so client/network retries never duplicate side effects.
- **Scalable Pagination & Filtering:** Default to cursor-based pagination (`cursor`, `limit`, `next_cursor`, `has_more`) on growing datasets to avoid deep `OFFSET` scan degradation and duplicate/skipped items under concurrent inserts.
- **Backward-Compatible Evolution:** Prefer additive changes (new optional fields/endpoints); never rename, remove, or change the type/nullability of published response/request fields without a version bump or deprecation window.

## 2. Caching, Queues & Asynchronous Reliability
- **Intentional Caching Strategy:** Cache only measured bottlenecks or expensive upstream reads; always define explicit **TTL**, **cache key namespace + version** (`v1:tenant:{id}:profile`), **invalidation path on write**, and stampede protection (request coalescing / jittered TTL). Never cache cross-tenant responses under un-scoped keys.
- **Background Jobs & Event Queues:** Design all queue consumers and cron workers for **at-least-once delivery** (idempotent handlers!), bounded retry counts with exponential backoff, Dead-Letter Queues (DLQ) with alerting for poison messages, and transactional outbox / atomic state checks so DB writes and emitted events never drift out of sync.
- **Webhook Engineering (Inbound & Outbound):** Sign outbound webhooks with timestamped `HMAC-SHA256` + replay window (`<= 5 min`); verify inbound webhook signatures against the **raw unparsed request body**, acknowledge quickly (`2xx` after durable enqueue), and process heavy work asynchronously with event-ID deduplication.

## 3. Right-Sized System Design & ADRs
- **Modular Monolith First:** Default to a well-modularized monolith + managed relational DB (PostgreSQL/Supabase) unless independent team scaling, strict isolation, or heterogeneous compute empirically justifies distributed services.
- **ADR Discipline:** Document major architectural choices concisely: **Context & Constraints** → **Options Considered (2–3)** → **Decision** → **Consequences & Trade-Offs (Accepted Risks)**.
