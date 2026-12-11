import psycopg

DATABASE_URL = "postgresql://opsintel:opsintel@localhost:5433/opsintel"


def query_one(sql: str):
    with psycopg.connect(DATABASE_URL) as connection:
        with connection.cursor() as cursor:
            cursor.execute(sql)
            return cursor.fetchone()


def test_movement_fact_grain():
    source, fact, unique, total = query_one("""
        SELECT
            (SELECT COUNT(*) FROM raw.asset_movements),
            COUNT(*),
            COUNT(DISTINCT asset_movement_id),
            SUM(movement_count)
        FROM analytics.fact_asset_movement;
    """)

    assert source == fact == unique == total == 257_703


def test_source_to_fact_reconciliation():
    missing, mismatched = query_one("""
        SELECT
            COUNT(*) FILTER (
                WHERE f.asset_movement_id IS NULL
            ),
            COUNT(*) FILTER (
                WHERE f.asset_movement_id IS NOT NULL
                  AND (
                    r.movement_timestamp
                        IS DISTINCT FROM f.movement_timestamp
                    OR r.movement_type
                        IS DISTINCT FROM f.movement_type
                    OR r.previous_status
                        IS DISTINCT FROM f.previous_status
                    OR r.new_status
                        IS DISTINCT FROM f.new_status
                    OR r.related_shipment_id
                        IS DISTINCT FROM f.related_shipment_id
                  )
            )
        FROM raw.asset_movements r
        LEFT JOIN analytics.fact_asset_movement f
            ON f.asset_movement_id = r.asset_movement_id;
    """)

    assert missing == 0
    assert mismatched == 0


def test_asset_and_location_keys_resolve():
    unknown_assets, origins, destinations = query_one("""
        SELECT
            COUNT(*) FILTER (WHERE asset_key = 0),
            COUNT(*) FILTER (WHERE origin_location_key = 0),
            COUNT(*) FILTER (WHERE destination_location_key = 0)
        FROM analytics.fact_asset_movement;
    """)

    assert unknown_assets == 0
    assert origins == 0
    assert destinations == 0


def test_movement_dates_resolve():
    unknown_dates, missing_timestamps = query_one("""
        SELECT
            COUNT(*) FILTER (WHERE movement_date_key = 0),
            COUNT(*) FILTER (WHERE movement_timestamp IS NULL)
        FROM analytics.fact_asset_movement;
    """)

    assert unknown_dates == 0
    assert missing_timestamps == 0


def test_dimension_key_mapping_matches_source():
    mismatches = query_one("""
        SELECT COUNT(*)
        FROM raw.asset_movements r
        JOIN analytics.fact_asset_movement f
            ON f.asset_movement_id = r.asset_movement_id
        LEFT JOIN analytics.dim_asset a
            ON a.asset_id = r.asset_id
        LEFT JOIN analytics.dim_location o
            ON o.location_id = r.origin_location_id
        LEFT JOIN analytics.dim_location d
            ON d.location_id = r.destination_location_id
        WHERE f.asset_key IS DISTINCT FROM COALESCE(a.asset_key, 0)
           OR f.origin_location_key IS DISTINCT FROM COALESCE(o.location_key, 0)
           OR f.destination_location_key IS DISTINCT FROM COALESCE(d.location_key, 0);
    """)[0]

    assert mismatches == 0


def test_movement_date_key_matches_timestamp():
    mismatches = query_one("""
        SELECT COUNT(*)
        FROM analytics.fact_asset_movement f
        JOIN analytics.dim_date d
            ON d.date_key = f.movement_date_key
        WHERE d.full_date IS DISTINCT FROM f.movement_timestamp::date;
    """)[0]

    assert mismatches == 0


def test_related_shipments_are_valid():
    orphan_shipments = query_one("""
        SELECT COUNT(*)
        FROM analytics.fact_asset_movement m
        LEFT JOIN analytics.fact_shipment s
            ON s.shipment_id = m.related_shipment_id
        WHERE m.related_shipment_id IS NOT NULL
          AND s.shipment_id IS NULL;
    """)[0]

    assert orphan_shipments == 0