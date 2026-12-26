---
trigger: always_on
description: Enterprise blueprint for authoring, auditing, and synchronizing AGENTS.md, GEMINI.md, CLAUDE.md, and workspace rules across multi-agent repositories.
---

# Repository AI Instruction Standard (`AGENTS.md`, `GEMINI.md`, `CLAUDE.md`)

Apply this governance standard whenever creating, auditing, refactoring, or syncing project-level agent instruction files (`AGENTS.md`, `GEMINI.md`, `CLAUDE.md`, `.agents/rules/*.md`, `.cursor/rules/*.mdc`).

## 1. Multi-Agent Single-Source-of-Truth Architecture
- **Canonical Root File (`AGENTS.md`):** Establish `AGENTS.md` at the repository root as the vendor-neutral canonical instruction contract shared by Antigravity, Gemini CLI, Codex, Cursor, Windsurf, and Copilot.
- **Zero-Drift Bridging (`CLAUDE.md` & `GEMINI.md`):**
  - Keep `CLAUDE.md` (Claude Code) and `GEMINI.md` (Gemini/Antigravity) as thin adapters (`<= 30 lines`) that import or point to `AGENTS.md` (e.g., `@AGENTS.md` or *"Read and follow `./AGENTS.md` as the canonical project standard"*), adding **only** tool-specific overrides (such as specific slash workflows, MCP server assumptions, or sandbox quirks).
  - **Never copy-paste identical 200-line blocks** across `AGENTS.md`, `CLAUDE.md`, and `GEMINI.md`—divergent edits cause silent instruction conflicts and double token consumption.
- **Monorepo & Hierarchical Scoping:**
  - **Root `AGENTS.md` (`80–180 lines`, `< 6 KB`):** Global tech stack, workspace package manager, monorepo task runner (`turbo`/`nx`/`pnpm`), repo-wide invariants, and directory map.
  - **Sub-package `AGENTS.md` (`30–80 lines`):** Package-local commands, domain invariants, and local gotchas (e.g., `apps/web/AGENTS.md`, `packages/db/AGENTS.md`).

## 2. Required 7-Section Blueprint for Root `AGENTS.md`
Every production `AGENTS.md` must be verifiable, terse, and structured into:
1. **System Snapshot (2–4 lines):** Product purpose, runtime versions (Node/Python/Go/Rust), primary frameworks, database, and deployment target.
2. **Verified Command Table:** Exact commands verified against `package.json` / `pyproject.toml` / `Makefile` (`install`, `dev`, `build`, `typecheck`, `lint`, `test:unit`, `test:e2e`, `db:migrate`, `db:generate`). Flag commands requiring live env/DB.
3. **Architecture & Ownership Map:** Concise tree of top-level directories, where business logic lives vs transport/UI, and **generated directories that must never be hand-edited** (`dist/`, `.next/`, `drizzle/`, `prisma/generated/`, OpenAPI clients).
4. **Domain & Architectural Invariants:** Non-negotiable rules (e.g., *"All tenant queries must filter by `org_id` + enforce RLS"*, *"Use server actions / API routes with Zod schemas; never call DB from UI components"*).
5. **Code & Testing Conventions (Delta Only):** Document **only** non-obvious project conventions not already enforced by ESLint/Biome/Ruff/Prettier/TSConfig (e.g., error result pattern, naming conventions, test fixture helpers).
6. ** sharp Gotchas & Environment Traps:** Required `.env.example` keys, port conflicts, webhook local tunnel commands, timezone/currency storage rules (e.g., store money in integer cents/rupiah minor units, timestamps in UTC).
7. **PR & Completion Gate:** Exact verification sequence an agent must run and pass before reporting completion.

## 3. Audit & Maintenance Rules
- **Pre-Edit Discovery:** Before creating or modifying `AGENTS.md` / `CLAUDE.md` / `GEMINI.md`, inspect all existing instruction files (`.cursorrules`, `.github/copilot-instructions.md`, `CONTRIBUTING.md`, `.agents/`) and consolidate without losing project-critical rules.
- **Anti-Bloat Guardrails:** Never embed changelogs, full database dumps, API payload walls, secrets, or personal machine paths (`C:\Users\...`) in committed repository instruction files. Link to `docs/*.md` for progressive on-demand reading.
