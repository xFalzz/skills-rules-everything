#!/usr/bin/env node
import fs from "node:fs";
import os from "node:os";
import path from "node:path";

const HOME = os.homedir();
const CFG_ROOT = path.join(HOME, ".gemini", "config");
const INDEX_PATH = path.join(CFG_ROOT, "LOCAL_SKILLS_INDEX.json");

// Trivial conversational replies where skill routing adds noise
const TRIVIAL_RE =
  /^(ok|oke|okay|ya|iya|yes|no|tidak|gak|ga|sip|mantap|thanks|thank you|terima kasih|makasih|lanjut|gas|done|selesai|opsi [a-z0-9]|pilih [a-z0-9]|setuju|batal|cancel|stop)[\s.!?,]*$/i;

// High-precision Indonesian + English intent -> canonical skill/keyword expansions
const INTENT_RULES = [
  { re: /\b(screenshot|tangkapan layar|clone web|reproduce ui|1:1|design\.md|rekaman layar)\b/i, boost: ["antislop-pixel", "stitch-design-md"] },
  { re: /\b(ui|ux|tampilan|desain|design|landing page|halaman|frontend|dashboard|css|tailwind|komponen|component)\b/i, boost: ["antislop", "frontend-design", "ui-ux-pro-max"] },
  { re: /\b(poles|polish|kritik desain|critique|impeccable)\b/i, boost: ["impeccable"] },
  { re: /\b(animasi|animation|gsap|scrolltrigger|parallax|micro.?interaction|transisi|motion)\b/i, boost: ["gsap-react", "gsap-core", "emil-design-eng"] },
  { re: /\b(stitch|shadcn)\b/i, boost: ["stitch-generate-design", "stitch-shadcn-ui", "stitch-react-components"] },
  { re: /\b(figma)\b/i, boost: ["figma-design-to-code", "figma-use"] },
  { re: /\b(next\.?js|app router|server component)\b/i, boost: ["nextjs-app-router-patterns", "vercel-react-best-practices"] },
  { re: /\b(react|jsx|tsx)\b/i, boost: ["vercel-react-best-practices", "vercel-composition-patterns"] },
  { re: /\b(supabase|postgres|postgresql|rls|row level security|sql)\b/i, boost: ["supabase-postgres-best-practices", "sql-pro"] },
  { re: /\b(prisma)\b/i, boost: ["prisma-client-api", "prisma-database-setup"] },
  { re: /\b(better.?auth)\b/i, boost: ["better-auth-best-practices"] },
  { re: /\b(cloudflare|wrangler|workers|durable objects)\b/i, boost: ["cloudflare", "workers-best-practices"] },
  { re: /\b(security|keamanan|audit keamanan|pentest|owasp|vulnerab|kerentanan|exploit)\b/i, boost: ["security-audit"] },
  { re: /\b(docker|dockerfile|container|compose)\b/i, boost: ["docker-expert"] },
  { re: /\b(flutter|dart|widget|renderflex)\b/i, boost: ["flutter-build-responsive-layout", "flutter-fix-layout-issues", "flutter-apply-architecture-best-practices"] },
  { re: /\b(android|kotlin|jetpack|apk|adb)\b/i, boost: ["android"] },
  { re: /\b(bigquery|airflow|dbt|spark|dataform|data warehouse)\b/i, boost: ["bigquery-optimization", "bigquery-troubleshooting", "dbt-transformation-patterns"] },
  { re: /\b(python|fastapi|pydantic|pytest)\b/i, boost: ["python-pro"] },
  { re: /\b(typescript|tsconfig|generics)\b/i, boost: ["typescript-pro"] },
  { re: /\b(laravel|eloquent|blade|artisan)\b/i, boost: ["laravel-expert"] },
  { re: /\b(kubernetes|k8s|helm)\b/i, boost: ["kubernetes-architect"] },
  { re: /\b(bug|error|crash|gagal|debug|stack ?trace|fix error|exception)\b/i, boost: ["systematic-debugging", "verification-before-completion"] },
  { re: /\b(test|testing|tdd|playwright|vitest|jest|e2e|unit test)\b/i, boost: ["test-driven-development", "webapp-testing"] },
  { re: /\b(rencana|plan|arsitektur|architecture|fitur baru|new feature|ide|brainstorm)\b/i, boost: ["brainstorming", "writing-plans"] },
  { re: /\b(word|docx|proposal|makalah|skripsi|surat resmi)\b/i, boost: ["docx"] },
  { re: /\b(excel|xlsx|spreadsheet|rumus|keuangan|anggaran|tabel data)\b/i, boost: ["xlsx"] },
  { re: /\b(ppt|pptx|powerpoint|presentasi|slide|deck|pitch)\b/i, boost: ["pptx"] },
  { re: /\b(pdf)\b/i, boost: ["pdf"] },
  { re: /\b(riset|research|jurnal|paper|literatur|literature|bandingkan mendalam)\b/i, boost: ["deep-research"] },
  { re: /\b(belajar|ajarin|jelaskan konsep|kuliah|ujian|algoritma|materi)\b/i, boost: ["teach"] },
  { re: /\b(seo|meta tag|schema\.org|sitemap|ranking|google search|geo)\b/i, boost: ["seo", "seo-audit"] },
  { re: /\b(copywriting|marketing|iklan|landing copy|strategi konten|campaign)\b/i, boost: ["copywriting", "content-strategy", "marketing-plan"] },
  { re: /\b(diagram|flowchart|erd|sequence diagram|mermaid|excalidraw|wireframe)\b/i, boost: ["mermaid-studio", "excalidraw-studio"] },
  { re: /\b(remotion|render video|video react)\b/i, boost: ["remotion-best-practices", "remotion-create"] },
  { re: /\b(obsidian|vault|wikilink|canvas)\b/i, boost: ["obsidian-markdown"] },
  { re: /\b(git|rebase|cherry.?pick|worktree|merge conflict|reflog)\b/i, boost: ["git-advanced-workflows"] },
  { re: /\b(api design|rest api|graphql|openapi|endpoint)\b/i, boost: ["api-design-principles"] },
  { re: /\b(ingat|inget|riwayat|sesi lalu|sebelumnya|handoff|lanjutkan kemarin|memory)\b/i, boost: ["ai-memory-retrieval", "ai-memory-handoff"] },
  { re: /\b(mcp server|buat mcp|bikin mcp|skill baru|buat skill)\b/i, boost: ["mcp-builder", "skill-creator"] },
  { re: /\b(rag|embedding|vector db|prompt engineering)\b/i, boost: ["rag-implementation", "prompt-engineering-patterns"] },
  { re: /\b(cv|resume|lamaran|portofolio)\b/i, boost: ["tailored-resume-generator"] },
  { re: /\b(notulen|meeting|rapat|transkrip)\b/i, boost: ["meeting-insights-analyzer"] },
  { re: /\b(clean code|refactor)\b/i, boost: ["clean-code"] },
  { re: /\b(kimia|chemistry|molekul|protein|genomik|dna|biologi)\b/i, boost: ["chemistry", "genomics", "structural-biology"] },
];

const STOPWORDS = new Set([
  "yang", "untuk", "dengan", "dari", "pada", "dalam", "atau", "dan", "ini", "itu",
  "saya", "aku", "kamu", "anda", "kita", "bisa", "tolong", "bantu", "buat", "buatkan",
  "bikin", "pakai", "gunakan", "agar", "supaya", "lebih", "jadi", "akan", "sudah",
  "belum", "apakah", "bagaimana", "kenapa", "apa", "ada", "tidak", "jangan", "harus",
  "semua", "juga", "saja", "kalau", "jika", "saat", "ketika", "tentang", "seperti",
  "the", "and", "for", "with", "that", "this", "from", "into", "your", "have", "make",
  "help", "please", "want", "need", "about", "using", "create", "build", "work", "can",
]);

function readStdin() {
  try {
    return fs.readFileSync(0, "utf8");
  } catch {
    return "";
  }
}

function loadIndex() {
  try {
    if (!fs.existsSync(INDEX_PATH)) return [];
    const raw = fs.readFileSync(INDEX_PATH, "utf8").replace(/^\uFEFF/, "");
    const parsed = JSON.parse(raw);
    return Array.isArray(parsed) ? parsed : [];
  } catch {
    return [];
  }
}

function loadState(stateFile) {
  try {
    if (!stateFile || !fs.existsSync(stateFile)) return { sent: {} };
    const parsed = JSON.parse(fs.readFileSync(stateFile, "utf8"));
    return parsed && typeof parsed.sent === "object" ? parsed : { sent: {} };
  } catch {
    return { sent: {} };
  }
}

function saveState(stateFile, state) {
  try {
    if (!stateFile) return;
    fs.mkdirSync(path.dirname(stateFile), { recursive: true });
    fs.writeFileSync(stateFile, JSON.stringify(state), "utf8");
  } catch {
    // Non-fatal
  }
}

function detectWorkspaceSkills(wsDir) {
  if (!wsDir || !fs.existsSync(wsDir)) return [];
  const targets = [];
  const has = (rel) => fs.existsSync(path.join(wsDir, rel));

  if (has("pubspec.yaml")) targets.push("flutter-apply-architecture-best-practices", "flutter-build-responsive-layout");
  if (has("prisma/schema.prisma") || has("schema.prisma")) targets.push("prisma-client-api", "prisma-database-setup");
  if (has("supabase") || has("supabase/config.toml")) targets.push("supabase-postgres-best-practices");
  if (has("wrangler.toml") || has("wrangler.jsonc") || has("wrangler.json")) targets.push("cloudflare", "workers-best-practices");
  if (has("Dockerfile") || has("docker-compose.yml") || has("compose.yml")) targets.push("docker-expert");
  if (has("artisan")) targets.push("laravel-expert");
  if (has("pyproject.toml") || has("requirements.txt")) targets.push("python-pro");
  if (has(".obsidian")) targets.push("obsidian-markdown");
  if (has("next.config.js") || has("next.config.mjs") || has("next.config.ts")) {
    targets.push("nextjs-app-router-patterns", "vercel-react-best-practices");
  }
  if (has("remotion.config.ts") || has("remotion.config.js")) targets.push("remotion-best-practices");

  if (has("package.json")) {
    try {
      const pkg = JSON.parse(fs.readFileSync(path.join(wsDir, "package.json"), "utf8"));
      const deps = { ...(pkg.dependencies || {}), ...(pkg.devDependencies || {}) };
      if (deps["next"]) targets.push("nextjs-app-router-patterns", "vercel-react-best-practices");
      else if (deps["react"]) targets.push("vercel-react-best-practices");
      if (deps["gsap"]) targets.push("gsap-react", "gsap-core");
      if (deps["prisma"] || deps["@prisma/client"]) targets.push("prisma-client-api");
      if (deps["better-auth"]) targets.push("better-auth-best-practices");
      if (deps["@supabase/supabase-js"]) targets.push("supabase-postgres-best-practices");
      if (deps["typescript"]) targets.push("typescript-pro");
      if (deps["playwright"] || deps["@playwright/test"]) targets.push("webapp-testing");
      if (deps["remotion"]) targets.push("remotion-best-practices");
    } catch {
      // Ignore invalid package.json
    }
  }
  return [...new Set(targets)];
}

function resolveNamedSkills(index, names, maxCount = 5) {
  const tierRank = { active: 5, "active-plugin": 4, "parked-skill": 3, "parked-plugin": 2, "local-catalog": 1 };
  const byName = new Map();
  for (const item of index) {
    if (!item || !item.name) continue;
    const key = item.name.toLowerCase();
    const cur = byName.get(key);
    const rank = (tierRank[item.tier] || 0) - (item.sparse ? 0.5 : 0);
    if (!cur || rank > cur._rank) {
      byName.set(key, { ...item, _rank: rank });
    }
  }
  const found = [];
  for (const n of names) {
    const hit = byName.get(n.toLowerCase());
    if (hit) found.push(hit);
    if (found.length >= maxCount) break;
  }
  return found;
}

function searchPromptSkills(index, promptText) {
  const boostedNames = [];
  for (const rule of INTENT_RULES) {
    if (rule.re.test(promptText)) {
      for (const b of rule.boost) boostedNames.push(b.toLowerCase());
    }
  }
  const boostSet = new Set(boostedNames);

  const tokens = (promptText.toLowerCase().match(/[a-z0-9][a-z0-9._-]{2,}/g) || []).filter(
    (t) => !STOPWORDS.has(t) && !/^\d+$/.test(t)
  );
  const uniqueTokens = [...new Set(tokens)].slice(0, 12);

  if (boostSet.size === 0 && uniqueTokens.length === 0) return [];

  const tierBonus = {
    active: 35,
    "active-plugin": 32,
    "parked-skill": 28,
    "parked-plugin": 26,
    "local-catalog": 12,
  };

  const bestByName = new Map();

  for (const item of index) {
    if (!item || !item.name) continue;
    // Skip noisy SaaS auto-connector catalog entries unless explicitly named
    if (item.source === "catalog:awesome-claude-skills" && item.name.endsWith("-automation")) continue;

    const nameL = item.name.toLowerCase();
    const descL = (item.desc || "").toLowerCase();
    let score = 0;
    let directHits = 0;

    if (boostSet.has(nameL)) {
      score += 220;
      directHits += 2;
    } else {
      for (const b of boostSet) {
        if (nameL.includes(b)) {
          score += 110;
          directHits += 1;
        }
      }
    }

    for (const t of uniqueTokens) {
      if (nameL === t) {
        score += 130;
        directHits++;
      } else if (nameL.includes(t)) {
        score += 55;
        directHits++;
      } else if (descL.includes(t)) {
        score += 16;
      }
    }

    if (directHits === 0 && score < 80) continue;
    score += tierBonus[item.tier] || 0;
    if (item.sparse) score -= 8;

    // Require strong confidence so random conversation doesn't trigger noise
    if (score < 115) continue;

    const prev = bestByName.get(nameL);
    if (!prev || score > prev.score) {
      bestByName.set(nameL, { ...item, score });
    }
  }

  return [...bestByName.values()].sort((a, b) => b.score - a.score).slice(0, 4);
}

function formatSkillLines(matches) {
  return matches
    .map((m) => {
      const sparseHint = m.sparse
        ? ` [SPARSE -> run: git -C "${path.join(CFG_ROOT, "skills-catalog", "agentic-awesome-skills")}" sparse-checkout add ${m.path.split("|")[1]}]`
        : "";
      const displayPath = m.sparse ? m.path.replace("|", "\\").replace(/\//g, "\\") + "\\SKILL.md" : m.path;
      return `- [${m.tier}] ${m.name} -> ${displayPath}${sparseHint}`;
    })
    .join("\n");
}

function emit(obj) {
  process.stdout.write(JSON.stringify(obj));
}

function main() {
  const raw = readStdin();
  if (!raw || !raw.trim()) return emit({});

  let payload;
  try {
    payload = JSON.parse(raw);
  } catch {
    return emit({});
  }

  const eventName = payload.hookEventName || "";
  const convId = payload.conversationId || "default";
  const artifactDir = payload.artifactDirectoryPath || "";
  const stateFile = artifactDir ? path.join(artifactDir, "scratch", ".skill_router_state.json") : "";

  if (eventName === "SessionStart") {
    const wsDir = (Array.isArray(payload.workspacePaths) && payload.workspacePaths[0]) || payload.cwd || "";
    const detected = detectWorkspaceSkills(wsDir);
    if (detected.length === 0) return emit({});

    const index = loadIndex();
    const matches = resolveNamedSkills(index, detected, 5);
    if (matches.length === 0) return emit({});

    const state = loadState(stateFile);
    state.sent[convId] = matches.map((m) => m.name.toLowerCase());
    saveState(stateFile, state);

    const msg =
      `[Auto-Skill Router | Workspace Detected]\n` +
      `Auto-detected project skills across Active, Parked, and Local Catalogs (load & apply relevant SKILL.md via read_file directly—zero restart needed):\n` +
      formatSkillLines(matches);

    return emit({
      injectSteps: [{ systemMessage: { systemMessage: msg } }],
    });
  }

  if (eventName === "PreInvocation") {
    // Only fire on turn entry (invocationNum === 0) so we never repeat after tool calls
    if (typeof payload.invocationNum === "number" && payload.invocationNum !== 0) {
      return emit({});
    }

    const prompt = (payload.lastUserInput || "").trim();
    if (!prompt || prompt.length < 12 || TRIVIAL_RE.test(prompt)) {
      return emit({});
    }

    const index = loadIndex();
    if (index.length === 0) return emit({});

    const state = loadState(stateFile);
    if (state.lastPrompt && state.lastPrompt[convId] === prompt) {
      return emit({});
    }
    const alreadySent = new Set(Array.isArray(state.sent[convId]) ? state.sent[convId] : []);

    const matches = searchPromptSkills(index, prompt).filter(
      (m) => !alreadySent.has(m.name.toLowerCase())
    );
    if (matches.length === 0) return emit({});

    // Cap to top 3 newly matched skills per turn to keep context razor-lean
    const selected = matches.slice(0, 3);
    for (const m of selected) alreadySent.add(m.name.toLowerCase());
    state.sent[convId] = [...alreadySent];
    if (!state.lastPrompt || typeof state.lastPrompt !== "object") state.lastPrompt = {};
    state.lastPrompt[convId] = prompt;
    saveState(stateFile, state);

    const msg =
      `[Auto-Skill Router | Prompt Match]\n` +
      `Auto-matched skills across Active/Parked/Local tiers for this request. Automatically read & apply the most relevant 1-2 SKILL.md file(s) via read_file before executing (mention activated skills in 1 short line):\n` +
      formatSkillLines(selected);

    return emit({
      injectSteps: [{ systemMessage: { systemMessage: msg } }],
    });
  }

  return emit({});
}

try {
  main();
} catch {
  emit({});
}
