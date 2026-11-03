import pandas as pd
import psycopg


DATABASE_URL = "postgresql://opsintel:opsintel@localhost:5433/opsintel"


def query_dataframe(sql: str) -> pd.DataFrame:
    with psycopg.connect(DATABASE_URL) as connection:
        return pd.read_sql_query(sql, connection)


def test_fact_shipment_grain() -> None:
    result = query_dataframe(
        """
        SELECT
            COUNT(*) AS row_count,
            COUNT(DISTINCT shipment_id) AS distinct_shipments
        FROM analytics.fact_shipment;
        """
    )

    assert result["row_count"].iloc[0] == 100_000
    assert result["distinct_shipments"].iloc[0] == 100_000


def test_fact_shipment_matches_staging_count() -> None:
    result = query_dataframe(
        """
        SELECT
            (
                SELECT COUNT(*)
                FROM analytics.fact_shipment
            ) AS fact_count,

            (
                SELECT COUNT(*)
                FROM staging.shipments_clean
            ) AS staging_count;
        """
    )

    assert result["fact_count"].iloc[0] == result["staging_count"].iloc[0]


def test_fact_shipment_required_dimensions_resolve() -> None:
    result = query_dataframe(
        """
        SELECT
            COUNT(*) FILTER (
                WHERE customer_key = 0
            ) AS unknown_customer,

            COUNT(*) FILTER (
                WHERE route_key = 0
            ) AS unknown_route,

            COUNT(*) FILTER (
                WHERE origin_location_key = 0
            ) AS unknown_origin,

            COUNT(*) FILTER (
                WHERE destination_location_key = 0
            ) AS unknown_destination,

            COUNT(*) FILTER (
                WHERE shipment_date_key = 0
            ) AS unknown_shipment_date

        FROM analytics.fact_shipment;
        """
    )

    assert result["unknown_customer"].iloc[0] == 0
    assert result["unknown_route"].iloc[0] == 0
    assert result["unknown_origin"].iloc[0] == 0
    assert result["unknown_destination"].iloc[0] == 0
    assert result["unknown_shipment_date"].iloc[0] == 0


def test_missing_carriers_use_unknown_member() -> None:
    result = query_dataframe(
        """
        SELECT COUNT(*) AS unknown_carriers
        FROM analytics.fact_shipment
        WHERE carrier_key = 0;
        """
    )

    assert result["unknown_carriers"].iloc[0] > 0


def test_fact_shipment_has_no_negative_transit_days() -> None:
    result = query_dataframe(
        """
        SELECT COUNT(*) AS invalid_count
        FROM analytics.fact_shipment
        WHERE transit_days < 0;
        """
    )

    assert result["invalid_count"].iloc[0] == 0


def test_fact_shipment_has_no_negative_late_days() -> None:
    result = query_dataframe(
        """
        SELECT COUNT(*) AS invalid_count
        FROM analytics.fact_shipment
        WHERE late_days < 0;
        """
    )

    assert result["invalid_count"].iloc[0] == 0


def test_on_time_flag_only_applies_to_delivered_shipments() -> None:
    result = query_dataframe(
        """
        SELECT COUNT(*) AS invalid_count
        FROM analytics.fact_shipment
        WHERE shipment_status <> 'DELIVERED'
          AND is_on_time IS NOT NULL;
        """
    )

    assert result["invalid_count"].iloc[0] == 0