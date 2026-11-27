\# Customer Health Analytics Pipeline (`dbt` + DuckDB)



A modular, governed `dbt` (data build tool) transformation pipeline that converts raw SaaS subscription and support ticket logs into an executive-ready \*\*Customer Health Mart\*\*, enforced by automated data quality gates.



\---



\## Business Problem \& Architectural Approach



In growth-stage organizations, executives and AI analytics tools often query raw operational tables directly—leading to inconsistent KPI definitions, duplicate customer records, and silent data drift.



This repository demonstrates a modern, software-engineered analytics workflow designed for lean data teams:

\* \*\*Layered Transformation Architecture:\*\* Separates raw ingestion from business logic using a two-tier \*\*Staging → Mart\*\* pattern (`staging` materialized as lightweight SQL views; `marts` materialized as performant physical tables).

\* \*\*Automated Data Governance:\*\* Enforces schema contracts (`unique`, `not\_null`, and `accepted\_values` tests) to catch upstream anomalies before metrics reach BI dashboards or downstream LLM agents.

\* \*\*Cloud-Portable SQL:\*\* Built locally with `dbt-duckdb` for zero-cost development, using standard ANSI SQL and `dbt` Jinja macros (`{{ source() }}`, `{{ ref() }}`) that migrate seamlessly to \*\*Snowflake\*\* or \*\*Databricks\*\*.



\---



\## Data Lineage \& Architecture



```text

\[Raw Tables: subscriptions, support\_tickets]

&#x20;                    │

&#x20;                    ▼  (Source Definitions \& Standardized Views)

&#x20; \[Staging: stg\_subscriptions, stg\_support\_tickets]

&#x20;                    │

&#x20;                    ▼  (Business Logic, Joins \& KPI Aggregations)

&#x20;       \[Mart: mart\_customer\_health] ──► Automated dbt Quality Tests

```



\### Key Models

\* \*\*`stg\_subscriptions` (View):\*\* Standardizes account status labels, handles null churn reasons, and calculates Annual Recurring Revenue (`ARR = MRR \* 12`).

\* \*\*`stg\_support\_tickets` (View):\*\* Normalizes ticket metadata and flags `Critical` priority escalations for executive risk tracking.

\* \*\*`mart\_customer\_health` (Table):\*\* Joins subscription revenue with aggregated support ticket metrics (`total\_tickets`, `critical\_tickets`, `avg\_resolution\_hours`, `avg\_csat\_score`) at the `customer\_id` grain.



\---



\## Quickstart Guide



\### 1. Clone the Repository \& Set Up Environment

```bash

git clone https://github.com

cd customer-health-dbt



python -m venv venv

\# Windows:

venv\\Scripts\\activate

\# Mac/Linux:

source venv/bin/activate



pip install dbt-duckdb pandas

```



\### 2. Configure Local Profile

Ensure your `\~/.dbt/profiles.yml` points the `customer\_health` profile to your local DuckDB database path:

```yaml

customer\_health:

&#x20; outputs:

&#x20;   dev:

&#x20;     type: duckdb

&#x20;     path: 'business\_data.duckdb'

&#x20; target: dev

```



\### 3. Build Models \& Run Governance Tests

```bash

cd customer\_health

dbt debug   # Verify database connection

dbt run     # Materialize staging views and customer health mart table

dbt test    # Execute automated data quality assertions

```



\---



\## Repository Structure

```text

├── customer\_health/

│   ├── models/

│   │   ├── sources.yml                        # Raw table declarations

│   │   ├── staging/

│   │   │   ├── stg\_subscriptions.sql          # Revenue \& churn standardization

│   │   │   └── stg\_support\_tickets.sql        # Support escalation standardization

│   │   └── marts/

│   │       ├── mart\_customer\_health.sql       # Executive customer health table

│   │       └── schema.yml                     # Automated dbt quality tests

│   └── dbt\_project.yml                        # Materialization \& project config

├── .gitignore

└── README.md

```



\---



\## Next Steps \& Integration

\* \*\*Semantic Layer for AI:\*\* Connect this governed `mart\_customer\_health` table and `dbt` `manifest.json` directly into the \[Executive Data Assistant](https://github.com) Text-to-SQL application so natural-language queries pull exclusively from certified metrics.

\* \*\*CI/CD Automation:\*\* Add a GitHub Actions workflow to run `dbt build` automatically on every pull request.



