# TheLook E-Commerce: End-to-End Data Engineering Pipeline

An ELT pipeline that moves e-commerce data from **PostgreSQL** to **Amazon S3** and **Snowflake**, models it with **dbt** into a star schema, and reports on it in **Power BI**.

![Dashboard](powerbi/screenshots/homepage.png)

## Highlights

- **Incremental extraction** using a `created_at` watermark stored in S3
- **Chunked reads** (50,000 rows) written to Snappy-compressed **Parquet**, partitioned by load date
- **Row-count validation** of each Parquet file before the watermark advances
- **13 dbt models** across staging, intermediate and marts layers
- **23 dbt data tests** (`unique`, `not_null`), all passing on the latest logged test run
- **181,759 order items**, 100,000 customers and 29,120 products in the marts

## Architecture

```mermaid
flowchart LR
    A[CSV files] --> B[(PostgreSQL 16<br/>Docker)]
    B -->|Python extract| C[(Amazon S3<br/>Parquet, raw zone)]
    C --> D[(Snowflake<br/>RAW)]
    D -->|dbt| E[Staging → Intermediate → Marts]
    E --> F[Power BI]
```

## Tech Stack

| Layer | Tools |
|---|---|
| Source database | PostgreSQL 16, Docker Compose |
| Ingestion | Python, pandas, SQLAlchemy, PyArrow, boto3 |
| Data lake | Amazon S3 |
| Warehouse | Snowflake |
| Transformation and testing | dbt |
| Visualisation | Power BI |

## Pipeline Details

### 1. Ingestion (`data_pipeline/extract.py`)

| Tables | Load strategy |
|---|---|
| `users`, `orders`, `order_items`, `inventory_items` | Incremental on `created_at` |
| `products`, `distribution_centers` | One-time full load |

Files are written to:

```
s3://<bucket>/raw/<table>/load_date=YYYY-MM-DD/<file>.parquet
s3://<bucket>/metadata/watermark.json
```

### 2. Transformation (`thelook_dbt/`)

| Layer | Materialisation | Purpose |
|---|---|---|
| Staging | View | Select and rename source columns |
| Intermediate | View | Deduplicate users, join entities, flag unmatched keys |
| Marts | Table | Analytics-ready fact and dimension tables |

### 3. Data Model

`fact_order_items` has **one row per order item**.

```mermaid
erDiagram
    dim_customers ||--o{ fact_order_items : user_id
    dim_products ||--o{ fact_order_items : product_id
    dim_distribution_centers ||--o{ fact_order_items : distribution_center_id
```

## Dashboard

| Total Revenue | Orders | Customers | Avg. Order Value | Profit Margin | Return Rate |
|---|---|---|---|---|---|
| $10.83M | 125K | 80K | $86.46 | 51.90% | 10.03% |

The dashboard covers monthly revenue trend, top 10 products, and revenue by category, department and country, with date, category and country filters.

| Category filter | Country filter |
|---|---|
| ![Category](powerbi/screenshots/category_filtered.png) | ![Country](powerbi/screenshots/country_filtered.png) |

## Getting Started

<details>
<summary>Setup instructions (click to expand)</summary>

### Prerequisites

Python 3, Docker, an AWS account with an S3 bucket, a Snowflake account and Power BI Desktop.

### 1. Clone and install

```bash
git clone https://github.com/<your-username>/thelook-e-commerce.git
cd thelook-e-commerce
python -m venv .venv
source .venv/bin/activate      # Windows: .venv\Scripts\activate
pip install -r requirements.txt
```

### 2. Start the source database

Download the TheLook e-commerce CSV files into `data/`, then:

```bash
mkdir -p init
cp sql/01_init.sql init/
docker compose up -d
```

### 3. Configure environment

Create a `.env` file in the project root (never commit it):

```env
DB_USER=admin
DB_PASSWORD=admin123
DB_HOST=localhost
DB_PORT=5432
DB_NAME=thelook_source
BUCKET=your-bucket-name
```

Configure AWS credentials with `aws configure` or environment variables. The database password above is for local development only.

### 4. Extract to S3

```bash
python data_pipeline/extract.py
```

### 5. Load into Snowflake

Run the scripts in [`sql/snowflake/`](sql/snowflake/) in order (01 to 06). They set up the database, S3 integration, stage and RAW tables, load the Parquet files with `COPY INTO`, and validate the result.

### 6. Run dbt

Add a `thelook_dbt` profile to `~/.dbt/profiles.yml`:

```yaml
thelook_dbt:
  target: dev
  outputs:
    dev:
      type: snowflake
      account: <account>
      user: <user>
      password: <password>
      role: <role>
      warehouse: <warehouse>
      database: THELOOK_DB
      schema: ANALYTICS
      threads: 1
```

```bash
cd thelook_dbt
dbt run
dbt test
```

### 7. Open the dashboard

Open `powerbi/thelook-ecommerce.pbix` in Power BI Desktop and point it to your Snowflake account.

</details>

## Project Structure

```
thelook-e-commerce/
├── data_pipeline/extract.py   # PostgreSQL → S3
├── sql/01_init.sql            # Source schema and CSV load
├── sql/snowflake/             # Warehouse setup, load and validation
├── thelook_dbt/models/        # staging, intermediate, marts
├── powerbi/                   # Report and screenshots
├── docker-compose.yml
└── requirements.txt
```

## Limitations and Next Steps

- **Updates are not captured.** The `created_at` watermark picks up new rows only, so later status changes (shipped, returned, sold) are missed. Next: CDC or an `updated_at` watermark with `MERGE`.
- **Automate the Snowflake load** with Snowpipe or a scheduled task.
- **Add orchestration** with Airflow.
- **Use incremental dbt models** for the fact table.
- **Standardise country names** (for example, `Spain` / `España` and `Germany` / `Deutschland` appear separately).
- **Add relationship tests** and CI for dbt.
