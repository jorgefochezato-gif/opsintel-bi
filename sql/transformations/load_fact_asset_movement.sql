-- OpsIntel BI
-- FactAssetMovement grain: one row per asset movement event.

TRUNCATE TABLE analytics.fact_asset_movement
RESTART IDENTITY;

INSERT INTO analytics.fact_asset_movement (
    asset_movement_id,
    movement_date_key,
    movement_timestamp,
    asset_key,
    origin_location_key,
    destination_location_key,
    related_shipment_id,
    movement_type,
    previous_status,
    new_status,
    movement_count
)
SELECT
    m.asset_movement_id,

    COALESCE(d.date_key, 0),
    m.movement_timestamp,

    COALESCE(a.asset_key, 0),
    COALESCE(origin.location_key, 0),
    COALESCE(destination.location_key, 0),

    m.related_shipment_id,
    m.movement_type,
    m.previous_status,
    m.new_status,
    1

FROM raw.asset_movements AS m

LEFT JOIN analytics.dim_date AS d
    ON d.full_date = m.movement_timestamp::date

LEFT JOIN analytics.dim_asset AS a
    ON a.asset_id = m.asset_id

LEFT JOIN analytics.dim_location AS origin
    ON origin.location_id = m.origin_location_id

LEFT JOIN analytics.dim_location AS destination
    ON destination.location_id = m.destination_location_id

ORDER BY m.asset_movement_id;