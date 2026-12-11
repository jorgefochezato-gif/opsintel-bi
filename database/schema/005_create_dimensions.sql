CREATE TABLE IF NOT EXISTS analytics.dim_date (
    date_key INTEGER PRIMARY KEY,
    full_date DATE UNIQUE,
    year INTEGER,
    quarter_number INTEGER,
    quarter_name TEXT,
    month_number INTEGER,
    month_name TEXT,
    month_short_name TEXT,
    year_month TEXT,
    week_of_year INTEGER,
    day_of_month INTEGER,
    day_of_week_number INTEGER,
    day_of_week_name TEXT,
    is_weekend BOOLEAN
);

CREATE TABLE IF NOT EXISTS analytics.dim_region (
    region_key INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    region_id TEXT UNIQUE NOT NULL,
    region_name TEXT NOT NULL
);

CREATE TABLE IF NOT EXISTS analytics.dim_location (
    location_key INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    location_id TEXT UNIQUE NOT NULL,
    location_name TEXT NOT NULL,
    city TEXT,
    country TEXT,
    region_id TEXT,
    region_key INTEGER NOT NULL DEFAULT 0,
    location_type TEXT,
    latitude NUMERIC(9, 6),
    longitude NUMERIC(9, 6),
    is_active BOOLEAN,
    CONSTRAINT fk_dim_location_region
        FOREIGN KEY (region_key)
        REFERENCES analytics.dim_region(region_key)
);

CREATE TABLE IF NOT EXISTS analytics.dim_customer (
    customer_key INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    customer_id TEXT UNIQUE NOT NULL,
    customer_name TEXT NOT NULL,
    customer_segment TEXT,
    region_id TEXT,
    region_key INTEGER NOT NULL DEFAULT 0,
    is_active BOOLEAN,
    created_date DATE,
    inactive_date DATE,
    CONSTRAINT fk_dim_customer_region
        FOREIGN KEY (region_key)
        REFERENCES analytics.dim_region(region_key)
);

CREATE TABLE IF NOT EXISTS analytics.dim_carrier (
    carrier_key INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    carrier_id TEXT UNIQUE NOT NULL,
    carrier_name TEXT NOT NULL,
    transportation_mode TEXT,
    service_profile TEXT,
    primary_region_id TEXT,
    primary_region_key INTEGER NOT NULL DEFAULT 0,
    is_active BOOLEAN,
    CONSTRAINT fk_dim_carrier_region
        FOREIGN KEY (primary_region_key)
        REFERENCES analytics.dim_region(region_key)
);

CREATE TABLE IF NOT EXISTS analytics.dim_route (
    route_key INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    route_id TEXT UNIQUE NOT NULL,
    origin_location_id TEXT,
    origin_location_key INTEGER NOT NULL DEFAULT 0,
    destination_location_id TEXT,
    destination_location_key INTEGER NOT NULL DEFAULT 0,
    transportation_mode TEXT,
    distance_km NUMERIC(12, 2),
    expected_transit_days INTEGER,
    is_active BOOLEAN,
    CONSTRAINT fk_dim_route_origin
        FOREIGN KEY (origin_location_key)
        REFERENCES analytics.dim_location(location_key),
    CONSTRAINT fk_dim_route_destination
        FOREIGN KEY (destination_location_key)
        REFERENCES analytics.dim_location(location_key)
);

CREATE TABLE IF NOT EXISTS analytics.dim_asset (
    asset_key INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    asset_id TEXT UNIQUE NOT NULL,
    asset_type TEXT,
    home_location_id TEXT,
    home_location_key INTEGER NOT NULL DEFAULT 0,
    current_location_id TEXT,
    current_location_key INTEGER NOT NULL DEFAULT 0,
    asset_status TEXT,
    created_date DATE,
    retirement_date DATE,
    CONSTRAINT fk_dim_asset_home_location
        FOREIGN KEY (home_location_key)
        REFERENCES analytics.dim_location(location_key),
    CONSTRAINT fk_dim_asset_current_location
        FOREIGN KEY (current_location_key)
        REFERENCES analytics.dim_location(location_key)
);