-- OpsIntel BI
-- Phase 5 dimensional model loading
--
-- Load order matters because several dimensions depend on
-- previously loaded conformed dimensions.

-- =========================================================
-- Reset dimensions
-- =========================================================

-- Reset downstream fact data before rebuilding dimensions.
-- FactShipment will be reloaded after all dimensions are rebuilt.

TRUNCATE TABLE
    analytics.fact_operational_exception,
    analytics.fact_transportation_budget,
    analytics.fact_asset_movement,
    analytics.fact_transportation_cost,
    analytics.fact_shipment,
    analytics.dim_asset,
    analytics.dim_route,
    analytics.dim_carrier,
    analytics.dim_customer,
    analytics.dim_location,
    analytics.dim_region,
    analytics.dim_date
RESTART IDENTITY;


-- =========================================================
-- DimDate
-- =========================================================

-- Unknown date member.
INSERT INTO analytics.dim_date (
    date_key,
    full_date,
    year,
    quarter_number,
    quarter_name,
    month_number,
    month_name,
    month_short_name,
    year_month,
    week_of_year,
    day_of_month,
    day_of_week_number,
    day_of_week_name,
    is_weekend
)
VALUES (
    0,
    NULL,
    NULL,
    NULL,
    'Unknown',
    NULL,
    'Unknown',
    'UNK',
    'Unknown',
    NULL,
    NULL,
    NULL,
    'Unknown',
    FALSE
);

-- Calendar coverage extends through the end of 2026 so that
-- shipment, delivery, resolution, and other analytical dates
-- occurring shortly after the source reporting period remain covered.
INSERT INTO analytics.dim_date (
    date_key,
    full_date,
    year,
    quarter_number,
    quarter_name,
    month_number,
    month_name,
    month_short_name,
    year_month,
    week_of_year,
    day_of_month,
    day_of_week_number,
    day_of_week_name,
    is_weekend
)
SELECT
    TO_CHAR(calendar_date, 'YYYYMMDD')::INTEGER AS date_key,
    calendar_date AS full_date,
    EXTRACT(YEAR FROM calendar_date)::INTEGER AS year,
    EXTRACT(QUARTER FROM calendar_date)::INTEGER AS quarter_number,
    'Q' || EXTRACT(QUARTER FROM calendar_date)::INTEGER AS quarter_name,
    EXTRACT(MONTH FROM calendar_date)::INTEGER AS month_number,
    TO_CHAR(calendar_date, 'FMMonth') AS month_name,
    TO_CHAR(calendar_date, 'Mon') AS month_short_name,
    TO_CHAR(calendar_date, 'YYYY-MM') AS year_month,
    EXTRACT(WEEK FROM calendar_date)::INTEGER AS week_of_year,
    EXTRACT(DAY FROM calendar_date)::INTEGER AS day_of_month,
    EXTRACT(ISODOW FROM calendar_date)::INTEGER AS day_of_week_number,
    TO_CHAR(calendar_date, 'FMDay') AS day_of_week_name,
    EXTRACT(ISODOW FROM calendar_date) IN (6, 7) AS is_weekend
FROM GENERATE_SERIES(
    DATE '2024-01-01',
    DATE '2026-12-31',
    INTERVAL '1 day'
) AS dates(calendar_date);


-- =========================================================
-- DimRegion
-- =========================================================

INSERT INTO analytics.dim_region (
    region_key,
    region_id,
    region_name
)
OVERRIDING SYSTEM VALUE
VALUES (
    0,
    'UNKNOWN',
    'Unknown'
);

INSERT INTO analytics.dim_region (
    region_id,
    region_name
)
SELECT
    region_id,
    region_name
FROM raw.reference_regions
ORDER BY region_id;


-- =========================================================
-- DimLocation
-- =========================================================

INSERT INTO analytics.dim_location (
    location_key,
    location_id,
    location_name,
    city,
    country,
    region_id,
    region_key,
    location_type,
    latitude,
    longitude,
    is_active
)
OVERRIDING SYSTEM VALUE
VALUES (
    0,
    'UNKNOWN',
    'Unknown',
    NULL,
    NULL,
    NULL,
    0,
    NULL,
    NULL,
    NULL,
    FALSE
);

INSERT INTO analytics.dim_location (
    location_id,
    location_name,
    city,
    country,
    region_id,
    region_key,
    location_type,
    latitude,
    longitude,
    is_active
)
SELECT
    l.location_id,
    l.location_name,
    l.city,
    l.country,
    l.region_id,
    COALESCE(r.region_key, 0),
    l.location_type,
    l.latitude,
    l.longitude,
    l.active_flag
FROM raw.reference_locations AS l
LEFT JOIN analytics.dim_region AS r
    ON r.region_id = l.region_id
ORDER BY l.location_id;


-- =========================================================
-- DimCustomer
-- =========================================================

INSERT INTO analytics.dim_customer (
    customer_key,
    customer_id,
    customer_name,
    customer_segment,
    region_id,
    region_key,
    is_active,
    created_date,
    inactive_date
)
OVERRIDING SYSTEM VALUE
VALUES (
    0,
    'UNKNOWN',
    'Unknown',
    NULL,
    NULL,
    0,
    FALSE,
    NULL,
    NULL
);

INSERT INTO analytics.dim_customer (
    customer_id,
    customer_name,
    customer_segment,
    region_id,
    region_key,
    is_active,
    created_date,
    inactive_date
)
SELECT
    c.customer_id,
    c.customer_name,
    c.customer_segment,
    c.region_id,
    COALESCE(r.region_key, 0),
    UPPER(c.customer_status) = 'ACTIVE',
    c.created_date,
    c.inactive_date
FROM raw.reference_customers AS c
LEFT JOIN analytics.dim_region AS r
    ON r.region_id = c.region_id
ORDER BY c.customer_id;


-- =========================================================
-- DimCarrier
-- =========================================================

INSERT INTO analytics.dim_carrier (
    carrier_key,
    carrier_id,
    carrier_name,
    transportation_mode,
    service_profile,
    primary_region_id,
    primary_region_key,
    is_active
)
OVERRIDING SYSTEM VALUE
VALUES (
    0,
    'UNKNOWN',
    'Unknown',
    NULL,
    NULL,
    NULL,
    0,
    FALSE
);

INSERT INTO analytics.dim_carrier (
    carrier_id,
    carrier_name,
    transportation_mode,
    service_profile,
    primary_region_id,
    primary_region_key,
    is_active
)
SELECT
    c.carrier_id,
    c.carrier_name,
    c.transportation_mode,
    c.service_profile,
    c.primary_region_id,
    COALESCE(r.region_key, 0),
    UPPER(c.carrier_status) = 'ACTIVE'
FROM raw.reference_carriers AS c
LEFT JOIN analytics.dim_region AS r
    ON r.region_id = c.primary_region_id
ORDER BY c.carrier_id;


-- =========================================================
-- DimRoute
-- =========================================================

INSERT INTO analytics.dim_route (
    route_key,
    route_id,
    origin_location_id,
    origin_location_key,
    destination_location_id,
    destination_location_key,
    transportation_mode,
    distance_km,
    expected_transit_days,
    is_active
)
OVERRIDING SYSTEM VALUE
VALUES (
    0,
    'UNKNOWN',
    NULL,
    0,
    NULL,
    0,
    NULL,
    NULL,
    NULL,
    FALSE
);

INSERT INTO analytics.dim_route (
    route_id,
    origin_location_id,
    origin_location_key,
    destination_location_id,
    destination_location_key,
    transportation_mode,
    distance_km,
    expected_transit_days,
    is_active
)
SELECT
    r.route_id,
    r.origin_location_id,
    COALESCE(origin.location_key, 0),
    r.destination_location_id,
    COALESCE(destination.location_key, 0),
    r.transportation_mode,
    r.distance_km,
    r.expected_transit_days,
    r.active_flag
FROM raw.reference_routes AS r
LEFT JOIN analytics.dim_location AS origin
    ON origin.location_id = r.origin_location_id
LEFT JOIN analytics.dim_location AS destination
    ON destination.location_id = r.destination_location_id
ORDER BY r.route_id;


-- =========================================================
-- DimAsset
-- =========================================================

INSERT INTO analytics.dim_asset (
    asset_key,
    asset_id,
    asset_type,
    home_location_id,
    home_location_key,
    current_location_id,
    current_location_key,
    asset_status,
    created_date,
    retirement_date
)
OVERRIDING SYSTEM VALUE
VALUES (
    0,
    'UNKNOWN',
    NULL,
    NULL,
    0,
    NULL,
    0,
    'UNKNOWN',
    NULL,
    NULL
);

INSERT INTO analytics.dim_asset (
    asset_id,
    asset_type,
    home_location_id,
    home_location_key,
    current_location_id,
    current_location_key,
    asset_status,
    created_date,
    retirement_date
)
SELECT
    a.asset_id,
    a.asset_type,
    a.home_location_id,
    COALESCE(home.location_key, 0),
    a.current_location_id,
    COALESCE(current.location_key, 0),
    a.asset_status,
    a.created_date,
    a.retirement_date
FROM raw.reference_assets AS a
LEFT JOIN analytics.dim_location AS home
    ON home.location_id = a.home_location_id
LEFT JOIN analytics.dim_location AS current
    ON current.location_id = a.current_location_id
ORDER BY a.asset_id;