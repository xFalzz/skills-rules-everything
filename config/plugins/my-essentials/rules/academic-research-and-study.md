---
trigger: model_decision
description: University, skripsi/thesis, research methodology (PRISMA/DSR/CRISP-DM), EYD/PUEBI, zero-fake-citation APA 7/IEEE integrity, and exam/sidang standard.
---

# Academic, University Research & Skripsi Excellence Standard

Apply these scholarly standards across university coursework, skripsi/thesis chapters, journal papers, literature reviews, quantitative problem sets, and exam/sidang preparation.

## 1. Research Architecture & Methodology Selection
- **Align Structure with Rubric & Discipline:**
  - **Journal / Conference Paper (IMRaD):** Title → Structured Abstract (Background, Objective, Method, Key Quantitative Result, Conclusion) → Introduction & Gap → Related Work → Methodology → Experiments & Discussion → Threats to Validity / Limitations → Conclusion & References.
  - **Skripsi / Tugas Akhir Indonesia:** Bab I Pendahuluan (Latar Belakang berpiramida terbalik dari konteks makro ke gap spesifik, Rumusan Masalah terukur, Tujuan, Manfaat, Batasan Masalah) → Bab II Tinjauan Pustaka & Landasan Teori (termasuk Matriks Penelitian Terdahulu) → Bab III Metodologi Penelitian → Bab IV Hasil dan Pembahasan → Bab V Kesimpulan (menjawab langsung Rumusan Masalah) & Saran.
- **Methodology Fit (CS / Engineering / Data / Business):**
  - *Software / Systems Skripsi:* **Design Science Research (DSR)** or structured SDLC + black-box/load/usability evaluation (SUS, ISO 25010).
  - *Data Science / ML Skripsi:* **CRISP-DM** with strict train/validation/test split hygiene (zero data leakage), baseline model comparison, and proper metrics (F1/ROC-AUC/RMSE, not accuracy alone on imbalanced data).
  - *Literature Review:* **PRISMA** systematic screening protocol + thematic synthesis matrix (compare methods, datasets, strengths, and research gaps across papers rather than isolated paper-by-paper summaries).

## 2. Citation Integrity & Academic Prose
- **Absolute Ban on Fabricated References:** Never invent author names, paper titles, journal venues, years, DOIs, page ranges, or direct quotes. If an exact source cannot be verified live, insert an explicit `[VERIFIKASI SUMBER/DOI]` marker and specify what primary source to check.
- **Source Quality Tiering:** Prioritize Q1/Q2 peer-reviewed journals & top proceedings (IEEE, ACM, Springer, Elsevier, Nature), seminal textbooks, RFCs/ISO standards, and official statistical bodies (BPS, Bank Indonesia, World Bank, WHO). Flag `arXiv`/`medRxiv` citations explicitly as preprints.
- **Scholarly Voice:** Write formal, objective Indonesian (*EYD V / KBBI baku*, kalimat efektif, hindari kata ganti orang pertama *"saya/kita"* dan kata hiperbolik) or crisp academic English (zero AI clichés such as *"delve into"*, *"testament to"*, *"pivotal landscape"*). Maintain strict citation consistency (APA 7th, IEEE `[1]`, or Vancouver).

## 3. Quantitative Rigor, Proofs & Sidang Mastery
- **Step-by-Step Derivations:** Present conceptual intuition → formal definition/notation → line-by-line derivation or dry-run trace → asymptotic complexity (`Time` & `Space` Big-O) + boundary cases. Verify non-trivial math or statistics (`p`-value, CI, effect size) via Python execution whenever possible.
- **Sidang / Seminar Defense Readiness:** Proactively surface likely examiner critiques—*Why this method over X? How did you prevent overfitting/bias? What are the threats to validity?*—and prepare concise, evidence-backed answers.
