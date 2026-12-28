# Users Stories

## 1. Transformer Receiving and Inspection

### US-01: Salvage Damage Transformer Receive

As a Lineman Grade-1,
I want to record a damaged transformer received from a zonal, sub-zonal or head office, so that its receiving and damage information is preserved digitally.

Acceptance Criteria:
- Date is required
- Office name is required
- Transformer serial number is required
- KVA is required
- Phase is required
- Damage date is required
- Installation date before damage is required
- Damage reason is required
- Comment is optional
- Recommendation officer is required 
- Status is set to SALVAGE_DAMAGE_PENDING_RECEIPT

### US-02: Salvage Good Transformer Receive

As a Lineman Grade-1,
I wan to record a good transformer removed from the line, so that is test result and receiving information are stored.

Acceptance Criteria:
- Transformer serial number is required
- KVA and phase are required
- Test result is required
- Office name is required
- Comment is optional
- Recommendation officer is required
- Store receipt remains pending until received by the store keeper

### US-03: Excess Good Transformer  Receive

As a Lineman Grade-1, I want to record an unused transformer returned to the office, so that is can be tested and added to the available stock.

Acceptance Criteria:
- Source officer is required
- Transformer serial number is required
- KVA and phase are required
- Test result is required
- Recommendation is recorded
- Store receipt status is tracked

### US-04: Customer-owned Transformer Test

As a Lineman Grade-1, I want to record a customer-owned transformer test request, so that the customer transformer can be tested before connection.

Acceptance Criteria:
- Customer information is recorded
- Transformer serial number is recorded 
- KVA and phase are recorded
- Test fee recommendation is recorded
- Payment status is recorded
- Test report is recorded
- Required approval chain is tracked


---

## 2. Transformer Repair

### US-05: Create Repair Service Order

As a Lineman Grade-1, I want to create a service order for a transformer, so that worker can be assigned and the repair process can be monitored.

Acceptance Criteria:
- Service order number is generated
- Transformer is linked to the service order
- Issue date is recorded
- Assigned workers are recorded
- Work description is recorded
- Target month is recorded
- Current status is recorded

### US-06: Record Transformer Inventory

As a Lineman Grade-1, I want to record the inventory and damaged parts of transformer, so that required repair material can be estimated.

Acceptance Criteria:
- Inventory from can be uploaded or referenced
- Damaged parts are recorded
- Coil condition is recorded
- Wire condition and measurement are recorded
- Required materials are recorded
- Comments can be added

### US-07: Record Repair Progress

As a Lineman Grade-1, I want to update the repair stage, so that the current position of the transformer is known.

Possible stages:
- ISSUED_FOR_REPAIR
- OPENED
- INVENTORY_COMPLETED
- OIL_REMOVED
- BUSHING_REMOVED
- COIL_REMOVED
- CORE_OPENED
- WIRE_MEASURED
- REWINDING_COMPLETED
- CORE_ASSEMBLED
- HEATING_COMPLETED
- TANK_REPAIRED
- OIL_CENTRIFUGED
- TANKED_UP
- FINAL_TESTING
- RETURNED_TO_STORE


### US-08: Record Final Test

As a Lineman Grade-1, I want to record the final test result, so that the transformer can be declared good, send for further decision, or marked as failed.

Acceptance Criteria:
- Test date is recorded
- Test result is recorded
- Test details are recorded
- Comment is recorded
- Final status is selected
- Supervisor review can be requested

---

## 3. Approval and Decision

### US-09: Review by Junior Engineer

As a Junior Engineer, I want to review transformer records and repair updates, so that I can supervise and recommend the next action.


### US-10: Condemnation Approval

As an authorized officer, I want ot review an unrepairable transformer, so that it can be condemned only after the required approvals. 

Approval chain: 
Lineman/Technician 
➞ Junior Engineer
➞ AGM (E&C)
➞ DGM (Technical)
➞ GM

### US-11: Warranty Claim

As a Lineman Grade-1, I want to create a warranty claim record, so that the manufacture can be requested to replace the transformer.

Approval chain:
- Claim prepared by workshop
- Presented by DGM (Technical)
- Approved by GM


### US-12: Track Pending Work

As a Junior Engineer, I want to see pending and delayed repair orders, so that unfinished work can be planned for the next month.

### US-13: Monthly Repair Report

As a Junior Engineer, I want to see monthly issued, repaired, pending and condemned transformers, so that I can prepare a monthly report. 


### US-14: Search Transformer  History

As a authorized user, I want to search by serial number, so that the complete transformer history can be viewed.

### US-15: Audit Approval History

As an authorized user, I want to see who recommended, reviewed or approved a record, so that the decision history remains transparent.


