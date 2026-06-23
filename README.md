# Quick Commerce Analytics — DBT + DuckDB

> **End-to-end data transformation pipeline for a quick commerce delivery platform.**  
> Built with DBT + DuckDB. Covers order analytics, customer LTV, product performance, and last-mile SLA tracking.

---

## Project Overview

This project models a Quick Commerce analytics platform — inspired by real-world hyperlocal delivery data (similar to Dunzo, Blinkit, Swiggy Instamart).

It demonstrates production-grade DBT practices:
- Modular SQL with staging and mart layers
- Source freshness checks and data quality tests
- Business logic in reusable, documented models
- SLA monitoring and customer segmentation logic

---

## Data Model

```
RAW (Seeds)              STAGING (Views)           MARTS (Tables)
─────────────────────    ──────────────────────    ──────────────────────────
raw_orders          →    stg_orders           →    orders_summary
raw_customers       →    stg_customers        →    customer_metrics
raw_products        →    stg_products         →    product_performance
raw_riders          →    stg_riders           →    delivery_sla_analysis
```

### Staging Layer
Cleans and standardises raw data:
- Normalises text fields (lowercase, trim)
- Casts data types correctly
- Adds derived flags (`is_delivered`, `is_sla_breach`, `order_time_slot`)

### Mart Layer
Business-level aggregations:
| Model | Description |
|---|---|
| `orders_summary` | Order-level fact table joining all dimensions |
| `customer_metrics` | Customer LTV, revenue, cancellation rate, delivery performance |
| `product_performance` | Sales volume, revenue contribution, demand rank per category |
| `delivery_sla_analysis` | Monthly SLA breach rate by city with health classification |

---

## Key Business Logic

**SLA Threshold:** 45 minutes  
Orders with `delivery_time_mins > 45` are flagged as `is_sla_breach = true`

**SLA Health Classification:**
| Status | Breach Rate |
|---|---|
| Healthy | < 5% |
| Warning | 5% – 15% |
| At Risk | 15% – 30% |
| Critical | > 30% |

**Customer LTV Tiers:**
| Tier | Total Revenue |
|---|---|
| High Value | ≥ ₹5,000 |
| Mid Value | ₹2,000 – ₹4,999 |
| Low Value | < ₹2,000 |

---

## Setup & Usage

### Prerequisites
- Python 3.9+
- pip

### Installation

```bash
# Clone the repo
git clone https://github.com/Mahieee/dbt-quickcommerce-analytics.git
cd dbt-quickcommerce-analytics

# Install dependencies
pip install -r requirements.txt

# Copy profiles.yml to your DBT home directory
cp profiles.yml ~/.dbt/profiles.yml
```

### Run the Pipeline

```bash
# Step 1 — Generate seed CSV data
python generate_seeds.py

# Step 2 — Load seed data into DuckDB
dbt seed

# Step 3 — Run all models (staging + marts)
dbt run

# Step 4 — Run all data quality tests
dbt test

# Step 5 — Generate and serve documentation
dbt docs generate
dbt docs serve
```

### Run Individual Models

```bash
# Run only staging layer
dbt run --select staging

# Run only marts layer
dbt run --select marts

# Run a specific model
dbt run --select delivery_sla_analysis

# Test a specific model
dbt test --select stg_orders
```

---

## Project Structure

```
dbt-quickcommerce-analytics/
├── dbt_project.yml              # Project configuration
├── profiles.yml                 # DuckDB connection config
├── requirements.txt
├── generate_seeds.py            # Seed data generator
│
├── seeds/                       # Raw CSV data (200 orders, 50 customers, 20 products, 15 riders)
│   ├── raw_orders.csv
│   ├── raw_customers.csv
│   ├── raw_products.csv
│   └── raw_riders.csv
│
├── models/
│   ├── sources.yml              # Source definitions
│   ├── staging/                 # Cleaning layer (materialised as views)
│   │   ├── schema.yml
│   │   ├── stg_orders.sql
│   │   ├── stg_customers.sql
│   │   ├── stg_products.sql
│   │   └── stg_riders.sql
│   └── marts/                   # Business layer (materialised as tables)
│       ├── schema.yml
│       ├── orders_summary.sql
│       ├── customer_metrics.sql
│       ├── product_performance.sql
│       └── delivery_sla_analysis.sql
│
└── analyses/
    └── executive_kpis.sql       # Top-level KPI query for dashboards
```

---

## Tests Implemented

| Test Type | Models Covered |
|---|---|
| `unique` | All primary keys (order_id, customer_id, product_id, rider_id) |
| `not_null` | All key fields across staging and mart layers |
| `accepted_values` | status, segment, price_tier, ltv_tier, sla_status, performance_tier |

Run all tests:
```bash
dbt test
```

---

## Tech Stack

| Tool | Purpose |
|---|---|
| **DBT Core** | Data transformation and modelling |
| **DuckDB** | Local analytics database (no server needed) |
| **Python** | Seed data generation |
| **SQL** | All transformation logic |

---

## Author

**Eswar Mahendra Jakkamsetti**  
Data Analyst | Berlin, Germany  
[linkedin.com/in/mahendrajak/](https://www.linkedin.com/in/mahendrajak/) · [github.com/Mahieee](https://github.com/Mahieee)

---

## License

MIT License — free to use and adapt.
