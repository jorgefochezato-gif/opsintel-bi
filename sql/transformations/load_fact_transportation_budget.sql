-- OpsIntel BI
-- Load regional monthly transportation budgets.

TRUNCATE TABLE analytics.fact_transportation_budget
RESTART IDENTITY;

INSERT INTO analytics.fact_transportation_budget (
    budget_id,
    month_date_key,
    region_key,
    budget_amount,
    currency,
    created_timestamp
)
SELECT
    b.budget_id,
    d.date_key,
    r.region_key,
    b.budget_amount,
    b.currency,
    b.created_timestamp

FROM raw.transportation_budgets b

JOIN analytics.dim_date d
    ON d.full_date = b.budget_month

JOIN analytics.dim_region r
    ON r.region_id = b.region_id

ORDER BY
    b.budget_month,
    b.region_id;