# Business Rules

## BR-01: Transformer Phase and KVA

### Single Phase
Allowed KVA:
- 5
- 10
- 15
- 25
- 37.5
- 50
- 75
- 100
- 167

### Three Phase
Allowed KVA:
- 50
- 100
- 200
- 250

A KVA value that does not match the selected phase must be rejected.

## BR-02: Transformer Serial Number

Every transformer must have a unique serial number.

## BR-03: Salvage Damage

A damaged transformer must contain:
- Damage date
- Installation date before damage
- Damage reason
- damage assessment
- Source office
- Recommendation information

## BR-04: Salvage Good and Excess Good

A good or excess transformer must have a test result before being recommended for store receipt.

## BR-05: Store Receipt

A transformer is not considered fully received into the store until store receipt is confirmed.

## BR-06: Repair Status

A repair status must follow the defined repair workflow. An invalid status must follow the defined repair workflow. An invalid status transition must be rejected.

## BR-07: Monthly Carry Forward

If an issued transformer is not repaired in the current month, its status remains pending and it is carried forward to the next month.

## BR-08: Condemnation

A transformer cannot be marked as condemned without the required approval chain.

## BR-09: Customer Transformer

A customer-owned transformer must have:
- Test request
- Test result
- Fee/payment status
- Required approval information

## BR-10: System Users

Workers will no directly use the system. Lineman Grade-1/Line Technician will create and update service order based on actual workshop work. 