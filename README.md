# hevo-assignment

Dockerized Postgres (with logical replication enabled) plus a small dbt project (`hevo_dbt/`) that builds a customer-level mart from three raw source tables.

## What’s in this repo (staged)

- **`docker-compose.yml`**: Starts:
  - **Postgres 14** on `localhost:5432` with `wal_level=logical`
  - **Pinggy** container for tunneling (command provided via `.env`)
- **`pg_hba.conf`**: Postgres client auth rules mounted into the container.
- **`hevo_dbt/`**: dbt project with:
  - **Sources**: `raw.raw_customers`, `raw.raw_orders`, `raw.raw_payments` (configured in `hevo_dbt/models/sources.yml`)
  - **Model**: `customers` (customer order + payment summary)
  - **Tests**: schema tests for `customer_id` uniqueness and non-null constraints (see `hevo_dbt/models/schema.yml`)

## Prerequisites

- Docker + Docker Compose
- dbt (Core) installed locally (or run dbt in your own environment)

## Quickstart

### 1) Create a `.env`

Create a `.env` file in the repo root with:

```bash
DB_USER=postgres_user
DB_PASSWORD=your_password
DB_NAME=hevo_db

# Example only. Put your actual pinggy command here.
PINGGY_CMD=pinggy --help
```

### 2) Start Postgres (+ pinggy)

```bash
docker compose up -d
```

Postgres will be available at `localhost:5432`.

### 3) Configure dbt profile

This repo’s dbt project name/profile is `hevo_dbt` (see `hevo_dbt/dbt_project.yml`).

Create (or update) your `~/.dbt/profiles.yml` with a target matching the sources you want to query. Example:

```yaml
hevo_dbt:
  target: dev
  outputs:
    dev:
      type: postgres
      host: localhost
      port: 5432
      user: postgres_user
      password: your_password
      dbname: HEVO_DB
      schema: SAGAR_PUBLIC
```

Notes:

- The dbt sources are currently configured to `database: HEVO_DB` and `schema: SAGAR_PUBLIC` in `hevo_dbt/models/sources.yml`. Update those (or the profile) to match your environment.

### 4) Run dbt

```bash
cd hevo_dbt
dbt debug
dbt build
```

## Model: `customers`

`hevo_dbt/models/customers.sql` produces **one row per customer** with:

- `first_order`: first order date
- `most_recent_order`: most recent order date
- `number_of_orders`: total orders
- `customer_lifetime_value`: sum of payments across all orders

## Security note (pg_hba.conf)

`pg_hba.conf` contains entries that allow broad access (`0.0.0.0/0`) and also includes multiple auth methods (e.g. `trust`, `md5`, `scram-sha-256`). Review and tighten these rules before using this setup outside a local/dev environment.

