# Step-by-Step Installation Runbook for Antigravity Agents

Follow these exact steps in order when setting up a **new device** from this repository. On Windows, you may either execute `.\bootstrap.ps1` with the user's chosen flags OR run each step directly below so every layer is verified one by one.

---

## Step 0 — Preflight & Backups (Mandatory)
1. Detect OS and home config root:
   - **Windows PowerShell:** `$CFG = "$env:USERPROFILE\.gemini\config"`
   - **macOS / Linux:** `CFG="$HOME/.gemini/config"`
2. Verify prerequisites:
   - `git --version` (required)
   - `node --version` (required `>= 20` for `agy-fast`, `auto-skill-router.mjs`, and `codegraph`)
   - `npm --version` (required for `codegraph`)
3. Create `~/.gemini/config` if missing, and create `.bak` backups of `config.json`, `mcp_config.json`, and `hooks.json` if they already exist.

---

## Step 1 — Install `my-essentials` Plugin (12 Rules + Auto-Skill Router Hook)
1. Copy `config/plugins/my-essentials/` → `~/.gemini/config/plugins/my-essentials/`.
2. Verify:
   - `plugin.json` and `hooks.json` parse as valid JSON.
   - All 12 `rules/*.md` files exist (`AGENTS.md` + 7 `always_on` + 4 `model_decision`).
   - `scripts/auto-skill-router.mjs` exists and responds `{}` to `{"hookEventName":"PreInvocation","invocationNum":1}` via `node`.
   - If `agy` CLI is available, run `agy plugin validate ~/.gemini/config/plugins/my-essentials` and confirm `Validation passed`.

---

## Step 2 — Install 13 Custom Specialist Agents
1. Copy `config/agents/*.md` → `~/.gemini/config/agents/`.
2. Verify all 13 `.md` files contain valid YAML frontmatter (`name`, `description`, `mainAgent: true`, `subagent: true`).

---

## Step 3 — Install Active Skills (30) & Parked Skills (71) + Search Script
1. Copy each skill directory from `config/skills/` → `~/.gemini/config/skills/` (do not delete unrelated pre-existing user skills unless asked).
2. Copy each skill directory from `config/skills-parked/` → `~/.gemini/config/skills-parked/`.
3. Copy `config/scripts/find-local-skill.ps1` → `~/.gemini/config/find-local-skill.ps1`.
4. Verify 100% of `SKILL.md` files in both folders have valid YAML frontmatter (`name:` and `description:`).

---

## Step 4 — Install External Git Plugins (`antislop` & `agy-fast`)
Read `manifests/external-plugins-and-tools.json` (`gitPlugins`):
1. **`antislop` (7 skills incl. `antislop-pixel`):**
   - Clone `https://github.com/miqdadbadjuber/anti-slop.git` (`--depth 1`) to `~/.gemini/config/plugins/antislop` (or `git pull --ff-only` if already present).
2. **`agy-fast` (5 eager MCP accelerator tools + SessionStart snapshot + routing rules):**
   - **Windows:** `irm https://raw.githubusercontent.com/INK-Q/agy-fast/main/install.ps1 | iex`
   - **macOS/Linux:** `curl -fsSL https://raw.githubusercontent.com/INK-Q/agy-fast/main/install.sh | sh`
   - Verify with: `node ~/.gemini/config/plugins/agy-fast/scripts/install.mjs doctor` → confirm `MCP server: OK (5 tools)` and `agy validate: PASSED (--strict)`.

---

## Step 5 — Install CLI & MCP Tools (`codegraph`, optional `ai-memory` & `figcraft`)
Read `manifests/external-plugins-and-tools.json` (`cliAndMcpTools`):
1. **`codegraph` (Recommended — Local Semantic Code Graph MCP):**
   - `npm install -g @colbymchenry/codegraph`
   - `codegraph install --target antigravity --location global --yes`
   - Verify: `codegraph --version` and confirm `codegraph` entry exists in `~/.gemini/config/mcp_config.json`.
2. **`ai-memory` (Optional — Persistent Cross-Agent Memory MCP + Hooks):**
   - **Windows:**
     ```powershell
     irm https://github.com/akitaonrails/ai-memory/releases/latest/download/install.ps1 | iex
     & "$env:LOCALAPPDATA\Programs\ai-memory\ai-memory.exe" setup --yes --agent antigravity-cli
     ```
   - **macOS/Linux:**
     ```bash
     curl -fsSL https://github.com/akitaonrails/ai-memory/releases/latest/download/install.sh | sh
     ai-memory setup --yes --agent antigravity-cli
     ```
   - **Post-Install Budget Balance (Mandatory after `ai-memory setup`):** Keep `ai-memory-retrieval` and `ai-memory-handoff` in `~/.gemini/config/skills/`, and move the 4 secondary skills (`ai-memory-durable-pages`, `ai-memory-learning-maintenance`, `ai-memory-messaging`, `ai-memory-routing-install`) to `~/.gemini/config/skills-parked/`.
   - Verify `http://127.0.0.1:49374/healthz` returns `{"status":"ok"}`. (On Windows, if the background host exits with the subshell, start `ai-memory.exe --data-dir ... --config ... service-host` detached via `Win32_Process`.)
3. **`figcraft` (Optional Desktop UI App):**
   - Download the OS-appropriate latest nightly release from `https://api.github.com/repos/storytold/figcraft/releases/latest` into `~/.gemini/config/tools/figcraft/`.

---

## Step 6 — Clone 29 Local Skill Catalogs & Build Unified Index
Read `manifests/catalog-repos.json`:
1. Clone each repository with `git clone --depth 1` into `~/.gemini/config/skills-catalog/<folder>/`.
2. For `agentic-awesome-skills` (`sparse: true`), use lightweight sparse checkout:
   ```bash
   git clone --depth 1 --filter=blob:none --sparse https://github.com/sickn33/agentic-awesome-skills.git ~/.gemini/config/skills-catalog/agentic-awesome-skills
   git -C ~/.gemini/config/skills-catalog/agentic-awesome-skills sparse-checkout set CATALOG.md skills_index.json README.md skills/deep-research skills/clean-code skills/copywriting skills/docker-expert skills/nextjs-app-router-patterns skills/presentation-deck skills/career-ops
   ```
3. Build the unified local index (`LOCAL_SKILLS_INDEX.json`):
   - **Windows:** `powershell -NoProfile -File "$env:USERPROFILE\.gemini\config\find-local-skill.ps1" -Rebuild`
   - Verify `LOCAL_SKILLS_INDEX.json` exists and indexes 5,000+ skills across all tiers.

---

## Step 7 — Balance Plugin Preferences & Final Verification
1. Read `manifests/plugin-preferences.json`. In `~/.gemini/config/config.json`, for any plugin listed under `parkDisabled` that is installed on this machine, set `"enabled": false` (never delete installed plugins; they stay 100% auto-loadable via `Auto-Skill Router`).
2. Validate JSON syntax of `config.json`, `mcp_config.json`, `hooks.json` (if present), and `plugins/my-essentials/hooks.json`.
3. Remind the user to **restart Antigravity / open a new conversation** and verify in **Settings → Customizations**:
   - **Rules:** `< 20,000` tokens (`0 demoted`)
   - **Other Customizations:** `< 20,000` tokens (`0 excluded`, `agy-fast` 5/5 eager tools active)
   - **Custom Agents:** `13` (plus any plugin agents like `firestore-rules-author`)
   - **Optional:** Remind the user to configure their personal Supabase `project_ref` in `mcp_config.json` (see `manifests/mcp-config.template.json`) or install Marketplace plugins (`Gmail`, `Notion`, `Context7`, etc.) from Plugins Manager if desired.
