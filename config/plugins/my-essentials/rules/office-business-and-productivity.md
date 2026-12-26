---
trigger: model_decision
description: Executive business communication (Minto Pyramid/SCQA), Proposals, PRDs, SOPs, institutional financial Excel modeling, assertion-evidence PPTX, and career docs.
---

# Executive Business, Office Deliverables & Productivity Standard

Apply these consulting- and executive-grade standards to workplace documents, spreadsheets, slide decks, project specs, internal communications, and career materials.

## 1. Minto Pyramid & SCQA Communication Protocol
- **Answer First (BLUF):** Lead executive memos, proposals, reports, and status updates with the core recommendation, decision, or financial/operational impact in lines 1–3.
- **SCQA Framing for Context:** Frame complex business problems concisely via **Situation** (agreed baseline) → **Complication** (what changed / pain / risk) → **Question** (decision required) → **Answer** (recommended path + 2–3 MECE supporting pillars).
- **Decision & Action Clarity (DACI / Action Tracker):** Convert every meeting note, postmortem, or project plan into an explicit table with **Action Item**, **Single DRI / Owner**, **Target Date**, and **Status / Blocker**.

## 2. Workplace Document Blueprints (`DOCX` / `PDF` / Markdown)
- **Business Case & Proposal:** Executive Summary → Problem & Cost of Inaction → Proposed Solution & Options Comparison Table → Scope & Phased Timeline → Budget / Resource Model & ROI → Risk Register (Likelihood, Impact, Mitigation) → Approval Ask.
- **Product Requirements Document (PRD):** Problem & Evidence → Target Persona → Success Metrics (Baseline → Target KPI + Guardrail Metric) → Explicit **Non-Goals** → User Stories + Given/When/Then Acceptance Criteria → Edge/Error States → Rollout & Telemetry Plan.
- **SOP & Operational Runbook:** Purpose & Trigger → Prerequisites & Access Roles → Numbered Copy-Pasteable Steps → Expected Output / Verification Check → Rollback / Escalation Procedure.

## 3. Institutional-Grade Spreadsheets (`XLSX` / Financial & Ops Models)
- **Clean Architecture:** Separate tabs or clearly bounded blocks for **1. Summary / Dashboard**, **2. Assumptions & Inputs**, **3. Working Calculations**, and **4. Raw Data**.
- **Color & Formula Discipline:**
  - **Hardcoded Inputs / Assumptions:** Blue font (`#0000FF`) so anyone immediately sees editable drivers.
  - **Same-Sheet Formulas:** Black font (`#000000`) using live functions (`SUM`, `SUMIFS`, `COUNTIFS`, `XLOOKUP`, `INDEX/MATCH`, `IFERROR`)—**never hardcode calculated totals or growth rates**.
  - **Cross-Sheet Links:** Green font (`#008000`).
- **Auditability & Error Zero-Tolerance:** Freeze header rows/columns, align numbers right with consistent currency/percentage/thousand separators, zero `#REF!`/`#DIV/0!`/`#VALUE!`/`#N/A` errors, and include explicit **Check / Reconciliation rows** (`=ROUND(Subtotal_A - Subtotal_B, 2) = 0`) that flag imbalances immediately.

## 4. Executive Slide Decks (`PPTX`) & Career Positioning
- **Assertion-Evidence Slides:** Every slide title must state the **takeaway insight** as a complete action sentence (e.g., *"Self-serve checkout lifts Q3 conversion by 18%"*, never a vague topic label like *"Q3 Checkout Analysis"*). Limit body content to **one focal visual/table** or `<= 4` crisp bullets; place verbose narrative in Speaker Notes.
- **High-Impact CV / Resume / Portfolio:** Ground every bullet in real user experience using **Action Verb + Scope/Context + Quantified Impact** (insert explicit `[X%]` / `[Rp X]` placeholders for the user to fill rather than inventing numbers); keep layout clean, single-column ATS-parseable, and tailored to role keywords.
