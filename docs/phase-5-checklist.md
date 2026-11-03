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
- [ ] Map asset movement data.
- [ ] Map transportation budget data.
- [ ] Map operational exception data.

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

- [ ] Create FactShipment.
- [ ] Create FactTransportationCost.
- [ ] Create FactAssetMovement.
- [ ] Create FactTransportationBudget.
- [ ] Create FactOperationalException.
- [ ] Validate fact-table grain.
- [ ] Validate fact-to-dimension references.

## Validation

- [x] Validate dimension row counts.
- [ ] Validate fact row counts.
- [x] Validate no duplicate dimension business keys.
- [x] Validate referential integrity.
- [x] Validate unknown-member usage.
- [x] Validate date-key coverage.
- [x] Add automated model tests.

## Documentation

- [ ] Add dimensional-model diagram.
- [x] Document source-to-target mappings.
- [ ] Document model assumptions.
- [ ] Update README architecture/status.
- [ ] Complete Phase 5 summary.

## Closure

- [ ] Run full test suite.
- [ ] Review SQL model.
- [ ] Review Git diff.
- [ ] Push feature branch.
- [ ] Open Phase 5 pull request.
- [ ] Review PR.
- [ ] Merge into main.
- [ ] Sync local main.
- [ ] Delete feature branch.
- [ ] Update GitHub Project.