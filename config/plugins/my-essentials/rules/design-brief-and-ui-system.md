---
trigger: always_on
description: Principal product design, DESIGN_BRIEF.md specification, design token architecture, interaction ergonomics, anti-AI-slop guardrails, and WCAG 2.1 AA standard.
---

# Product Design, `DESIGN_BRIEF.md` & UI Engineering Standard

Apply this standard whenever planning, critiquing, or building web/mobile interfaces, landing pages, SaaS dashboards, design systems, or authoring a `DESIGN_BRIEF.md`.

## 1. Mandatory `DESIGN_BRIEF.md` Structure (Before Major UI Work)
For new visual products or major redesigns, align on a concise Design Brief containing:
1. **Core Job-to-be-Done & Primary CTA:** The single most important user outcome on each screen and its measurable success signal.
2. **User Context & Device Posture:** Mobile-on-the-go (`375px` thumb zone, high glare, short sessions) vs Desktop workbench (`1280px–1440px+`, keyboard shortcuts, high information density).
3. **Art Direction & Aesthetic Archetype:** Commit to a specific, named visual language (e.g., *Precision Swiss Editorial*, *High-Density Linear-Style Dark Studio*, *Warm Tactile Fintech*, *Crisp Civic Utility*)—never vague filler like *"modern, clean, sleek"*.
4. **Design Token Architecture (CSS Variables / Tailwind Theme):**
   - **Surface Hierarchy (60-30-10):** `bg-canvas` → `bg-surface` → `bg-elevated` → `bg-overlay`, paired with subtle `1px` borders. In **dark mode**, express elevation via subtly lighter surface luminance + hairline borders—never muddy black drop-shadows.
   - **Color Semantics:** Brand primary + restrained accent + semantic tokens (`success`, `warning`, `danger`, `info`) with foreground/background pairs verified for contrast.
   - **Typography System:** Deliberate Display + UI Sans + Tabular Monospace (`font-variant-numeric: tabular-nums` mandatory for all KPIs, prices, tables, and timers). Body line-height `1.5–1.65`, optimal reading measure `55–72ch`, crisp heading tracking (`-0.02em` to `-0.03em` on large display sizes).
   - **Spatial Rhythm:** Strict `4px`/`8px` spacing scale; consistent border-radius hierarchy (nested inner radius = outer radius minus padding, clamped `>= 4px`).

## 2. Anti-AI-Slop & Visual Hierarchy Guardrails
- **Ban Cliché AI Aesthetics:** Avoid default indigo-purple-pink neon gradients, gratuitous glassmorphism everywhere, meaningless decorative blobs, generic 3-card emoji/icon grids, and stock buzzword copy.
- **Clear Action Hierarchy:** At most **one** high-contrast Primary CTA per viewport section; demote secondary actions to outline/tonal and tertiary actions to ghost/text links.
- **Complete 5-State Matrix:** Design and implement **Default**, **Loading** (dimension-matched skeletons—zero CLS layout jump), **Empty** (clear explanation + direct creation CTA), **Error** (human-readable cause + retry/fix action, preserving user input), and **Success/Optimistic feedback**.

## 3. Form UX, Motion & WCAG 2.1 AA Ergonomics
- **Frictionless Forms:** Visible `<label>` above inputs (never placeholder-only labels), appropriate `type`/`inputMode`/`autoComplete`, validate on blur or submit (not punishingly on first keystroke), never wipe form fields on submission error, and disable/spinner-guard submit buttons while pending.
- **Purposeful Motion:** Restrict standard UI transitions to `120–220ms` (`cubic-bezier(0.2, 0, 0, 1)` or `ease-out`); animate only `transform` and `opacity`; always honor `@media (prefers-reduced-motion: reduce)`.
- **WCAG 2.1 AA Non-Negotiables:** Contrast `>= 4.5:1` normal text, `>= 3:1` large text & UI controls/icons; never convey status by color alone (pair with icon/text); semantic landmarks (`header`, `nav`, `main`, `footer`); full `Tab`/`Escape`/`Enter` keyboard operability with `:focus-visible` rings; mobile tap targets `>= 44x44px`.
