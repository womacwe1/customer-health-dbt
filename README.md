# Customer Health Analytics Pipeline (`dbt` + DuckDB)

A modular, governed `dbt` (data build tool) transformation pipeline that converts raw SaaS subscription and support ticket logs into an executive-ready **Customer Health Mart**, enforced by automated data quality gates.

---

## Business Problem & Architectural Approach

In growth-stage organizations, executives and AI analytics tools often query raw operational tables directly—leading to inconsistent KPI definitions, duplicate customer records, and silent data drift.

This repository demonstrates a modern, software-engineered analytics workflow designed for lean data teams:
* **Layered Transformation Architecture:** Separates raw ingestion from business logic using a two-tier **Staging → Mart** pattern (`staging` materialized as lightweight SQL views; `marts` materialized as performant physical tables).
* **Automated Data Governance:** Enforces schema contracts (`unique`, `not_null`, and `accepted_values` tests) to catch upstream anomalies before metrics reach BI dashboards or downstream LLM agents.
* **Cloud-Portable SQL:** Built locally with `dbt-duckdb` for zero-cost development, using standard ANSI SQL and `dbt` Jinja macros (`{{ source() }}`, `{{ ref() }}`) that migrate seamlessly to **Snowflake** or **Databricks**.

---

## Data Lineage & Architecture

```text
[Raw Tables: subscriptions, support_tickets]
                     │
                     ▼  (Source Definitions & Standardized Views)
  [Staging: stg_subscriptions, stg_support_tickets]
                     │
                     ▼  (Business Logic, Joins & KPI Aggregations)
        [Mart: mart_customer_health] ──► Automated dbt Quality Tests
```

### Key Models
* **`stg_subscriptions` (View):** Standardizes account status labels, handles null churn reasons, and calculates Annual Recurring Revenue (`ARR = MRR * 12`).
* **`stg_support_tickets` (View):** Normalizes ticket metadata and flags `Critical` priority escalations for executive risk tracking.
* **`mart_customer_health` (Table):** Joins subscription revenue with aggregated support ticket metrics (`total_tickets`, `critical_tickets`, `avg_resolution_hours`, `avg_csat_score`) at the `customer_id` grain.

---

## Quickstart Guide

### 1. Clone both repositories side by side
```bash
git clone https://github.com/womacwe1/customer-health-dbt.git
git clone https://github.com/womacwe1/exec-data-chat.git
cd customer-health-dbt

python -m venv venv
# Windows:
venv\Scripts\activate
# Mac/Linux:
source venv/bin/activate

pip install dbt-duckdb pandas
```

### 2. Create the raw tables
The raw `subscriptions` and `support_tickets` tables come from the assistant repo's seed script:
```bash
cd ../exec-data-chat
pip install duckdb pandas
python setup_db.py
cd ../customer-health-dbt
```

### 3. Build models and run governance tests
`customer_health/profiles.yml` points dbt at `../../exec-data-chat/business_data.duckdb` (the file the assistant reads). To use another location, set `DUCKDB_PATH` first.
```bash
cd customer_health
dbt debug   # Verify database connection
dbt run     # Materialize staging views and the customer health mart table
dbt test    # Execute automated data quality assertions
```
Close the Streamlit app before running dbt: DuckDB allows only one writer at a time.

---

## Repository Structure
```text
├── customer_health/
│   ├── models/
│   │   ├── sources.yml                        # Raw table declarations
│   │   ├── staging/
│   │   │   ├── stg_subscriptions.sql          # Revenue & churn standardization
│   │   │   └── stg_support_tickets.sql        # Support escalation standardization
│   │   └── marts/
│   │       ├── mart_customer_health.sql       # Executive customer health table
│   │       └── schema.yml                     # Automated dbt quality tests
│   ├── profiles.yml                           # Local DuckDB connection
│   └── dbt_project.yml                        # Materialization & project config
├── .gitignore
└── README.md
```

---

## Next Steps & Integration
* **Semantic Layer for AI:** Connect this governed `mart_customer_health` table and `dbt` `manifest.json` directly into the [Executive Data Assistant](https://github.com/womacwe1/exec-data-chat) Text-to-SQL application so natural-language queries pull exclusively from certified metrics.
