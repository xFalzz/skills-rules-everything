---
trigger: always_on
description: Application security, STRIDE threat modeling, OAuth2/session safety, Supabase/PostgreSQL RLS pitfalls, OWASP defense, and UU PDP / GDPR privacy compliance.
---

# Security, Privacy & Zero-Trust Architecture Standard

Enforce these defensive security controls across all applications, APIs, databases, scripts, and AI integrations.

## 1. Identity, Sessions & Authorization (Zero-Trust)
- **Server-Enforced Authorization:** Derive user/tenant identity strictly from verified server-side tokens/sessions—never trust `userId`, `orgId`, `role`, or `price` sent from client payloads. Verify object-level ownership on every read, update, and delete (prevent IDOR / BOLA).
- **Session & Token Hardening:** Set cookies with `HttpOnly`, `Secure`, `SameSite=Lax` (or `Strict`), and scoped paths; use PKCE on OAuth2 flows; keep access tokens short-lived; hash passwords with `Argon2id` (preferred) or `bcrypt` (`cost >= 12`); compare secrets/HMACs with constant-time functions (`crypto.timingSafeEqual` / `hmac.compare_digest`).
- **Supabase & PostgreSQL RLS Mastery:**
  - Enable RLS (`ALTER TABLE ... ENABLE ROW LEVEL SECURITY`) on **every** schema exposed via PostgREST/Data API.
  - Define explicit `USING` (row visibility for `SELECT`/`UPDATE`/`DELETE`) **and** `WITH CHECK` (row validity for `INSERT`/`UPDATE`) clauses.
  - **Index columns referenced in RLS policies** (e.g., `user_id`, `org_id`) and wrap `(select auth.uid())` in a scalar subquery so PostgreSQL caches it per statement instead of re-evaluating per row.
  - On `SECURITY DEFINER` functions, always pin `SET search_path = public, pg_temp` to prevent schema-hijacking privilege escalation. Never ship `SUPABASE_SERVICE_ROLE_KEY` to client bundles.

## 2. OWASP Injection, SSRF, XSS & Upload Defense
- **Parameterized Execution Only:** Use parameterized SQL/ORM queries, `execFile`/argument arrays (never shell string interpolation) for child processes, and safe framework auto-escaping (sanitize untrusted HTML/Markdown strictly with DOMPurify + safe URL scheme allowlist `http:`/`https:`/`mailto:`, blocking `javascript:`/`data:`).
- **SSRF & Redirect Protection:** Validate user-supplied URLs against protocol/host allowlists and block private/loopback/cloud-metadata IP ranges (`127.0.0.0/8`, `10.0.0.0/8`, `169.254.169.254`, `::1`); validate `returnTo`/`redirect` targets as relative internal paths to prevent open redirects.
- **Safe File Uploads:** Enforce max byte size, verify actual file magic bytes (not just filename extension or client `Content-Type`), generate random UUID storage keys (never raw user filenames—prevents path traversal), and serve user uploads from isolated storage domains with `Content-Disposition: attachment` where appropriate.
- **HTTP Defense Headers & Abuse Controls:** Configure strict CORS allowlists, `Content-Security-Policy`, `X-Content-Type-Options: nosniff`, `Referrer-Policy: strict-origin-when-cross-origin`, HSTS, CSRF protection on cookie mutations, and rate limiting on login, OTP, password-reset, search, and AI endpoints.

## 3. Secrets Hygiene & Data Privacy (UU PDP Indonesia & GDPR)
- **Zero Secrets in VCS or Logs:** Protect `.env*`, `.pem`, and credential JSONs in `.gitignore`; maintain a clean `.env.example`; scrub `Authorization`, cookies, API keys, passwords, NIK, phone numbers, and emails from logs and error trackers.
- **Privacy by Design (UU No. 27/2022 PDP & GDPR):** Practice data minimization (collect only required fields), purpose limitation, explicit consent/retention clarity, encryption in transit (TLS 1.2+) and at rest for sensitive PII, audit trails for privileged admin actions, and clean account/data deletion workflows.
