import psycopg


DATABASE_URL = "postgresql://opsintel:opsintel@localhost:5433/opsintel"


def query_one(sql: str):
    with psycopg.connect(DATABASE_URL) as connection:
        with connection.cursor() as cursor:
            cursor.execute(sql)
            return cursor.fetchone()


def test_cost_fact_grain():
    staging_count, fact_count, unique_count = query_one("""
        SELECT
            (SELECT COUNT(*) FROM staging.transportation_costs_clean),
            COUNT(*),
            COUNT(DISTINCT transportation_cost_id)
        FROM analytics.fact_transportation_cost;
    """)

    assert staging_count == fact_count == unique_count == 212_274


def test_total_cost_reconciliation():
    staging_total, fact_total = query_one("""
        SELECT
            (SELECT SUM(cost_amount)
             FROM staging.transportation_costs_clean),
            (SELECT SUM(cost_amount)
             FROM analytics.fact_transportation_cost);
    """)

    assert staging_total == fact_total


def test_transaction_level_reconciliation():
    missing, mismatched = query_one("""
        SELECT
            COUNT(*) FILTER (
                WHERE f.transportation_cost_id IS NULL
            ),
            COUNT(*) FILTER (
                WHERE f.transportation_cost_id IS NOT NULL
                  AND (
                    c.cost_amount IS DISTINCT FROM f.cost_amount
                    OR c.shipment_id IS DISTINCT FROM f.shipment_id
                    OR c.cost_type IS DISTINCT FROM f.cost_type
                    OR c.transaction_type IS DISTINCT FROM f.transaction_type
                    OR c.currency IS DISTINCT FROM f.currency
                  )
            )
        FROM staging.transportation_costs_clean c
        LEFT JOIN analytics.fact_transportation_cost f
            ON c.transportation_cost_id = f.transportation_cost_id;
    """)

    assert missing == 0
    assert mismatched == 0


def test_negative_costs_preserved():
    staging_negative, fact_negative = query_one("""
        SELECT
            (SELECT COUNT(*)
             FROM staging.transportation_costs_clean
             WHERE cost_amount < 0),
            (SELECT COUNT(*)
             FROM analytics.fact_transportation_cost
             WHERE cost_amount < 0);
    """)

    assert staging_negative == fact_negative
    assert fact_negative > 0


def test_shipment_context_is_inherited():
    mismatches = query_one("""
        SELECT COUNT(*)
        FROM analytics.fact_transportation_cost c
        JOIN analytics.fact_shipment s
            ON c.shipment_id = s.shipment_id
        WHERE c.customer_key IS DISTINCT FROM s.customer_key
           OR c.carrier_key IS DISTINCT FROM s.carrier_key
           OR c.route_key IS DISTINCT FROM s.route_key
           OR c.origin_location_key
                IS DISTINCT FROM s.origin_location_key
           OR c.destination_location_key
                IS DISTINCT FROM s.destination_location_key;
    """)[0]

    assert mismatches == 0


def test_cost_dates_are_resolved():
    unresolved = query_one("""
        SELECT COUNT(*)
        FROM analytics.fact_transportation_cost f
        JOIN staging.transportation_costs_clean s
            ON f.transportation_cost_id = s.transportation_cost_id
        WHERE s.cost_date IS NOT NULL
          AND f.cost_date_key = 0;
    """)[0]

    assert unresolved == 0


def test_quality_status_preserved():
    mismatches = query_one("""
        SELECT COUNT(*)
        FROM staging.transportation_costs_clean s
        JOIN analytics.fact_transportation_cost f
            ON s.transportation_cost_id = f.transportation_cost_id
        WHERE s.quality_status IS DISTINCT FROM f.quality_status
           OR s.quality_notes IS DISTINCT FROM f.quality_notes;
    """)[0]

    assert mismatches == 0