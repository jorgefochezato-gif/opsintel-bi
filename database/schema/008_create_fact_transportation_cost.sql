-- Grain: one row per transportation-cost transaction.

CREATE TABLE IF NOT EXISTS analytics.fact_transportation_cost (
    transportation_cost_key BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    transportation_cost_id TEXT NOT NULL UNIQUE,
    shipment_id TEXT,

    cost_date_key INTEGER NOT NULL DEFAULT 0,
    customer_key INTEGER NOT NULL DEFAULT 0,
    carrier_key INTEGER NOT NULL DEFAULT 0,
    route_key INTEGER NOT NULL DEFAULT 0,
    origin_location_key INTEGER NOT NULL DEFAULT 0,
    destination_location_key INTEGER NOT NULL DEFAULT 0,

    cost_type TEXT,
    transaction_type TEXT,
    currency TEXT,
    cost_amount NUMERIC(14, 2),

    quality_status TEXT NOT NULL,
    quality_notes TEXT,

    CONSTRAINT fk_cost_date
        FOREIGN KEY (cost_date_key)
        REFERENCES analytics.dim_date(date_key),

    CONSTRAINT fk_cost_customer
        FOREIGN KEY (customer_key)
        REFERENCES analytics.dim_customer(customer_key),

    CONSTRAINT fk_cost_carrier
        FOREIGN KEY (carrier_key)
        REFERENCES analytics.dim_carrier(carrier_key),

    CONSTRAINT fk_cost_route
        FOREIGN KEY (route_key)
        REFERENCES analytics.dim_route(route_key),

    CONSTRAINT fk_cost_origin
        FOREIGN KEY (origin_location_key)
        REFERENCES analytics.dim_location(location_key),

    CONSTRAINT fk_cost_destination
        FOREIGN KEY (destination_location_key)
        REFERENCES analytics.dim_location(location_key),

    CONSTRAINT fact_cost_quality_check
        CHECK (quality_status IN ('VALID', 'WARNING'))
);

CREATE INDEX IF NOT EXISTS idx_fact_cost_shipment
    ON analytics.fact_transportation_cost (shipment_id);

CREATE INDEX IF NOT EXISTS idx_fact_cost_date
    ON analytics.fact_transportation_cost (cost_date_key);

CREATE INDEX IF NOT EXISTS idx_fact_cost_carrier
    ON analytics.fact_transportation_cost (carrier_key);