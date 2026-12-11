import psycopg

DATABASE_URL = "postgresql://opsintel:opsintel@localhost:5433/opsintel"


def query_one(sql: str):
    with psycopg.connect(DATABASE_URL) as connection:
        with connection.cursor() as cursor:
            cursor.execute(sql)
            return cursor.fetchone()


def test_budget_fact_grain():
    source, fact, unique_ids, unique_month_regions = query_one("""
        SELECT
            (SELECT COUNT(*) FROM raw.transportation_budgets),
            COUNT(*),
            COUNT(DISTINCT budget_id),
            COUNT(DISTINCT (month_date_key, region_key))
        FROM analytics.fact_transportation_budget;
    """)

    assert source == fact == unique_ids == unique_month_regions == 99


def test_budget_amount_reconciliation():
    source_total, fact_total = query_one("""
        SELECT
            (SELECT SUM(budget_amount)
             FROM raw.transportation_budgets),
            (SELECT SUM(budget_amount)
             FROM analytics.fact_transportation_budget);
    """)

    assert source_total == fact_total


def test_budget_records_match_source():
    missing, mismatched = query_one("""
        SELECT
            COUNT(*) FILTER (
                WHERE f.budget_id IS NULL
            ),
            COUNT(*) FILTER (
                WHERE f.budget_id IS NOT NULL
                  AND (
                    r.budget_amount IS DISTINCT FROM f.budget_amount
                    OR r.currency IS DISTINCT FROM f.currency
                    OR r.created_timestamp
                        IS DISTINCT FROM f.created_timestamp
                  )
            )
        FROM raw.transportation_budgets r
        LEFT JOIN analytics.fact_transportation_budget f
            ON f.budget_id = r.budget_id;
    """)

    assert missing == 0
    assert mismatched == 0


def test_month_and_region_mapping():
    mismatches = query_one("""
        SELECT COUNT(*)
        FROM raw.transportation_budgets r
        JOIN analytics.fact_transportation_budget f
            ON f.budget_id = r.budget_id
        LEFT JOIN analytics.dim_date d
            ON f.month_date_key = d.date_key
        LEFT JOIN analytics.dim_region g
            ON f.region_key = g.region_key
        WHERE d.full_date IS DISTINCT FROM r.budget_month
           OR g.region_id IS DISTINCT FROM r.region_id;
    """)[0]

    assert mismatches == 0


def test_budget_has_no_unknown_dimensions():
    unknown_months, unknown_regions = query_one("""
        SELECT
            COUNT(*) FILTER (WHERE month_date_key = 0),
            COUNT(*) FILTER (WHERE region_key = 0)
        FROM analytics.fact_transportation_budget;
    """)

    assert unknown_months == 0
    assert unknown_regions == 0


def test_each_region_has_33_budget_months():
    region_count, min_months, max_months = query_one("""
        SELECT
            COUNT(*),
            MIN(month_count),
            MAX(month_count)
        FROM (
            SELECT
                region_key,
                COUNT(*) AS month_count
            FROM analytics.fact_transportation_budget
            GROUP BY region_key
        ) regional_budgets;
    """)

    assert region_count == 3
    assert min_months == max_months == 33


def test_budget_currency_and_month_start():
    invalid_currency, invalid_month, invalid_amount = query_one("""
        SELECT
            COUNT(*) FILTER (WHERE currency <> 'USD'),
            COUNT(*) FILTER (
                WHERE month_date_key NOT IN (
                    SELECT date_key
                    FROM analytics.dim_date
                    WHERE EXTRACT(DAY FROM full_date) = 1
                )
            ),
            COUNT(*) FILTER (WHERE budget_amount < 0)
        FROM analytics.fact_transportation_budget;
    """)

    assert invalid_currency == 0
    assert invalid_month == 0
    assert invalid_amount == 0