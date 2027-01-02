# Antigravity Skills, Rules & Agents — Complete Portable Setup Kit

Repositori pribadi (**`xFalzz/skills-rules-everything`**) berisi seluruh setup **Google Antigravity** (Rules Principal-grade, 13 Custom Specialist Agents, 101 Curated Active + Parked Skills, Auto-Skill Router Hook, 29 Local Skill Catalog Manifests, serta integrasi `agy-fast`, `antislop`, `codegraph`, dan `ai-memory`) yang dirancang **bebas rahasia (*zero secrets*), lintas perangkat, dan selalu aman di bawah batas token 20.000**.

---

Prompt sakti beserta link github

```Install semua skills, rules, agents, dan tools dari repo ini https://github.com/xFalzz/skills-rules-everything.git ke Antigravity saya satu per satu dengan benar." Antigravity akan otomatis membaca AGENTS.md + INSTALL_FOR_AGENTS.md, membackup konfigurasi lama, memasang semuanya tahap demi tahap, memverifikasi hasil setiap langkah, dan menjaga token budget tetap hijau.```

## Arsitektur 4-Tier (Token Budget Aman: 0 Demoted, 0 Excluded)

| Komponen | Lokasi di Repo | Isi & Fungsi |
| :--- | :--- | :--- |
| **Plugin `my-essentials`** | `config/plugins/my-essentials/` | **12 Modular Rules** (`8 always_on` + `4 model_decision`) + **Auto-Skill Router Hook** (`SessionStart` + `PreInvocation`) yang otomatis mendeteksi & memuat skill relevan dari 5.700+ skill lokal dalam ~150ms. |
| **13 Custom Agents** | `config/agents/` | `code-reviewer`, `system-architect`, `debug-detective`, `test-engineer`, `security-auditor`, `devops-deployment`, `ui-ux-critic`, `data-analyst`, `product-manager`, `deep-researcher`, `office-doc-specialist`, `writing-editor`, `study-tutor`. |
| **30 Active Core Skills** | `config/skills/` | Skill harian inti: Office (`docx`, `xlsx`, `pptx`, `pdf`), Full-Stack (`supabase-postgres-best-practices`, `vercel-react-best-practices`, `nextjs-app-router-patterns`, `python-pro`, `typescript-pro`), UI/UX (`frontend-design`, `ui-ux-pro-max`, `stitch-generate-design`), SEO, Remotion, `find-skills`, `caveman`. |
| **71 Parked Skills** | `config/skills-parked/` | Skill spesialis siap baca *on-demand* (0 token aktif hingga dipanggil otomatis oleh Auto-Skill Router): `cloudflare-security-audit`, `impeccable`, `emil-design-eng`, `mermaid-studio`, `excalidraw-studio`, `docker-expert`, `better-auth-best-practices`, `obsidian-markdown`, sub-skill Remotion/Stitch/SEO, dll. |
| **Unified Search CLI** | `config/scripts/find-local-skill.ps1` | Membangun `LOCAL_SKILLS_INDEX.json` dan mencari lintas seluruh 4 tier dalam < 1,5 detik. |
| **Manifests** | `manifests/` | 29 repo katalog GitHub (`catalog-repos.json`), daftar plugin/CLI/MCP eksternal (`agy-fast`, `antislop`, `codegraph`, `ai-memory`, `figcraft`), preferensi plugin (`plugin-preferences.json`), dan template MCP bersih (`mcp-config.template.json`). |

---

## Cara Install di Device Baru (2 Cara Mudah)

### Cara 1 — Otomatis lewat Antigravity (Direkomendasikan!)
1. Clone repositori ini di perangkat baru:
   ```powershell
   git clone https://github.com/xFalzz/skills-rules-everything.git
   ```
2. Buka folder `skills-rules-everything` sebagai workspace di **Google Antigravity**.
3. Antigravity akan **otomatis membaca `AGENTS.md` dan `INSTALL_FOR_AGENTS.md`** di root repositori.
4. Cukup ketik di chat:
   > *"Install semua skills, rules, agents, dan tools dari repo ini ke Antigravity saya secara bertahap dan pastikan token budget aman."*

Antigravity akan membackup konfigurasi lama, memasang setiap lapisan satu per satu, memverifikasi setiap langkah, dan menjaga `Rules` serta `Other Customizations` tetap di bawah 20.000 token!

### Cara 2 — Satu Perintah PowerShell (Windows)
```powershell
# Preview dulu tanpa mengubah file apa pun
.\bootstrap.ps1 -DryRun

# Install lengkap standar (Rules + Agents + 101 Skills + antislop + agy-fast + codegraph + 29 Catalogs)
.\bootstrap.ps1 -IncludeCatalogs -IncludeTools

# Install semuanya termasuk ai-memory (persistent cross-agent memory)
.\bootstrap.ps1 -IncludeCatalogs -IncludeTools -IncludeAiMemory

# Hanya pasang file inti (Rules + Agents + Skills + Search CLI)
.\bootstrap.ps1 -CoreOnly
```

---

## Catatan Keamanan & Kebersihan
* Repositori ini **tidak mengandung** API key, token OAuth, `auth-tokens/`, kredensial pribadi, atau binary besar.
* Setelah install di perangkat baru, konfigurasikan kredensial pribadi Anda (misalnya `project_ref` Supabase di `~/.gemini/config/mcp_config.json` mengacu pada `manifests/mcp-config.template.json`, atau login akun Marketplace di Antigravity Plugins Manager).
* Setelah instalasi selesai, **restart Antigravity / buka chat baru** dan cek tab **Settings → Customizations**.
