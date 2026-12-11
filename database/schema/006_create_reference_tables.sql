CREATE TABLE IF NOT EXISTS raw.reference_regions (
    region_id TEXT,
    region_name TEXT
);

CREATE TABLE IF NOT EXISTS raw.reference_locations (
    location_id TEXT,
    location_name TEXT,
    location_type TEXT,
    city TEXT,
    state_province TEXT,
    country TEXT,
    country_code TEXT,
    region_id TEXT,
    latitude NUMERIC(9, 6),
    longitude NUMERIC(9, 6),
    active_flag BOOLEAN
);

CREATE TABLE IF NOT EXISTS raw.reference_customers (
    customer_id TEXT,
    customer_name TEXT,
    customer_status TEXT,
    customer_segment TEXT,
    region_id TEXT,
    created_date DATE,
    inactive_date DATE
);

CREATE TABLE IF NOT EXISTS raw.reference_carriers (
    carrier_id TEXT,
    carrier_name TEXT,
    carrier_status TEXT,
    transportation_mode TEXT,
    primary_region_id TEXT,
    service_profile TEXT,
    cost_multiplier NUMERIC(8, 4),
    on_time_probability NUMERIC(8, 4),
    transit_time_multiplier NUMERIC(8, 4),
    created_date DATE
);

CREATE TABLE IF NOT EXISTS raw.reference_routes (
    route_id TEXT,
    origin_location_id TEXT,
    destination_location_id TEXT,
    distance_km NUMERIC(12, 2),
    distance_unit TEXT,
    expected_transit_days INTEGER,
    transportation_mode TEXT,
    active_flag BOOLEAN
);

CREATE TABLE IF NOT EXISTS raw.reference_assets (
    asset_id TEXT,
    asset_type TEXT,
    asset_status TEXT,
    home_location_id TEXT,
    current_location_id TEXT,
    created_date DATE,
    retirement_date DATE
);