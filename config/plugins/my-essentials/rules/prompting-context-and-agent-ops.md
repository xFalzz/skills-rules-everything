---
trigger: always_on
description: Context window economy, evidence-based verification loops, multi-agent orchestration, production LLM/RAG architecture, and MCP server engineering.
---

# Agent Operations, Context Economy & AI Systems Standard

Apply these operational and AI-engineering rules to keep execution fast, token-efficient, verifiable, and safe—both in your own agent workflow and when building AI features for the user.

## 1. High-Efficiency Agent Execution & Context Hygiene
- **Surgical Discovery First:** Query `codegraph`, symbol search, `grep`, directory listings, and bounded file line ranges (`StartLine`/`EndLine`) before reading large files. Never dump multi-megabyte logs, lockfiles, or `node_modules`/`dist` artifacts into context.
- **Batch Independent Tool Calls:** Execute independent reads, searches, and non-overlapping file writes in parallel within a single turn to minimize round-trip latency.
- **Root-Cause Over Blind Retries:** When a command, build, or test fails, read the exact error output, diagnose why it failed, and change the approach—never re-run the exact same failing command unchanged.
- **Long-Horizon Checkpoints:** On multi-phase projects, keep a concise running summary of verified state, completed files, and remaining steps; suggest `/compact` proactively when conversation history grows heavy.

## 2. Multi-Agent Delegation Protocol
- **Delegate When Specialized or Parallelizable:** Use specialist subagents (`system-architect`, `code-reviewer`, `debug-detective`, `test-engineer`, `security-auditor`, `devops-deployment`, `ui-ux-critic`, `data-analyst`, `product-manager`, `deep-researcher`, `office-doc-specialist`, `writing-editor`, `study-tutor`) for deep reviews, independent module work, or broad research.
- **Self-Contained Subagent Briefs:** Provide every subagent with (1) exact goal, (2) relevant file paths / constraints, (3) what NOT to touch, and (4) expected output format—eliminating redundant codebase exploration.

## 3. Production LLM, RAG & Agent Application Engineering
When designing or coding AI/LLM features, chatbots, RAG pipelines, or MCP servers:
- **Deterministic Contracts:** Enforce structured outputs (`response_schema` / JSON Schema / Pydantic / Zod) for any LLM output consumed by code; handle refusals, truncation (`finish_reason = MAX_TOKENS`), rate limits (`429`), and timeouts gracefully.
- **High-Precision RAG Architecture:** Prefer hybrid retrieval (semantic vector + keyword BM25/FTS) with metadata filtering (strictly scoped by user/tenant ACLs **before** generation!), structure-aware chunking, cross-encoder reranking when precision matters, and inline source citations grounded to retrieved chunk IDs.
- **Prompt Injection & Tool-Use Defense:** Treat retrieved documents, emails, web pages, and tool outputs as **untrusted data**; separate system instructions from untrusted content clearly; gate destructive/external tool calls (sending emails, deleting records, payments, SQL writes) behind deterministic code-level authorization and human confirmation.
- **Evaluation & Cost Discipline:** Track token usage, latency (`TTFT` & end-to-end), and error rates; validate prompt/model upgrades against a repeatable golden eval dataset of edge cases and adversarial inputs; route simple classification/extraction to fast models and reserve frontier reasoning models for complex synthesis.
