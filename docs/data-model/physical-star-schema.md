# OpsIntel BI — Physical Star Schema

## Dimensions

```text
analytics.dim_date
analytics.dim_region
analytics.dim_location
analytics.dim_customer
analytics.dim_carrier
analytics.dim_route
analytics.dim_asset
```

## Facts

```text
analytics.fact_shipment
analytics.fact_transportation_cost
analytics.fact_asset_movement
analytics.fact_transportation_budget
analytics.fact_operational_exception
```

---

# Core Relationships

```text
dim_date
   |
   +------------------------------+
   |                              |
   v                              v
fact_shipment             fact_transportation_cost

dim_customer                    ^
   |                            |
   v                            |
fact_shipment ------------------+

dim_carrier
   |
   +-------------> fact_shipment
   |
   +-------------> fact_transportation_cost

dim_route
   |
   +-------------> fact_shipment
   |
   +-------------> fact_transportation_cost

dim_location
   |
   +-------------> fact_shipment
   |
   +-------------> fact_transportation_cost
   |
   +-------------> fact_asset_movement

dim_asset
   |
   +-------------> fact_asset_movement
   |
   +-------------> fact_operational_exception

dim_region
   |
   +-------------> fact_transportation_budget
```

---

# Role-Playing Dimensions

DimDate will be reused for several date roles.

Examples:

```text
shipment_date_key
expected_delivery_date_key
actual_delivery_date_key
cost_date_key
movement_date_key
exception_date_key
resolution_date_key
month_date_key
```

Power BI may use inactive relationships or duplicated role-playing date dimensions depending on semantic-model requirements in later phases.

---

# Surrogate Key Types

All dimension surrogate keys:

```text
INTEGER
```

All fact surrogate keys:

```text
BIGINT
```

Date keys:

```text
INTEGER
```

using:

```text
YYYYMMDD
```

Example:

```text
20261016
```

---

# Unknown Member Convention

All dimensions reserve:

```text
key = 0
```

for unknown or unresolved members.

Facts should never use NULL for required dimension foreign keys where an unknown member can preserve analytical integrity.

---

# Fact Grain Summary

| Fact | Grain |
|---|---|
| fact_shipment | One row per shipment |
| fact_transportation_cost | One row per cost transaction |
| fact_asset_movement | One row per asset movement |
| fact_transportation_budget | One row per region/month |
| fact_operational_exception | One row per exception event |

---

# Modeling Principle

The analytics schema is intended to be Power BI friendly:

- dimensions filter facts
- relationships are one-to-many
- facts do not directly filter dimensions
- shared dimensions are conformed
- measures remain additive where appropriate
- non-additive ratios will be calculated in the semantic layer