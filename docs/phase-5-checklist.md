
# Phase 5 — Dimensional Data Model Checklist

## Design

- [x] Define analytical business processes.
- [x] Define candidate fact tables.
- [x] Define candidate dimensions.
- [x] Document fact-table grain.
- [x] Document surrogate-key strategy.
- [x] Document unknown-member strategy.
- [x] Document star-schema relationship principles.

## Source Mapping

- [x] Map staging shipment fields to analytical model.
- [x] Map transportation cost fields.
- [x] Map customer master data.
- [x] Map carrier master data.
- [x] Map region data.
- [x] Map location data.
- [x] Map route data.
- [x] Map asset data.
- [x] Map asset movement data.
- [x] Map transportation budget data.
- [x] Map operational exception data.

## Dimensions

- [x] Create DimDate.
- [x] Create DimCustomer.
- [x] Create DimCarrier.
- [x] Create DimRegion.
- [x] Create DimLocation.
- [x] Create DimRoute.
- [x] Create DimAsset.
- [x] Add unknown dimension members.
- [x] Validate surrogate keys.
- [x] Validate business-key uniqueness.

## Facts

- [x] Create FactShipment.
- [x] Create FactTransportationCost.
- [x] Create FactAssetMovement.
- [x] Create FactTransportationBudget.
- [x] Create FactOperationalException.
- [x] Validate fact-table grain.
- [x] Validate fact-to-dimension references.

## Validation

- [x] Validate dimension row counts.
- [x] Validate fact row counts.
- [x] Validate no duplicate dimension business keys.
- [x] Validate referential integrity.
- [x] Validate unknown-member usage.
- [x] Validate date-key coverage.
- [x] Add automated model tests.
- [x] Run full automated test suite.
- [x] Verify repeatable database initialization.

## Documentation

- [ ] Add dimensional-model diagram showing actual fact-to-dimension relationships.
- [x] Document source-to-target mappings.
- [ ] Document model assumptions and business definitions.
- [ ] Document regional attribution strategy for transportation costs.
- [ ] Update README architecture/status.
- [ ] Complete Phase 5 implementation summary.

## Closure

- [x] Run full test suite — 65 passed, 21 nonfatal warnings.
- [ ] Review SQL model and relationship design.
- [ ] Review Git diff.
- [ ] Push feature branch.
- [ ] Open Phase 5 pull request.
- [ ] Review PR and verify GitHub checks.
- [ ] Merge into main.
- [ ] Sync local main.
- [ ] Delete feature branch.
- [ ] Update GitHub Project.

---

## Phase 5 Final Validation

### Implemented Model

The analytical model contains seven conformed dimensions and five fact tables using PostgreSQL star-schema modeling principles.

**Dimensions**

1. `analytics.dim_date`
2. `analytics.dim_region`
3. `analytics.dim_location`
4. `analytics.dim_customer`
5. `analytics.dim_carrier`
6. `analytics.dim_route`
7. `analytics.dim_asset`

**Fact Tables**

1. `analytics.fact_shipment`
2. `analytics.fact_transportation_cost`
3. `analytics.fact_asset_movement`
4. `analytics.fact_transportation_budget`
5. `analytics.fact_operational_exception`

**Implemented Modeling Practices**

- Explicitly defined fact-table grains.
- Surrogate-key relationships between facts and dimensions.
- PostgreSQL foreign-key constraints for dimensional integrity.
- Unknown dimension members using surrogate key `0`.
- Preservation of missing or unresolved source references.
- Repeatable PostgreSQL database initialization.
- Automated validation of fact grains, source reconciliation, dimension relationships, and business rules.

### Fact Table Grains

| Fact Table | Grain |
|---|---|
| FactShipment | One row per unique shipment |
| FactTransportationCost | One row per transportation cost transaction |
| FactAssetMovement | One row per asset movement event |
| FactTransportationBudget | One row per region per month |
| FactOperationalException | One row per operational exception event |

Fact tables represent different business processes and must not be combined or aggregated as though they share an identical grain.

### Fact Table Row Counts

| Fact Table | Records |
|---|---:|
| FactShipment | 100,000 |
| FactTransportationCost | 212,274 |
| FactAssetMovement | 257,703 |
| FactTransportationBudget | 99 |
| FactOperationalException | 21,113 |
| **Total** | **591,189** |

The total represents records across five different fact-table grains, not 591,189 unique operational events.

### Automated Validation Results

**Full test suite**

- Tests passed: **65**
- Tests failed: **0**
- Nonfatal warnings: **21**
- Last reported execution time: approximately 9 minutes and 16 seconds.

**Analytical-model tests**

- Tests passed: **45**
- Tests failed: **0**
- Nonfatal warnings: **14**

**Validated Conditions**

- Fact-table record counts reconcile with their respective source or staging datasets.
- Fact business keys are unique.
- Dimension business keys are unique.
- Surrogate-key relationships satisfy foreign-key constraints.
- Required dimension references are resolved.
- Missing dimensional references are represented using unknown members.
- Date-key mappings and coverage are validated.
- Transportation cost amounts reconcile with staging data.
- Asset movement attributes reconcile with source records.
- Monthly regional budget amounts reconcile with source data.
- Transportation budget grain is enforced through a composite unique constraint.
- Operational exception attributes and resolution calculations are validated.
- Database initialization and repeated rebuilding were reported successful.

### Operational Exception Validation

| Metric | Result |
|---|---:|
| Total exceptions | 21,113 |
| Resolved exceptions | 18,855 |
| Unresolved exceptions | 2,258 |
| Resolved exceptions missing resolution dates | 0 |
| Unresolved exceptions with calculated durations | 0 |
| Average resolution duration | 3.71 days |
| Unknown exception dates | 0 |
| Unknown locations | 0 |
| Unknown asset references | 17,247 |
| Unknown resolution dates | 2,258 |

Unknown asset references correspond to missing `asset_id` values in the source dataset.

Unknown resolution dates correspond to unresolved exceptions in the validated dataset.

The average resolution duration is calculated over exceptions with valid resolution durations, not all exception records.

---

## Known Considerations and Model Assumptions

### 1. Mixed Analytical Grains

Each fact table represents a distinct business process.

Shipment, cost, asset movement, budget, and exception measures must be aggregated according to their respective grains.

Combining fact tables directly can produce duplicate counts, inflated financial totals, or incorrect operational metrics.

Conformed dimensions provide shared analytical context without requiring direct fact-to-fact relationships.

### 2. Transportation Budget Attribution

Transportation budgets are defined at monthly regional grain.

Transportation costs are recorded at transaction grain and inherit dimensional context from their associated shipments.

The current transportation cost fact does not contain a direct `region_key`.

Before implementing actual-versus-budget measures in Power BI, the project must explicitly define:

- Whether transportation costs are attributed to origin region, destination region, or another business-defined region.
- How regional attribution is derived through location and shipment relationships.
- How transaction dates are aggregated to monthly reporting periods.
- How unknown or unmatched dimensional references affect financial reporting.
- How filters prevent regional budget amounts from being duplicated across customer, carrier, route, or shipment detail.

These decisions remain open for the semantic-model implementation.

### 3. Unknown Dimension Members

Surrogate key `0` represents unknown or unresolved dimensional context.

This strategy maintains referential integrity while preserving incomplete operational records.

Unknown dimension usage must be distinguished from:

- Missing but acceptable business references.
- Invalid source references.
- Failed source-to-dimension mappings.

The analytical model should expose unknown-member counts as data-quality indicators where relevant.

### 4. Operational Exception Resolution

Unresolved exceptions retain an unknown resolution date and a null `resolution_days` value.

Resolved exceptions with valid dates contain a calculated resolution duration.

Average resolution time excludes records without a valid calculated duration.

Resolution metrics should distinguish between:

- Exception volume.
- Resolved exception count.
- Unresolved exception count.
- Resolution rate.
- Average resolution duration.

### 5. Asset Activity Versus Utilization

Asset movements represent recorded movement events.

Movement frequency is not equivalent to asset utilization.

A reliable utilization metric requires additional business definitions, potentially including:

- Asset availability.
- Active deployment periods.
- Idle periods.
- Time in operational status.
- Total eligible asset time.

Until those definitions are established, asset movement counts should be described as activity measures.

### 6. Test Infrastructure

The automated test suite currently produces 21 nonfatal warnings associated with using pandas SQL-query helpers with direct psycopg database connections.

These warnings do not indicate failed analytical-model validation.

A future maintenance improvement may replace affected helpers with direct psycopg queries or SQLAlchemy connections.

### 7. Power BI Relationship Design

The analytical model uses conformed dimensions across multiple facts.

The Power BI semantic model must define explicit relationships that respect fact-table grain and intended filter behavior.

Areas requiring particular attention include:

- Role-playing date dimensions.
- Origin and destination location relationships.
- One-to-many dimension-to-fact filtering.
- Avoidance of ambiguous or unintended cross-fact filtering.
- Regional budget comparison with transaction-level actual costs.
- Appropriate handling of unknown dimension members.

---

## Phase 5 Exit Criteria

### Technical Implementation

- [x] Seven conformed dimensions implemented.
- [x] Five fact tables implemented.
- [x] Fact-table grains explicitly defined.
- [x] Surrogate-key relationships implemented.
- [x] Unknown dimension members supported.
- [x] Source-to-fact reconciliation validated.
- [x] Automated tests passing.
- [x] Repeatable database initialization verified.

### Documentation and Architecture

- [x] Source-to-target mappings documented.
- [ ] Physical dimensional-model diagram finalized.
- [ ] Model assumptions and business definitions finalized.
- [ ] Regional attribution decision documented.
- [ ] README architecture and project status updated.
- [ ] Phase 5 implementation summary completed.

### GitHub Closure

- [ ] Final SQL and relationship review completed.
- [ ] Final Git diff reviewed.
- [ ] Feature branch pushed.
- [ ] Phase 5 pull request created.
- [ ] Pull request reviewed and checks passed.
- [ ] Pull request merged into `main`.
- [ ] Local `main` synchronized.
- [ ] Feature branch deleted.
- [ ] GitHub Project issue/status updated.

---

## Phase 5 Status

**Implementation:** Complete.

**Automated validation:** Passed — 65 tests.

**Documentation:** In progress.

**GitHub closure:** Pending.

**Next planned phase:** Phase 6 — SQL Transformation Layer.

Phase 5 will be considered formally closed after documentation, architectural review, and GitHub pull-request activities are completed.
