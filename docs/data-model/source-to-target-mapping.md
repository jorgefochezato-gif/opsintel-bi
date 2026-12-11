# OpsIntel BI — Source-to-Target Mapping

## Purpose

This document maps Phase 3/4 source data into the Phase 5 analytical dimensional model.

The target model uses:

- surrogate integer keys for dimensions
- source business keys retained for traceability
- unknown members for unresolved references
- analytical facts at explicitly documented grain

---

# DimRegion

## Source

`data/generated/regions.csv`

## Grain

One row per region.

## Mapping

| Target Column | Source Column | Rule |
|---|---|---|
| region_key | generated | Surrogate integer key |
| region_id | region_id | Preserve business key |
| region_name | region_name | Direct mapping |

## Unknown Member

```text
region_key = 0
region_id = UNKNOWN
region_name = Unknown
```

---

# DimLocation

## Source

`data/generated/locations.csv`

## Grain

One row per location.

## Mapping

| Target Column | Source Column | Rule |
|---|---|---|
| location_key | generated | Surrogate integer key |
| location_id | location_id | Preserve business key |
| location_name | location_name | Direct mapping |
| city | city | Direct mapping |
| country | country | Direct mapping |
| region_id | region_id | Retained for traceability |
| region_key | resolved from DimRegion | Unknown = 0 |
| location_type | location_type | Direct mapping |
| latitude | latitude | Direct mapping |
| longitude | longitude | Direct mapping |
| is_active | is_active | Direct mapping |

---

# DimCustomer

## Source

`data/generated/customers.csv`

## Grain

One row per customer.

## Mapping

| Target Column | Source Column | Rule |
|---|---|---|
| customer_key | generated | Surrogate integer key |
| customer_id | customer_id | Preserve business key |
| customer_name | customer_name | Direct mapping |
| customer_segment | customer_segment | Direct mapping |
| region_id | region_id | Retained for traceability |
| region_key | resolved from DimRegion | Unknown = 0 |
| is_active | is_active | Direct mapping |
| created_date | created_date | Direct mapping |
| inactive_date | inactive_date | Direct mapping |

---

# DimCarrier

## Source

`data/generated/carriers.csv`

## Grain

One row per carrier.

## Mapping

| Target Column | Source Column | Rule |
|---|---|---|
| carrier_key | generated | Surrogate integer key |
| carrier_id | carrier_id | Preserve business key |
| carrier_name | carrier_name | Direct mapping |
| transportation_mode | transportation_mode | Direct mapping |
| service_profile | service_profile | Direct mapping |
| primary_region_id | primary_region_id | Retained for traceability |
| primary_region_key | resolved from DimRegion | Unknown = 0 |
| is_active | is_active | Direct mapping |

---

# DimRoute

## Source

`data/generated/routes.csv`

## Grain

One row per route.

## Mapping

| Target Column | Source Column | Rule |
|---|---|---|
| route_key | generated | Surrogate integer key |
| route_id | route_id | Preserve business key |
| origin_location_id | origin_location_id | Retained |
| origin_location_key | resolved from DimLocation | Unknown = 0 |
| destination_location_id | destination_location_id | Retained |
| destination_location_key | resolved from DimLocation | Unknown = 0 |
| transportation_mode | transportation_mode | Direct mapping |
| distance_km | distance_km | Direct mapping |
| expected_transit_days | expected_transit_days | Direct mapping |
| is_active | is_active | Direct mapping |

---

# DimAsset

## Source

`data/generated/assets.csv`

## Grain

One row per asset.

## Mapping

| Target Column | Source Column | Rule |
|---|---|---|
| asset_key | generated | Surrogate integer key |
| asset_id | asset_id | Preserve business key |
| asset_type | asset_type | Direct mapping |
| home_location_id | home_location_id | Retained |
| home_location_key | resolved from DimLocation | Unknown = 0 |
| current_location_id | current_location_id | Retained |
| current_location_key | resolved from DimLocation | Unknown = 0 |
| asset_status | asset_status | Direct mapping |
| created_date | created_date | Direct mapping |
| retirement_date | retirement_date | Direct mapping |

---

# DimDate

## Source

Generated analytically from project date range.

## Grain

One row per calendar date.

## Mapping

| Target Column | Rule |
|---|---|
| date_key | Integer YYYYMMDD |
| full_date | Calendar date |
| year | Calendar year |
| quarter_number | 1–4 |
| quarter_name | Q1–Q4 |
| month_number | 1–12 |
| month_name | Full month name |
| month_short_name | Three-letter month |
| year_month | YYYY-MM |
| week_of_year | ISO-like week number |
| day_of_month | 1–31 |
| day_of_week_number | 1–7 |
| day_of_week_name | Monday–Sunday |
| is_weekend | Boolean |

Unknown date key:

```text
date_key = 0
```

---

# FactShipment

## Source

`staging.shipments_clean`

## Grain

One row per unique shipment.

## Mapping

| Target Column | Source / Rule |
|---|---|
| shipment_key | Surrogate fact key |
| shipment_id | shipment_id |
| shipment_date_key | DimDate lookup on shipment_date |
| expected_delivery_date_key | DimDate lookup |
| actual_delivery_date_key | DimDate lookup, unknown if NULL |
| customer_key | DimCustomer lookup |
| carrier_key | DimCarrier lookup |
| route_key | DimRoute lookup |
| origin_location_key | DimLocation lookup |
| destination_location_key | DimLocation lookup |
| shipment_status | shipment_status |
| transportation_mode | transportation_mode |
| shipment_quantity | shipment_quantity |
| transit_days | actual_delivery_date - shipment_date |
| late_days | max(actual_delivery_date - expected_delivery_date, 0) |
| is_delivered | shipment_status = DELIVERED |
| is_on_time | delivered and actual <= expected |
| quality_status | staging quality_status |

Missing dimension references resolve to key `0`.

---

# FactTransportationCost

## Source

`staging.transportation_costs_clean`

Joined to `staging.shipments_clean` for shipment context.

## Grain

One row per transportation cost transaction.

## Mapping

| Target Column | Source / Rule |
|---|---|
| transportation_cost_key | Surrogate fact key |
| transportation_cost_id | transportation_cost_id |
| shipment_id | shipment_id |
| cost_date_key | DimDate lookup on cost_date |
| customer_key | inherited from shipment |
| carrier_key | inherited from shipment |
| route_key | inherited from shipment |
| origin_location_key | inherited from shipment |
| destination_location_key | inherited from shipment |
| cost_type | cost_type |
| transaction_type | transaction_type |
| currency | currency |
| cost_amount | cost_amount |
| quality_status | staging quality_status |

---

# FactAssetMovement

## Source

`data/generated/asset_movements.csv`

## Grain

One row per asset movement event.

## Mapping

| Target Column | Source / Rule |
|---|---|
| asset_movement_key | Surrogate fact key |
| movement_id | movement_id |
| movement_date_key | DimDate lookup |
| asset_key | DimAsset lookup |
| origin_location_key | DimLocation lookup |
| destination_location_key | DimLocation lookup |
| related_shipment_id | retained when available |
| movement_type | movement_type |
| new_status | new_status |
| movement_count | constant 1 |

---

# FactTransportationBudget

## Source

`data/generated/transportation_budgets.csv`

## Grain

One row per month and region.

## Mapping

| Target Column | Source / Rule |
|---|---|
| transportation_budget_key | Surrogate fact key |
| month_date_key | DimDate lookup using first day of month |
| region_key | DimRegion lookup |
| budget_amount | budget_amount |

No allocation to customer, carrier, route, or location is allowed in Phase 5.

---

# FactOperationalException

## Source

`data/generated/operational_exceptions.csv`

## Grain

One row per operational exception.

## Mapping

| Target Column | Source / Rule |
|---|---|
| operational_exception_key | Surrogate fact key |
| exception_id | exception_id |
| exception_date_key | DimDate lookup |
| resolution_date_key | DimDate lookup, unknown if unresolved |
| shipment_id | retained when available |
| asset_key | DimAsset lookup if available |
| exception_type | exception_type |
| severity | severity |
| resolved_flag | resolved_flag |
| resolution_days | resolution_date - exception_date |
| exception_count | constant 1 |

Additional shipment-derived dimensions may be added later if they improve reporting without creating ambiguous grain.

---

# Conformed Dimension Strategy

The following dimensions are shared across multiple facts:

- DimDate
- DimRegion
- DimLocation
- DimCarrier
- DimCustomer
- DimRoute
- DimAsset

This enables consistent filtering across business processes.

---

# Key Design Rules

1. Business keys remain visible for traceability.
2. Facts use surrogate dimension keys.
3. Missing dimension references map to surrogate key `0`.
4. Fact grain must never be changed implicitly during joins.
5. Budget data remains at month-region grain.
6. Transportation cost context may be inherited from shipment because each cost transaction references one shipment.
7. Derived analytical measures must be deterministic and documented.