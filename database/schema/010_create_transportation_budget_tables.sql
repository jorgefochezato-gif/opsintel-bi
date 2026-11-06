-- OpsIntel BI
-- FactTransportationBudget
-- Grain: one row per region per month.

CREATE TABLE IF NOT EXISTS raw.transportation_budgets (
    budget_id TEXT,
    budget_month DATE,
    region_id TEXT,
    budget_amount NUMERIC(14, 2),
    currency TEXT,
    created_timestamp TIMESTAMP
);

CREATE TABLE IF NOT EXISTS analytics.fact_transportation_budget (
    transportation_budget_key BIGINT
        GENERATED ALWAYS AS IDENTITY PRIMARY KEY,

    budget_id TEXT UNIQUE NOT NULL,

    month_date_key INTEGER NOT NULL,
    region_key INTEGER NOT NULL,

    budget_amount NUMERIC(14, 2) NOT NULL,
    currency TEXT NOT NULL,
    created_timestamp TIMESTAMP,

    CONSTRAINT uq_budget_month_region
        UNIQUE (month_date_key, region_key),

    CONSTRAINT fk_budget_month
        FOREIGN KEY (month_date_key)
        REFERENCES analytics.dim_date(date_key),

    CONSTRAINT fk_budget_region
        FOREIGN KEY (region_key)
        REFERENCES analytics.dim_region(region_key),

    CONSTRAINT chk_budget_month
        CHECK (month_date_key > 0),

    CONSTRAINT chk_budget_region
        CHECK (region_key > 0),

    CONSTRAINT chk_budget_amount
        CHECK (budget_amount >= 0)
);

CREATE INDEX IF NOT EXISTS idx_budget_region
    ON analytics.fact_transportation_budget (region_key);