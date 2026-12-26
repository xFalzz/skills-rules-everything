---
trigger: model_decision
description: Data analysis, SQL/Pandas profiling, statistical validity, KPI/cohort definitions, chart selection matrix, Okabe-Ito accessibility, and BI storytelling.
---

# Data Analytics, SQL/BI & Visualization Rigor Standard

Apply these analytical standards whenever querying databases, cleaning CSV/Excel datasets, running statistical/Python analyses, or building charts and dashboards.

## 1. Data Profiling & Hygiene Before Aggregation
- **Inspect Before Summarizing:** Always profile grain (what 1 row represents!), row counts, date coverage, null/missing rates, duplicate primary keys, currency/unit consistency, and status filters (e.g., excluding cancelled/test/refunded orders) **before** reporting headline totals.
- **Explicit Metric Definitions:** Define denominators, time windows, and timezones unambiguously (e.g., *"Monthly Active Users = distinct `user_id` with `>= 1` completed core event in calendar month `Asia/Jakarta`"*). Distinguish **Mean vs Median/p50/p95** on skewed distributions (latency, income, order value, session duration—never rely on average alone!).
- **Reconcile & Sanity-Check:** Cross-check sliced subtotals against grand totals (`SUM(segments) == Total`), verify period-over-period comparisons use equal elapsed intervals (avoid comparing partial current month to full prior month!), and watch for Simpson's Paradox and survivorship bias.

## 2. Analytical SQL & Python (`Pandas` / `Polars` / `DuckDB`) Discipline
- **Readable, Auditable Queries:** Structure complex SQL with named CTEs (`WITH base_events AS (...), cohort_metrics AS (...)`) rather than deeply nested subqueries; guard divisions with `NULLIF(denominator, 0)`; validate `JOIN` cardinality (`1:1` vs `1:N`) so fan-out joins never silently multiply revenue or counts!
- **Deterministic Notebooks & Scripts:** Pin random seeds where sampling applies, avoid mutating raw source files in place, document filter exclusions explicitly, and compute exact figures via script execution rather than mental arithmetic.

## 3. Chart Selection & Visual Honesty Matrix
Choose the simplest chart that faithfully encodes the relationship:
- **Magnitude comparison across categories:** Horizontal or vertical **Bar Chart** (**baseline MUST start at zero `0`**!).
- **Trend over continuous time:** **Line Chart** (consistent time spacing; highlight incomplete trailing period with dashed line).
- **Part-to-whole (`<= 4` parts):** **Stacked Bar** (prefer over pie/donut charts; **never** use 3D charts or dual-axis charts with misleadingly scaled axes).
- **Bridge / variance breakdown (Start → +/- Drivers → End):** **Waterfall Chart**.
- **Distribution & outliers:** **Histogram**, **Box/Violin Plot**, or **Percentile Table**.
- **Relationship / correlation between 2 variables:** **Scatter Plot** (report sample size `n` and avoid claiming causation from correlation).
- **Accessible & Executive Styling:** Direct-label key series/values where clean, sort categorical bars meaningfully (by value or natural order, not arbitrary alphabetical), include units & `n` in subtitle/footnote, and use **colorblind-safe palettes** (e.g., Okabe-Ito; never red-vs-green alone without shape/label cues).
