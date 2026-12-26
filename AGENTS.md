# `skills-rules-everything` — Portable Google Antigravity Setup Kit

You are inside **xFalzz's portable Google Antigravity environment repository**.
Whenever the user opens this repository on a **new device** and asks to set up, restore, sync, or install Antigravity skills, rules, agents, hooks, plugins, or MCP tools:

> **MANDATORY FIRST ACTION:** Read [`INSTALL_FOR_AGENTS.md`](./INSTALL_FOR_AGENTS.md) in full before running any installation command.

## What This Repository Contains
| Layer | Repo Path | Target Location | Purpose |
| :--- | :--- | :--- | :--- |
| **Global Plugin (`my-essentials`)** | `config/plugins/my-essentials/` | `~/.gemini/config/plugins/my-essentials/` | 12 Principal-grade modular Rules (`8 always_on` + `4 model_decision`) + `Auto-Skill Router` lifecycle hook (`SessionStart` + `PreInvocation`) |
| **13 Custom Specialist Agents** | `config/agents/*.md` | `~/.gemini/config/agents/` | Dual-mode (`mainAgent` + `subagent`) specialists (`code-reviewer`, `system-architect`, `debug-detective`, `test-engineer`, `security-auditor`, `devops-deployment`, `ui-ux-critic`, `data-analyst`, `product-manager`, `deep-researcher`, `office-doc-specialist`, `writing-editor`, `study-tutor`) |
| **30 Active Core Skills** | `config/skills/` | `~/.gemini/config/skills/` | High-impact daily skills (Office `docx/xlsx/pptx/pdf`, coding, UI/UX, SEO, Remotion, Stitch, `find-skills`, `caveman`) |
| **71 Parked On-Demand Skills** | `config/skills-parked/` | `~/.gemini/config/skills-parked/` | Ready-to-read secondary skills (0 token cost until auto-loaded by hook or `find-local-skill.ps1`) |
| **Unified Skill Search CLI** | `config/scripts/find-local-skill.ps1` | `~/.gemini/config/find-local-skill.ps1` | Builds `LOCAL_SKILLS_INDEX.json` across all 4 tiers (5,700+ skills) |
| **Catalog & Tool Manifests** | `manifests/*.json` | Read-only manifests | 29 upstream GitHub skill repos (`catalog-repos.json`), external plugins/tools (`agy-fast`, `antislop`, `codegraph`, `ai-memory`, `figcraft`), and balanced plugin toggle preferences |
| **Automated Windows Installer** | `bootstrap.ps1` | Run from repo root | Idempotent PowerShell installer with `.bak` backups and `-DryRun` preview |

## Agent Behavior Rules for New-Device Setup
1. **Inspect First, Never Clobber Blindly:** Check existing `~/.gemini/config/` contents, OS (`Windows` vs `macOS`/`Linux`), `node --version` (`>= 20`), `git --version`, and `npm --version` before writing files. Always back up existing `config.json`, `mcp_config.json`, and `hooks.json` with a `.bak` suffix first.
2. **Install Modularly & Verify Every Step:** Follow the exact numbered sequence in [`INSTALL_FOR_AGENTS.md`](./INSTALL_FOR_AGENTS.md) (Steps 0–7). Verify JSON syntax, `SKILL.md` YAML frontmatter, `agy plugin validate`, and CLI health checks (`agy-fast doctor`, `codegraph --version`, `ai-memory /healthz`) before moving to the next step.
3. **Protect Both 20,000-Token Budgets:**
   - **Rules (`<= 20,000` tokens):** Keep `my-essentials` split as `8 always_on` + `4 model_decision` so `agy-fast/rules/AGENTS.md` + core rules stay 100% inline with `0 demoted`.
   - **Other Customizations (`<= 20,000` tokens):** Apply `manifests/plugin-preferences.json` (`parkDisabled` → `enabled: false` only for already-installed plugins) and park the 4 secondary `ai-memory-*` skills after `ai-memory setup` so `0` skills and `0` MCP tools (especially `agy-fast` 5/5 eager tools) are excluded.
4. **Confirm Optional Heavy Installs Upfront:** Install **Core Kit** (`my-essentials`, 13 agents, 30 active + 71 parked skills, `find-local-skill.ps1`, `antislop`, `agy-fast`, `codegraph`) by default when asked for a full setup; confirm with the user before installing optional/heavy extras (`29 catalog repos`, `ai-memory` background service, `FigCraft` desktop binary) unless the user explicitly asked for *"install semuanya"*.
5. **Zero Secrets:** Never commit API keys, bearer tokens, OAuth caches, or machine-specific usernames (`C:\Users\<name>`) back into this repository.
