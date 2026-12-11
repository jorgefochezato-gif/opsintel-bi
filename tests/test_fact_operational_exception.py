import psycopg

DATABASE_URL = "postgresql://opsintel:opsintel@localhost:5433/opsintel"


def query_one(sql: str):
    with psycopg.connect(DATABASE_URL) as connection:
        with connection.cursor() as cursor:
            cursor.execute(sql)
            return cursor.fetchone()


def test_exception_fact_grain():
    source, fact, unique_ids, total_count = query_one("""
        SELECT
            (SELECT COUNT(*) FROM raw.operational_exceptions),
            COUNT(*),
            COUNT(DISTINCT exception_id),
            SUM(exception_count)
        FROM analytics.fact_operational_exception;
    """)

    assert source == fact == unique_ids == total_count == 21_113


def test_source_to_fact_reconciliation():
    missing, mismatched = query_one("""
        SELECT
            COUNT(*) FILTER (
                WHERE f.exception_id IS NULL
            ),
            COUNT(*) FILTER (
                WHERE f.exception_id IS NOT NULL
                  AND (
                    r.exception_type IS DISTINCT FROM f.exception_type
                    OR r.severity IS DISTINCT FROM f.severity
                    OR r.shipment_id IS DISTINCT FROM f.shipment_id
                    OR r.asset_id IS DISTINCT FROM f.asset_id
                    OR r.description IS DISTINCT FROM f.description
                    OR r.resolved_flag IS DISTINCT FROM f.resolved_flag
                  )
            )
        FROM raw.operational_exceptions r
        LEFT JOIN analytics.fact_operational_exception f
            ON f.exception_id = r.exception_id;
    """)

    assert missing == 0
    assert mismatched == 0


def test_exception_dates_and_locations_resolve():
    unknown_dates, unknown_locations = query_one("""
        SELECT
            COUNT(*) FILTER (WHERE exception_date_key = 0),
            COUNT(*) FILTER (WHERE location_key = 0)
        FROM analytics.fact_operational_exception;
    """)

    assert unknown_dates == 0
    assert unknown_locations == 0


def test_dimension_mappings_match_source():
    mismatches = query_one("""
        SELECT COUNT(*)
        FROM raw.operational_exceptions r
        JOIN analytics.fact_operational_exception f
            ON f.exception_id = r.exception_id
        LEFT JOIN analytics.dim_customer c
            ON c.customer_id = r.customer_id
        LEFT JOIN analytics.dim_carrier ca
            ON ca.carrier_id = r.carrier_id
        LEFT JOIN analytics.dim_route rt
            ON rt.route_id = r.route_id
        LEFT JOIN analytics.dim_asset a
            ON a.asset_id = r.asset_id
        LEFT JOIN analytics.dim_location l
            ON l.location_id = r.location_id
        WHERE f.customer_key IS DISTINCT FROM COALESCE(c.customer_key, 0)
           OR f.carrier_key IS DISTINCT FROM COALESCE(ca.carrier_key, 0)
           OR f.route_key IS DISTINCT FROM COALESCE(rt.route_key, 0)
           OR f.asset_key IS DISTINCT FROM COALESCE(a.asset_key, 0)
           OR f.location_key IS DISTINCT FROM COALESCE(l.location_key, 0);
    """)[0]

    assert mismatches == 0


def test_exception_date_mapping():
    mismatches = query_one("""
        SELECT COUNT(*)
        FROM raw.operational_exceptions r
        JOIN analytics.fact_operational_exception f
            ON f.exception_id = r.exception_id
        LEFT JOIN analytics.dim_date d
            ON d.date_key = f.exception_date_key
        WHERE d.full_date IS DISTINCT FROM r.exception_date;
    """)[0]

    assert mismatches == 0


def test_resolution_logic():
    inconsistent = query_one("""
        SELECT COUNT(*)
        FROM raw.operational_exceptions r
        JOIN analytics.fact_operational_exception f
            ON f.exception_id = r.exception_id
        WHERE f.resolution_days IS DISTINCT FROM
            CASE
                WHEN r.resolved_flag
                 AND r.resolution_date IS NOT NULL
                 AND r.exception_date IS NOT NULL
                THEN r.resolution_date - r.exception_date
                ELSE NULL
            END
           OR (r.resolved_flag AND f.resolution_date_key = 0)
           OR (NOT r.resolved_flag AND f.resolution_days IS NOT NULL);
    """)[0]

    assert inconsistent == 0


def test_resolution_date_mapping():
    mismatches = query_one("""
        SELECT COUNT(*)
        FROM raw.operational_exceptions r
        JOIN analytics.fact_operational_exception f
            ON f.exception_id = r.exception_id
        LEFT JOIN analytics.dim_date d
            ON d.date_key = f.resolution_date_key
        WHERE d.full_date IS DISTINCT FROM r.resolution_date
          AND NOT (
              r.resolution_date IS NULL
              AND f.resolution_date_key = 0
          );
    """)[0]

    assert mismatches == 0


def test_missing_asset_references_preserved():
    source_missing, fact_unknown = query_one("""
        SELECT
            (SELECT COUNT(*)
             FROM raw.operational_exceptions
             WHERE asset_id IS NULL),
            (SELECT COUNT(*)
             FROM analytics.fact_operational_exception
             WHERE asset_key = 0);
    """)

    assert source_missing == fact_unknown == 17_247


def test_resolution_status_counts():
    resolved, unresolved, invalid = query_one("""
        SELECT
            COUNT(*) FILTER (WHERE resolved_flag),
            COUNT(*) FILTER (WHERE NOT resolved_flag),
            COUNT(*) FILTER (
                WHERE resolved_flag
                  AND resolution_date_key = 0
                OR NOT resolved_flag
                  AND resolution_days IS NOT NULL
            )
        FROM analytics.fact_operational_exception;
    """)

    assert resolved == 18_855
    assert unresolved == 2_258
    assert invalid == 0


def test_exception_type_and_severity_distribution():
    mismatches = query_one("""
        SELECT COUNT(*)
        FROM (
            SELECT exception_type, severity, COUNT(*) AS n
            FROM raw.operational_exceptions
            GROUP BY exception_type, severity
        ) r
        FULL JOIN (
            SELECT exception_type, severity, COUNT(*) AS n
            FROM analytics.fact_operational_exception
            GROUP BY exception_type, severity
        ) f
        ON r.exception_type = f.exception_type
       AND r.severity = f.severity
        WHERE r.n IS DISTINCT FROM f.n;
    """)[0]

    assert mismatches == 0