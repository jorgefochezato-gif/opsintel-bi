-- OpsIntel BI
-- Load FactOperationalException.
-- Preserve null business references and unresolved exceptions.

TRUNCATE TABLE analytics.fact_operational_exception
RESTART IDENTITY;

INSERT INTO analytics.fact_operational_exception (
    exception_id,
    exception_date_key,
    resolution_date_key,
    customer_key,
    carrier_key,
    route_key,
    asset_key,
    location_key,
    shipment_id,
    asset_id,
    exception_type,
    severity,
    description,
    resolved_flag,
    resolution_days,
    exception_count
)
SELECT
    e.exception_id,

    COALESCE(exception_date.date_key, 0),
    COALESCE(resolution_date.date_key, 0),

    COALESCE(customer.customer_key, 0),
    COALESCE(carrier.carrier_key, 0),
    COALESCE(route.route_key, 0),
    COALESCE(asset.asset_key, 0),
    COALESCE(location.location_key, 0),

    e.shipment_id,
    e.asset_id,

    e.exception_type,
    e.severity,
    e.description,
    e.resolved_flag,

    CASE
        WHEN e.resolved_flag = TRUE
         AND e.resolution_date IS NOT NULL
         AND e.exception_date IS NOT NULL
        THEN e.resolution_date - e.exception_date
        ELSE NULL
    END AS resolution_days,

    1

FROM raw.operational_exceptions AS e

LEFT JOIN analytics.dim_date AS exception_date
    ON exception_date.full_date = e.exception_date

LEFT JOIN analytics.dim_date AS resolution_date
    ON resolution_date.full_date = e.resolution_date

LEFT JOIN analytics.dim_customer AS customer
    ON customer.customer_id = e.customer_id

LEFT JOIN analytics.dim_carrier AS carrier
    ON carrier.carrier_id = e.carrier_id

LEFT JOIN analytics.dim_route AS route
    ON route.route_id = e.route_id

LEFT JOIN analytics.dim_asset AS asset
    ON asset.asset_id = e.asset_id

LEFT JOIN analytics.dim_location AS location
    ON location.location_id = e.location_id

ORDER BY e.exception_id;