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

- [ ] Create DimDate.
- [ ] Create DimCustomer.
- [ ] Create DimCarrier.
- [ ] Create DimRegion.
- [ ] Create DimLocation.
- [ ] Create DimRoute.
- [ ] Create DimAsset.
- [ ] Add unknown dimension members.
- [ ] Validate surrogate keys.
- [ ] Validate business-key uniqueness.

## Facts

- [ ] Create FactShipment.
- [ ] Create FactTransportationCost.
- [ ] Create FactAssetMovement.
- [ ] Create FactTransportationBudget.
- [ ] Create FactOperationalException.
- [ ] Validate fact-table grain.
- [ ] Validate fact-to-dimension references.

## Validation

- [ ] Validate dimension row counts.
- [ ] Validate fact row counts.
- [ ] Validate no duplicate dimension business keys.
- [ ] Validate referential integrity.
- [ ] Validate unknown-member usage.
- [ ] Validate date-key coverage.
- [ ] Add automated model tests.

## Documentation

- [ ] Add dimensional-model diagram.
- [ ] Document source-to-target mappings.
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