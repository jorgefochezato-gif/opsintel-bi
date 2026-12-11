CREATE TABLE IF NOT EXISTS analytics.fact_shipment (
    shipment_key BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,

    -- Source business key
    shipment_id TEXT UNIQUE NOT NULL,

    -- Role-playing date keys
    shipment_date_key INTEGER NOT NULL DEFAULT 0,
    expected_delivery_date_key INTEGER NOT NULL DEFAULT 0,
    actual_delivery_date_key INTEGER NOT NULL DEFAULT 0,

    -- Dimension keys
    customer_key INTEGER NOT NULL DEFAULT 0,
    carrier_key INTEGER NOT NULL DEFAULT 0,
    route_key INTEGER NOT NULL DEFAULT 0,
    origin_location_key INTEGER NOT NULL DEFAULT 0,
    destination_location_key INTEGER NOT NULL DEFAULT 0,

    -- Degenerate / descriptive attributes
    shipment_status TEXT NOT NULL,
    transportation_mode TEXT,

    -- Measures
    shipment_quantity INTEGER,
    transit_days INTEGER,
    late_days INTEGER,

    -- Analytical flags
    is_delivered BOOLEAN NOT NULL,
    is_on_time BOOLEAN,

    -- Data-quality traceability
    quality_status TEXT NOT NULL,
    quality_notes TEXT,

    CONSTRAINT fk_fact_shipment_shipment_date
        FOREIGN KEY (shipment_date_key)
        REFERENCES analytics.dim_date(date_key),

    CONSTRAINT fk_fact_shipment_expected_delivery_date
        FOREIGN KEY (expected_delivery_date_key)
        REFERENCES analytics.dim_date(date_key),

    CONSTRAINT fk_fact_shipment_actual_delivery_date
        FOREIGN KEY (actual_delivery_date_key)
        REFERENCES analytics.dim_date(date_key),

    CONSTRAINT fk_fact_shipment_customer
        FOREIGN KEY (customer_key)
        REFERENCES analytics.dim_customer(customer_key),

    CONSTRAINT fk_fact_shipment_carrier
        FOREIGN KEY (carrier_key)
        REFERENCES analytics.dim_carrier(carrier_key),

    CONSTRAINT fk_fact_shipment_route
        FOREIGN KEY (route_key)
        REFERENCES analytics.dim_route(route_key),

    CONSTRAINT fk_fact_shipment_origin_location
        FOREIGN KEY (origin_location_key)
        REFERENCES analytics.dim_location(location_key),

    CONSTRAINT fk_fact_shipment_destination_location
        FOREIGN KEY (destination_location_key)
        REFERENCES analytics.dim_location(location_key),

    CONSTRAINT fact_shipment_status_check
        CHECK (
            shipment_status IN (
                'PLANNED',
                'IN_TRANSIT',
                'DELIVERED',
                'CANCELLED'
            )
        ),

    CONSTRAINT fact_shipment_quality_status_check
        CHECK (
            quality_status IN (
                'VALID',
                'WARNING'
            )
        ),

    CONSTRAINT fact_shipment_late_days_check
        CHECK (
            late_days IS NULL
            OR late_days >= 0
        )
);