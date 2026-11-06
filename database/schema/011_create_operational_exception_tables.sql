-- OpsIntel BI
-- Phase 5: Operational exceptions
-- Fact grain: one row per exception event.

CREATE TABLE IF NOT EXISTS raw.operational_exceptions (
    exception_id TEXT,
    exception_type TEXT,
    exception_date DATE,
    severity TEXT,
    shipment_id TEXT,
    asset_id TEXT,
    customer_id TEXT,
    carrier_id TEXT,
    route_id TEXT,
    location_id TEXT,
    description TEXT,
    resolved_flag BOOLEAN,
    resolution_date DATE
);

CREATE TABLE IF NOT EXISTS analytics.fact_operational_exception (
    operational_exception_key BIGINT
        GENERATED ALWAYS AS IDENTITY PRIMARY KEY,

    exception_id TEXT NOT NULL UNIQUE,

    exception_date_key INTEGER NOT NULL DEFAULT 0,
    resolution_date_key INTEGER NOT NULL DEFAULT 0,

    customer_key INTEGER NOT NULL DEFAULT 0,
    carrier_key INTEGER NOT NULL DEFAULT 0,
    route_key INTEGER NOT NULL DEFAULT 0,
    asset_key INTEGER NOT NULL DEFAULT 0,
    location_key INTEGER NOT NULL DEFAULT 0,

    shipment_id TEXT,
    asset_id TEXT,

    exception_type TEXT NOT NULL,
    severity TEXT NOT NULL,
    description TEXT,

    resolved_flag BOOLEAN NOT NULL,
    resolution_days INTEGER,

    exception_count INTEGER NOT NULL DEFAULT 1,

    CONSTRAINT fk_exception_date
        FOREIGN KEY (exception_date_key)
        REFERENCES analytics.dim_date(date_key),

    CONSTRAINT fk_resolution_date
        FOREIGN KEY (resolution_date_key)
        REFERENCES analytics.dim_date(date_key),

    CONSTRAINT fk_exception_customer
        FOREIGN KEY (customer_key)
        REFERENCES analytics.dim_customer(customer_key),

    CONSTRAINT fk_exception_carrier
        FOREIGN KEY (carrier_key)
        REFERENCES analytics.dim_carrier(carrier_key),

    CONSTRAINT fk_exception_route
        FOREIGN KEY (route_key)
        REFERENCES analytics.dim_route(route_key),

    CONSTRAINT fk_exception_asset
        FOREIGN KEY (asset_key)
        REFERENCES analytics.dim_asset(asset_key),

    CONSTRAINT fk_exception_location
        FOREIGN KEY (location_key)
        REFERENCES analytics.dim_location(location_key),

    CONSTRAINT chk_exception_severity
        CHECK (severity IN (
            'LOW', 'MEDIUM', 'HIGH', 'CRITICAL'
        )),

    CONSTRAINT chk_exception_type
        CHECK (exception_type IN (
            'LATE_DELIVERY',
            'CANCELLED_SHIPMENT',
            'MISSING_ASSET',
            'DAMAGED_ASSET',
            'COST_ANOMALY',
            'ROUTE_EXCEPTION'
        )),

    CONSTRAINT chk_exception_count
        CHECK (exception_count = 1),

    CONSTRAINT chk_resolution_days
        CHECK (
            resolution_days IS NULL
            OR resolution_days >= 0
        )
);

CREATE INDEX IF NOT EXISTS idx_exception_date
    ON analytics.fact_operational_exception (exception_date_key);

CREATE INDEX IF NOT EXISTS idx_exception_type
    ON analytics.fact_operational_exception (exception_type);

CREATE INDEX IF NOT EXISTS idx_exception_severity
    ON analytics.fact_operational_exception (severity);

CREATE INDEX IF NOT EXISTS idx_exception_shipment
    ON analytics.fact_operational_exception (shipment_id);

CREATE INDEX IF NOT EXISTS idx_exception_asset
    ON analytics.fact_operational_exception (asset_key);