# OpsIntel BI — Dimensional Model Design

## Objective

Define the analytical dimensional model that will support Power BI reporting, DAX measures, operational analysis, and enterprise BI use cases.

The model follows dimensional-modeling principles:

- clearly defined fact-table grain
- conformed dimensions
- surrogate dimension keys
- one-to-many relationships from dimensions to facts
- analytical measures stored in fact tables
- descriptive attributes stored in dimensions
- minimal snowflaking
- explicit handling of unknown or missing dimension members

---

# Business Processes

OpsIntel BI currently models five analytical business processes:

1. Shipment execution
2. Transportation cost
3. Asset movement
4. Transportation budgeting
5. Operational exceptions

Each business process will be represented by a fact table.

---

# FactShipment

## Grain

One row represents one unique shipment.

## Business Key

`shipment_id`

## Measures

Potential measures include:

- shipment quantity
- transit duration
- late days
- shipment count

## Dimension Relationships

FactShipment will relate to:

- DimDate
- DimCustomer
- DimCarrier
- DimRoute
- DimLocation — origin
- DimLocation — destination

Potential role-playing date relationships include:

- shipment date
- expected delivery date
- actual delivery date

---

# FactTransportationCost

## Grain

One row represents one transportation-cost transaction.

A shipment can have multiple transportation-cost records.

## Business Key

`transportation_cost_id`

## Measures

- cost amount

## Dimension Relationships

FactTransportationCost will relate to:

- DimDate
- DimShipment or shipment business reference
- DimCarrier
- DimCustomer
- DimRoute
- DimRegion

Shipment-related dimensional context may be inherited during transformation from FactShipment source data.

---

# FactAssetMovement

## Grain

One row represents one asset movement event.

## Measures

Potential measures include:

- movement count
- movement duration where available

## Dimension Relationships

FactAssetMovement will relate to:

- DimDate
- DimAsset
- DimLocation — origin
- DimLocation — destination
- DimRoute where applicable

---

# FactTransportationBudget

## Grain

One row represents one regional monthly transportation budget.

The current source grain is:

`month + region`

## Measures

- budget amount

## Dimension Relationships

FactTransportationBudget will relate to:

- DimDate
- DimRegion

Budget values must not be interpreted at customer, carrier, route, or location level unless an allocation model is explicitly introduced.

---

# FactOperationalException

## Grain

One row represents one operational exception event.

## Measures

Potential measures include:

- exception count
- resolution duration

## Dimension Relationships

FactOperationalException may relate to:

- DimDate
- DimCustomer
- DimCarrier
- DimRoute
- DimAsset
- DimLocation

Relationships depend on the exception type and available source references.

---

# Dimensions

## DimDate

Provides a shared calendar dimension for time intelligence.

Attributes should include:

- date
- year
- quarter
- month number
- month name
- year-month
- week
- day
- day of week

The date dimension should cover the complete reporting period and reasonable surrounding dates.

---

## DimCustomer

Grain:

One row per customer.

Attributes may include:

- customer business key
- customer name
- segment
- region
- active status
- created date
- inactive date

---

## DimCarrier

Grain:

One row per carrier.

Attributes may include:

- carrier business key
- carrier name
- transportation mode
- service profile
- primary region
- active status

---

## DimRegion

Grain:

One row per business region.

Current regions:

- North America
- Europe
- Latin America

---

## DimLocation

Grain:

One row per operational location.

Attributes may include:

- location business key
- location name
- city
- country
- region
- location type
- latitude
- longitude
- active status

---

## DimRoute

Grain:

One row per transportation route.

Attributes may include:

- route business key
- origin location
- destination location
- transportation mode
- route distance
- expected transit days
- active status

---

## DimAsset

Grain:

One row per reusable logistics asset.

Attributes may include:

- asset business key
- asset type
- home location
- current location
- current status
- created date
- retirement date

---

# Surrogate Keys

Analytical dimensions will use surrogate integer keys.

Example:

```text
carrier_key      INTEGER
carrier_id       TEXT
carrier_name     TEXT
...
```

Facts will reference surrogate keys rather than relying only on source business keys.

Benefits include:

- stable analytical relationships
- support for historical dimension changes
- separation of source-system identifiers from analytical identifiers
- better dimensional-modeling practice

---

# Unknown Members

Each major dimension should support an unknown member.

Example:

```text
carrier_key = 0
carrier_id  = 'UNKNOWN'
```

This allows fact rows with missing or invalid source references to remain analytically traceable without breaking referential integrity.

---

# Star Schema Principle

The target analytical model should favor:

```text
Dimension
    |
    v
Fact
    ^
    |
Dimension
```

rather than chains such as:

```text
Fact
  |
Customer
  |
Region
```

Where practical, frequently required descriptive attributes should be available directly through dimensions used by the fact model.

---

# Relationship Direction

The intended Power BI relationship pattern is:

```text
Dimension 1 ──────── * Fact
```

with single-direction filtering from dimensions to facts.

Bi-directional relationships should be avoided unless there is a demonstrated analytical requirement.

---

# Phase 5 Deliverables

Phase 5 should produce:

- dimensional-model design documentation
- fact and dimension grain definitions
- source-to-target mappings
- analytical table DDL
- surrogate key strategy
- unknown-member strategy
- dimensional load SQL
- referential integrity validation
- model-level SQL tests
- star-schema diagram