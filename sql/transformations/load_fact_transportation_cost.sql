-- Grain: one row per transportation-cost transaction.
-- Negative credits and extreme values remain in the fact.

TRUNCATE TABLE analytics.fact_transportation_cost
RESTART IDENTITY;

INSERT INTO analytics.fact_transportation_cost (
    transportation_cost_id,
    shipment_id,
    cost_date_key,
    customer_key,
    carrier_key,
    route_key,
    origin_location_key,
    destination_location_key,
    cost_type,
    transaction_type,
    currency,
    cost_amount,
    quality_status,
    quality_notes
)
SELECT
    c.transportation_cost_id,
    c.shipment_id,

    COALESCE(d.date_key, 0),
    COALESCE(s.customer_key, 0),
    COALESCE(s.carrier_key, 0),
    COALESCE(s.route_key, 0),
    COALESCE(s.origin_location_key, 0),
    COALESCE(s.destination_location_key, 0),

    c.cost_type,
    c.transaction_type,
    c.currency,
    c.cost_amount,
    c.quality_status,
    c.quality_notes

FROM staging.transportation_costs_clean AS c

LEFT JOIN analytics.fact_shipment AS s
    ON s.shipment_id = c.shipment_id

LEFT JOIN analytics.dim_date AS d
    ON d.full_date = c.cost_date

ORDER BY c.transportation_cost_id;