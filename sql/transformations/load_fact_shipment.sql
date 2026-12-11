-- OpsIntel BI
-- Load FactShipment
--
-- Grain:
-- One row per unique shipment.

TRUNCATE TABLE analytics.fact_shipment
RESTART IDENTITY;


INSERT INTO analytics.fact_shipment (
    shipment_id,

    shipment_date_key,
    expected_delivery_date_key,
    actual_delivery_date_key,

    customer_key,
    carrier_key,
    route_key,
    origin_location_key,
    destination_location_key,

    shipment_status,
    transportation_mode,

    shipment_quantity,
    transit_days,
    late_days,

    is_delivered,
    is_on_time,

    quality_status,
    quality_notes
)

SELECT
    s.shipment_id,

    COALESCE(shipment_date.date_key, 0)
        AS shipment_date_key,

    COALESCE(expected_date.date_key, 0)
        AS expected_delivery_date_key,

    COALESCE(actual_date.date_key, 0)
        AS actual_delivery_date_key,

    COALESCE(customer.customer_key, 0)
        AS customer_key,

    COALESCE(carrier.carrier_key, 0)
        AS carrier_key,

    COALESCE(route.route_key, 0)
        AS route_key,

    COALESCE(origin.location_key, 0)
        AS origin_location_key,

    COALESCE(destination.location_key, 0)
        AS destination_location_key,

    s.shipment_status,
    s.transportation_mode,

    s.shipment_quantity,

    CASE
        WHEN s.actual_delivery_date IS NOT NULL
        THEN
            s.actual_delivery_date
            - s.shipment_date
        ELSE NULL
    END AS transit_days,

    CASE
        WHEN s.actual_delivery_date IS NULL
          OR s.expected_delivery_date IS NULL
        THEN NULL

        ELSE GREATEST(
            s.actual_delivery_date
            - s.expected_delivery_date,
            0
        )
    END AS late_days,

    s.shipment_status = 'DELIVERED'
        AS is_delivered,

    CASE
        WHEN s.shipment_status <> 'DELIVERED'
        THEN NULL

        WHEN s.actual_delivery_date IS NULL
          OR s.expected_delivery_date IS NULL
        THEN NULL

        ELSE
            s.actual_delivery_date
            <= s.expected_delivery_date
    END AS is_on_time,

    s.quality_status,
    s.quality_notes

FROM staging.shipments_clean AS s

LEFT JOIN analytics.dim_date AS shipment_date
    ON shipment_date.full_date = s.shipment_date

LEFT JOIN analytics.dim_date AS expected_date
    ON expected_date.full_date = s.expected_delivery_date

LEFT JOIN analytics.dim_date AS actual_date
    ON actual_date.full_date = s.actual_delivery_date

LEFT JOIN analytics.dim_customer AS customer
    ON customer.customer_id = s.customer_id

LEFT JOIN analytics.dim_carrier AS carrier
    ON carrier.carrier_id = s.carrier_id

LEFT JOIN analytics.dim_route AS route
    ON route.route_id = s.route_id

LEFT JOIN analytics.dim_location AS origin
    ON origin.location_id = s.origin_location_id

LEFT JOIN analytics.dim_location AS destination
    ON destination.location_id = s.destination_location_id

ORDER BY s.shipment_id;