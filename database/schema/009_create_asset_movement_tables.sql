-- OpsIntel BI — Phase 5 Asset Movement

CREATE TABLE IF NOT EXISTS raw.asset_movements (
    asset_movement_id TEXT,
    asset_id TEXT,
    movement_timestamp TIMESTAMP,
    origin_location_id TEXT,
    destination_location_id TEXT,
    movement_type TEXT,
    previous_status TEXT,
    new_status TEXT,
    related_shipment_id TEXT
);

CREATE TABLE IF NOT EXISTS analytics.fact_asset_movement (
    asset_movement_key BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    asset_movement_id TEXT NOT NULL UNIQUE,

    movement_date_key INTEGER NOT NULL DEFAULT 0,
    movement_timestamp TIMESTAMP,

    asset_key INTEGER NOT NULL DEFAULT 0,
    origin_location_key INTEGER NOT NULL DEFAULT 0,
    destination_location_key INTEGER NOT NULL DEFAULT 0,

    related_shipment_id TEXT,
    movement_type TEXT,
    previous_status TEXT,
    new_status TEXT,

    movement_count INTEGER NOT NULL DEFAULT 1
        CHECK (movement_count = 1),

    CONSTRAINT fk_movement_date
        FOREIGN KEY (movement_date_key)
        REFERENCES analytics.dim_date(date_key),

    CONSTRAINT fk_movement_asset
        FOREIGN KEY (asset_key)
        REFERENCES analytics.dim_asset(asset_key),

    CONSTRAINT fk_movement_origin
        FOREIGN KEY (origin_location_key)
        REFERENCES analytics.dim_location(location_key),

    CONSTRAINT fk_movement_destination
        FOREIGN KEY (destination_location_key)
        REFERENCES analytics.dim_location(location_key)
);

CREATE INDEX IF NOT EXISTS idx_fact_movement_asset
    ON analytics.fact_asset_movement (asset_key);

CREATE INDEX IF NOT EXISTS idx_fact_movement_date
    ON analytics.fact_asset_movement (movement_date_key);

CREATE INDEX IF NOT EXISTS idx_fact_movement_shipment
    ON analytics.fact_asset_movement (related_shipment_id);