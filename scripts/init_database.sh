#!/usr/bin/env bash

set -euo pipefail

echo "Starting OpsIntel BI database initialization..."

docker compose up -d

echo "Waiting for PostgreSQL..."

until docker compose exec -T postgres \
  pg_isready -U opsintel -d opsintel > /dev/null 2>&1
do
  sleep 1
done

echo "PostgreSQL is ready."

echo "Creating schemas..."
docker compose exec -T postgres \
  psql -v ON_ERROR_STOP=1 -U opsintel -d opsintel \
  < database/schema/001_create_schemas.sql

echo "Creating raw tables..."
docker compose exec -T postgres \
  psql -v ON_ERROR_STOP=1 -U opsintel -d opsintel \
  < database/schema/002_create_raw_tables.sql

echo "Creating staging tables..."
docker compose exec -T postgres \
  psql -v ON_ERROR_STOP=1 -U opsintel -d opsintel \
  < database/schema/003_create_staging_tables.sql

echo "Applying staging constraints and indexes..."
docker compose exec -T postgres \
  psql -v ON_ERROR_STOP=1 -U opsintel -d opsintel \
  < database/schema/004_add_staging_constraints_indexes.sql

echo "Creating analytical dimension tables..."
docker compose exec -T postgres \
  psql -v ON_ERROR_STOP=1 -U opsintel -d opsintel \
  < database/schema/005_create_dimensions.sql

echo "Creating reference tables..."
docker compose exec -T postgres \
  psql -v ON_ERROR_STOP=1 -U opsintel -d opsintel \
  < database/schema/006_create_reference_tables.sql

echo "Creating shipment fact table..."
docker compose exec -T postgres \
  psql -v ON_ERROR_STOP=1 -U opsintel -d opsintel \
  < database/schema/007_create_fact_shipment.sql

echo "Creating transportation cost fact table..."
docker compose exec -T postgres \
  psql -v ON_ERROR_STOP=1 -U opsintel -d opsintel \
  < database/schema/008_create_fact_transportation_cost.sql

echo "Creating operational exception tables..."
docker compose exec -T postgres \
  psql -v ON_ERROR_STOP=1 -U opsintel -d opsintel \
  < database/schema/011_create_operational_exception_tables.sql

echo "Creating asset movement tables..."
docker compose exec -T postgres \
  psql -v ON_ERROR_STOP=1 -U opsintel -d opsintel \
  < database/schema/009_create_asset_movement_tables.sql

echo "Creating transportation budget tables..."
docker compose exec -T postgres \
  psql -v ON_ERROR_STOP=1 -U opsintel -d opsintel \
  < database/schema/010_create_transportation_budget_tables.sql

echo "Clearing raw tables..."
docker compose exec -T postgres \
  psql -v ON_ERROR_STOP=1 -U opsintel -d opsintel \
  -c "
TRUNCATE TABLE
    raw.transportation_costs,
    raw.transportation_budgets,
    raw.shipments,
    raw.operational_exceptions,
    raw.asset_movements,
    raw.reference_regions,
    raw.reference_locations,
    raw.reference_customers,
    raw.reference_carriers,
    raw.reference_routes,
    raw.reference_assets;"

echo "Loading raw shipments..."
docker compose exec -T postgres \
  psql -v ON_ERROR_STOP=1 -U opsintel -d opsintel \
  -c "\copy raw.shipments FROM STDIN WITH (FORMAT csv, HEADER true)" \
  < data/raw/shipments.csv

echo "Loading raw transportation costs..."
docker compose exec -T postgres \
  psql -v ON_ERROR_STOP=1 -U opsintel -d opsintel \
  -c "\copy raw.transportation_costs FROM STDIN WITH (FORMAT csv, HEADER true)" \
  < data/raw/transportation_costs.csv

echo "Loading cleaned staging shipments..."
docker compose exec -T postgres \
  psql -v ON_ERROR_STOP=1 -U opsintel -d opsintel \
  < sql/staging/load_shipments_clean.sql

echo "Loading cleaned staging transportation costs..."
docker compose exec -T postgres \
  psql -v ON_ERROR_STOP=1 -U opsintel -d opsintel \
  < sql/staging/load_transportation_costs_clean.sql

echo "Loading reference regions..."
docker compose exec -T postgres \
  psql -v ON_ERROR_STOP=1 -U opsintel -d opsintel \
  -c "\copy raw.reference_regions FROM STDIN WITH (FORMAT csv, HEADER true)" \
  < data/generated/regions.csv

echo "Loading reference locations..."
docker compose exec -T postgres \
  psql -v ON_ERROR_STOP=1 -U opsintel -d opsintel \
  -c "\copy raw.reference_locations FROM STDIN WITH (FORMAT csv, HEADER true)" \
  < data/generated/locations.csv

echo "Loading reference customers..."
docker compose exec -T postgres \
  psql -v ON_ERROR_STOP=1 -U opsintel -d opsintel \
  -c "\copy raw.reference_customers FROM STDIN WITH (FORMAT csv, HEADER true)" \
  < data/generated/customers.csv

echo "Loading reference carriers..."
docker compose exec -T postgres \
  psql -v ON_ERROR_STOP=1 -U opsintel -d opsintel \
  -c "\copy raw.reference_carriers FROM STDIN WITH (FORMAT csv, HEADER true)" \
  < data/generated/carriers.csv

echo "Loading reference routes..."
docker compose exec -T postgres \
  psql -v ON_ERROR_STOP=1 -U opsintel -d opsintel \
  -c "\copy raw.reference_routes FROM STDIN WITH (FORMAT csv, HEADER true)" \
  < data/generated/routes.csv

echo "Loading reference assets..."
docker compose exec -T postgres \
  psql -v ON_ERROR_STOP=1 -U opsintel -d opsintel \
  -c "\copy raw.reference_assets FROM STDIN WITH (FORMAT csv, HEADER true)" \
  < data/generated/assets.csv

echo "Loading transportation budgets..."
docker compose exec -T postgres \
  psql -v ON_ERROR_STOP=1 -U opsintel -d opsintel \
  -c "\copy raw.transportation_budgets FROM STDIN WITH (FORMAT csv, HEADER true)" \
  < data/generated/transportation_budgets.csv

echo "Loading asset movements..."
docker compose exec -T postgres \
  psql -v ON_ERROR_STOP=1 -U opsintel -d opsintel \
  -c "\copy raw.asset_movements FROM STDIN WITH (FORMAT csv, HEADER true)" \
  < data/generated/asset_movements.csv

echo "Loading operational exceptions..."
docker compose exec -T postgres \
  psql -v ON_ERROR_STOP=1 -U opsintel -d opsintel \
  -c "\copy raw.operational_exceptions FROM STDIN WITH (FORMAT csv, HEADER true)" \
  < data/generated/operational_exceptions.csv

echo "Loading analytical dimensions..."
docker compose exec -T postgres \
  psql -v ON_ERROR_STOP=1 -U opsintel -d opsintel \
  < sql/transformations/load_dimensions.sql

echo "Loading transportation budget fact..."
docker compose exec -T postgres \
  psql -v ON_ERROR_STOP=1 -U opsintel -d opsintel \
  < sql/transformations/load_fact_transportation_budget.sql

echo "Loading shipment fact..."
docker compose exec -T postgres \
  psql -v ON_ERROR_STOP=1 -U opsintel -d opsintel \
  < sql/transformations/load_fact_shipment.sql

echo "Loading transportation cost fact..."
docker compose exec -T postgres \
  psql -v ON_ERROR_STOP=1 -U opsintel -d opsintel \
  < sql/transformations/load_fact_transportation_cost.sql

echo "Loading asset movement fact..."
docker compose exec -T postgres \
  psql -v ON_ERROR_STOP=1 -U opsintel -d opsintel \
  < sql/transformations/load_fact_asset_movement.sql

echo "Loading operational exception fact..."
docker compose exec -T postgres \
  psql -v ON_ERROR_STOP=1 -U opsintel -d opsintel \
  < sql/transformations/load_fact_operational_exception.sql

echo "Running raw validation summary..."
docker compose exec -T postgres \
  psql -v ON_ERROR_STOP=1 -U opsintel -d opsintel \
  < sql/validation/raw_quality_summary.sql

echo "Database initialization complete."