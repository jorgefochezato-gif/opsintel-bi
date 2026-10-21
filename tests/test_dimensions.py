import pandas as pd
import psycopg


DATABASE_URL = "postgresql://opsintel:opsintel@localhost:5433/opsintel"


def query_dataframe(sql: str) -> pd.DataFrame:
    with psycopg.connect(DATABASE_URL) as connection:
        return pd.read_sql_query(sql, connection)


def test_dimension_row_counts() -> None:
    result = query_dataframe(
        """
        SELECT 'dim_region' AS dimension, COUNT(*) AS row_count
        FROM analytics.dim_region

        UNION ALL

        SELECT 'dim_location', COUNT(*)
        FROM analytics.dim_location

        UNION ALL

        SELECT 'dim_customer', COUNT(*)
        FROM analytics.dim_customer

        UNION ALL

        SELECT 'dim_carrier', COUNT(*)
        FROM analytics.dim_carrier

        UNION ALL

        SELECT 'dim_route', COUNT(*)
        FROM analytics.dim_route

        UNION ALL

        SELECT 'dim_asset', COUNT(*)
        FROM analytics.dim_asset;
        """
    )

    counts = dict(
        zip(
            result["dimension"],
            result["row_count"],
            strict=True,
        )
    )

    assert counts["dim_region"] == 4
    assert counts["dim_location"] == 81
    assert counts["dim_customer"] == 301
    assert counts["dim_carrier"] == 21
    assert counts["dim_route"] == 301
    assert counts["dim_asset"] == 5001


def test_unknown_members_exist() -> None:
    checks = {
        "dim_region": (
            "region_key",
            "region_id",
        ),
        "dim_location": (
            "location_key",
            "location_id",
        ),
        "dim_customer": (
            "customer_key",
            "customer_id",
        ),
        "dim_carrier": (
            "carrier_key",
            "carrier_id",
        ),
        "dim_route": (
            "route_key",
            "route_id",
        ),
        "dim_asset": (
            "asset_key",
            "asset_id",
        ),
    }

    for table, (key_column, business_key_column) in checks.items():
        result = query_dataframe(
            f"""
            SELECT
                {key_column},
                {business_key_column}
            FROM analytics.{table}
            WHERE {key_column} = 0;
            """
        )

        assert len(result) == 1
        assert result.iloc[0][business_key_column] == "UNKNOWN"

    date_result = query_dataframe(
        """
        SELECT date_key
        FROM analytics.dim_date
        WHERE date_key = 0;
        """
    )

    assert len(date_result) == 1


def test_dimension_business_keys_are_unique() -> None:
    checks = {
        "dim_region": "region_id",
        "dim_location": "location_id",
        "dim_customer": "customer_id",
        "dim_carrier": "carrier_id",
        "dim_route": "route_id",
        "dim_asset": "asset_id",
    }

    for table, business_key in checks.items():
        result = query_dataframe(
            f"""
            SELECT COUNT(*) AS duplicate_count
            FROM (
                SELECT {business_key}
                FROM analytics.{table}
                GROUP BY {business_key}
                HAVING COUNT(*) > 1
            ) duplicates;
            """
        )

        assert result["duplicate_count"].iloc[0] == 0


def test_dimension_relationships_are_resolved() -> None:
    result = query_dataframe(
        """
        SELECT COUNT(*) AS unresolved
        FROM analytics.dim_location
        WHERE location_key <> 0
          AND region_key = 0

        UNION ALL

        SELECT COUNT(*)
        FROM analytics.dim_customer
        WHERE customer_key <> 0
          AND region_key = 0

        UNION ALL

        SELECT COUNT(*)
        FROM analytics.dim_carrier
        WHERE carrier_key <> 0
          AND primary_region_key = 0

        UNION ALL

        SELECT COUNT(*)
        FROM analytics.dim_route
        WHERE route_key <> 0
          AND origin_location_key = 0

        UNION ALL

        SELECT COUNT(*)
        FROM analytics.dim_route
        WHERE route_key <> 0
          AND destination_location_key = 0

        UNION ALL

        SELECT COUNT(*)
        FROM analytics.dim_asset
        WHERE asset_key <> 0
          AND home_location_key = 0

        UNION ALL

        SELECT COUNT(*)
        FROM analytics.dim_asset
        WHERE asset_key <> 0
          AND current_location_key = 0;
        """
    )

    assert (result["unresolved"] == 0).all()


def test_date_dimension_has_expected_coverage() -> None:
    result = query_dataframe(
        """
        SELECT
            MIN(full_date) AS min_date,
            MAX(full_date) AS max_date,
            COUNT(*) FILTER (
                WHERE date_key <> 0
            ) AS calendar_rows
        FROM analytics.dim_date;
        """
    )

    assert str(result["min_date"].iloc[0]) == "2024-01-01"
    assert str(result["max_date"].iloc[0]) == "2026-12-31"
    assert result["calendar_rows"].iloc[0] == 1096


def test_date_keys_match_calendar_dates() -> None:
    result = query_dataframe(
        """
        SELECT COUNT(*) AS invalid_count
        FROM analytics.dim_date
        WHERE date_key <> 0
          AND date_key <> TO_CHAR(
              full_date,
              'YYYYMMDD'
          )::INTEGER;
        """
    )

    assert result["invalid_count"].iloc[0] == 0


def test_surrogate_keys_are_nonnegative() -> None:
    checks = {
        "dim_region": "region_key",
        "dim_location": "location_key",
        "dim_customer": "customer_key",
        "dim_carrier": "carrier_key",
        "dim_route": "route_key",
        "dim_asset": "asset_key",
    }

    for table, key_column in checks.items():
        result = query_dataframe(
            f"""
            SELECT COUNT(*) AS invalid_count
            FROM analytics.{table}
            WHERE {key_column} < 0;
            """
        )

        assert result["invalid_count"].iloc[0] == 0