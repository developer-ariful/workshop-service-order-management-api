# Software Requirements Specification (SRS)
## Project: Workshop Transformer Service Order Management System
**Organization:** Munshiganj Palli Bidyut Samity  
**Author:** Md. Ariful Islam (Lineman Grade-1)  
**Supervisor:** Nazmul Ahasan (Junior Engineer)  
**Version:** 1.0.0  
**Date:** 29-12-26

---

## 1. Introduction
### 1.1 Purpose
এই স্পেসিফিকেশনের মূল উদ্দেশ্য হলো মুন্সীগঞ্জ পল্লী বিদ্যুৎ সমিতির ওয়ার্কশপে নষ্ট ও লাইন থেকে খোলা ট্রান্সফরমার গ্রহণ, পরীক্ষণ, মেরামত, যন্ত্রাংশ খরচ এবং অনুমোদন প্রক্রিয়াকে একটি স্বয়ংক্রিয় ও সেন্ট্রালাইজড REST API আর্কিটেকচারে রূপান্তর করা।

### 1.2 Scope
এই সিস্টেমটি মূলত ব্যাকএন্ড কোর ইঞ্জিন হিসেবে কাজ করবে যা ট্রান্সফরমারের লাইফসাইকেল (Receiving ➔ Repair Stages ➔ Testing ➔ Approval ➔ Store Handover) নিখুঁতভাবে ট্র্যাক করবে। সিস্টেমটি ওয়ার্কশপের অভ্যন্তরীণ কর্মকর্তা ও টেকনিক্যাল স্টাফদের ব্যবহারের জন্য সীমাবদ্ধ।

---

## 2. Overall Description
### 2.1 User Roles & Permissions Matrix
| Role | Receiving Entry | Create Service Order | Update Repair Stage | Condemn Approval | Assign Multiple Workers |
| :--- | :---: | :---: | :---: | :---: | :---: |
| **LINEMAN_GRADE_1** (Initiator) | Yes | Yes | Yes | Initiate | Yes |
| **JUNIOR_ENGINEER** (Supervisor) | Review | Review | Supervise | Level 1 Approve | View |
| **AGM_EC** (Authorized) | View | View | View | Level 2 Approve | View |
| **DGM_TECH** (Authority) | View | View | View | Level 3 Approve | View |
| **GM** (Final Authority) | View | View | View | Final Approve | View |

*নোট: ওয়ার্কশপের শ্রমিকরা সরাসরি সিস্টেমে ডাটা এন্ট্রি করবে না। তাদের কাজের তদারকি ও সার্ভিস অর্ডারের অগ্রগতি Lineman Grade-1/ Line Technician দ্বারা সিস্টেমে নথিভুক্ত হবে।*

---

## 3. Specific Functional Requirements (FR)

### 3.1 Transformer Registration & Validation

#### 3.1.1 Transformer Core Information
- **FR-1.1:** প্রতিটি ট্রান্সফরমারের রেকর্ডে নিচের ফিল্ডগুলো **বাধ্যতামূলক** থাকতে হবে:
  - `serial_number` (উৎপাদক নির্ধারিত)
  - `kva` (ক্ষমতা)
  - `manufacturer_company_name` (যেমন: Siemens, VE, GE, TS)
  - `manufacturer_year` (উৎপাদনের বছর)
  
- **FR-1.2:** একই সিরিয়াল নম্বর বিভিন্ন কোম্পানির ট্রান্সফরমারে থাকতে পারে, কিন্তু ডাটাবেজে `(serial_number, manufacturer_company_name)` এর কম্পোজিট কীটি ইউনিক হতে হবে।
  
  উদাহরণ (গ্রহণযোগ্য):
  ```
  serial_number: TR-2024-001, manufacturer: Siemens
  serial_number: TR-2024-001, manufacturer: VICAR (ভিন্ন কোম্পানি, ভিন্ন ট্রান্সফরমার)
  ```

#### 3.1.2 Phase & KVA Validation
- **FR-1.3:** ফেজ অনুযায়ী কঠোর KVA ভ্যালিডেশন থাকতে হবে:
  - `SINGLE_PHASE`: `[5, 10, 15, 25, 37.5, 50, 75, 100, 167]` KVA
  - `THREE_PHASE`: `[50, 100, 150, 200, 250, 300, 350, 500, 1000]` KVA
  
  অন্য কোনো KVA ভ্যালু ইনপুট দিলে সিস্টেম `400 Bad Request` ফিরিয়ে দেবে এবং বার্তা দেবে:
  ```json
  {
    "success": false,
    "message": "Invalid KVA for the selected phase",
    "allowedKVA": [50, 100, 150, 200, 250, 300, 350, 500, 1000]
  }
  ```

#### 3.1.3 Receiving Type Classification
- **FR-1.4:** রিসিভিং টাইপ অবশ্যই নিচের চারটির একটি হতে হবে:
  - `SALVAGE_DAMAGE`
  - `SALVAGE_GOOD`
  - `EXCESS_GOOD`
  - `CUSTOMER_OWNED`

#### 3.1.4 Salvage Damage Entry Requirements
- **FR-1.5:** `SALVAGE_DAMAGE` টাইপের এন্ট্রির ক্ষেত্রে নিচের ফিল্ডগুলো **বাধ্যতামূলক** হতে হবে:
  - `serial_number`
  - `kva`
  - `manufacturer_company_name`
  - `damage_date` (ক্ষতি হওয়ার তারিখ)
  - `install_date` (ইনস্টলেশন/স্থাপনের তারিখ)
  - `damage_reason` (ক্ষতির কারণ—যেমন: Short Circuit, Oil Leakage, Overheating, etc.)
  - `source_office` (কোন জোনাল/সাব-জোনাল/HQ থেকে এসেছে)
  - `recommendation_officer` (Lineman/Technician/JE এর নাম ও গ্রেড)
  - `comment` (optional)

---

### 3.2 Service Order Management

#### 3.2.1 Service Order Generation & Linking
- **FR-2.1:** সিস্টেমে সার্ভিস অর্ডার তৈরির সময় স্বয়ংক্রিয় ফরম্যাটে অর্ডার নম্বর তৈরি হবে:
  ```
  Format: SO-YYYY-XXXXX
  Example: SO-2025-00001, SO-2025-00002
  ```

- **FR-2.2:** একটি ট্রান্সফরমারের সাথে শুধুমাত্র **একটি সক্রিয় (Active) Service Order** থাকতে পারবে। পুরাতন অর্ডার সম্পন্ন হলে নতুন অর্ডার তৈরি করা যাবে।

#### 3.2.2 Multiple Workers Assignment
- **FR-2.3:** একটি সার্ভিস অর্ডারে **একাধিক শ্রমিক** একসাথে কাজ করতে পারবে। সিস্টেমে এভাবে রেকর্ড থাকবে:
  ```json
  {
    "serviceOrderId": "SO-2025-00001",
    "assignedWorkers": [
      {
        "workerId": "W-001",
        "workerName": "নাম",
        "workerType": "SKILLED", // or UNSKILLED
        "assignedStage": "CORE_SETTING",
        "assignedDate": "2025-01-15T09:30:00Z",
        "assignedBy": "Lineman Grade-1"
      },
      {
        "workerId": "W-002",
        "workerName": "নাম",
        "workerType": "UNSKILLED",
        "assignedStage": "CORE_SETTING",
        "assignedDate": "2025-01-15T09:30:00Z",
        "assignedBy": "Lineman Grade-1"
      }
    ]
  }
  ```

- **FR-2.4:** একটি specific repair stage-এর জন্য কতজন শ্রমিক প্রয়োজন তা নোট করা যাবে:
  ```
  CORE_SETTING: 2 workers
  COIL_REMOVAL: 2-3 workers
  REWINDING: 2-3 workers
  HEATING: 1-2 workers
  TANK_REPAIR: 3-4 workers
  OIL_CENTRIFUGE: 2 workers
  ASSEMBLY: 2-3 workers
  TANKING_UP: 10-12 workers (এই stage-এ সবচেয়ে বেশি শ্রমিক)
  ```

- **FR-2.5:** কর্মকর্তা (Lineman) যখন repair stage update করবেন, তখন সিস্টেম জিজ্ঞাসা করবে: "কতজন শ্রমিক এই stage-এ কাজ করেছে?" এবং নাম/আইডি রেকর্ড করবে।

#### 3.2.3 Carry-Forward Logic
- **FR-2.6:** কোনো মাসে ইস্যুকৃত ট্রান্সফরমার মেরামত সম্পন্ন না হলে তা স্বয়ংক্রিয়ভাবে `PENDING_CARRY_FORWARD` ফ্ল্যাগসহ পরবর্তী মাসের রোস্টারে যুক্ত হবে এবং মাসিক রিপোর্টে দেখানো হবে।

---

### 3.3 Repair Workflow Tracking (16-Stage Lifecycle)
- **FR-3.1:** মেরামতের অগ্রগতি নিচের নির্ধারিত ক্রমানুসারে আপডেট হতে হবে:
  ```
  ISSUED
  ➔ OPENED
  ➔ INVENTORY_DONE
  ➔ OIL_EXTRACTED
  ➔ COIL_REMOVED
  ➔ WIRE_REMOVE_&_MEASURED
  ➔ REWINDING
  ➔ CORE SETTING
  ➔ HEATING
  ➔ TANK_REPAIRED_&_PAINT
  ➔ OIL_CENTRIFUGED
  ➔ ASSEMBLED (Tankup করা)
  ➔ TESTING
  ➔ COMPLETED
  ```

- **FR-3.2:** কয়েল তার পরিমাপের ক্ষেত্রে নিচের তথ্য বাধ্যতামূলক:
  - `wire_gauge` (SWG: 12, 13, 14, 15, 16, 17, 18, 19, 20, 22)
  - `good_wire_weight_kg` (পুরাতন/ভালো তারের ওজন কেজিতে)
  - `new_wire_weight_kg` (নতুন তারের ওজন কেজিতে)
  - `measurement_date`
  - `measured_by` (Lineman/Worker name)

---

### 3.4 Spare Parts & Cost Accounting
- **FR-4.1:** সার্ভিস অর্ডারে ব্যবহৃত মালামাল যোগ করার ব্যবস্থা থাকতে হবে (যেমন: বুশিং, গ্যাসকেট, ট্রান্সফরমার অয়েল, কপার ওয়্যার, কোর ল্যামিনেশন)।
  
- **FR-4.2:** ব্যবহৃত পার্টসের পরিমাণের সাথে একক মূল্য গুণ হয়ে মোট মেরামত খরচ স্বয়ংক্রিয়ভাবে হিসাব হবে:
  ```
  Total Repair Cost = Σ(Part_Quantity × Unit_Price)
  ```

---

### 3.5 Cascaded Approval System
- **FR-5.1:** মেরামত অযোগ্য ট্রান্সফরমার কন্ডেম করার ক্ষেত্রে ৫ স্তরের অনুমোদন লগ থাকতে হবে:
  ```
  Lineman (Initiator) 
  ➔ JE (Recommended) 
  ➔ AGM (E&C) 
  ➔ DGM (Technical) 
  ➔ GM (Final Approved)
  ```
  প্রতিটি স্তরে timestamp, approval/rejection, এবং comment রেকর্ড হবে।

- **FR-5.2:** ওয়ারেন্টি সময়ের মধ্যে নষ্ট হওয়া ট্রান্সফরমারের ক্ষেত্রে প্রস্তুতকারক কোম্পানির কাছে ক্লেইমের জন্য DGM-এর উপস্থাপনা ও GM-এর অনুমোদন রেকর্ড সংরক্ষণ করতে হবে।

---

## 4. Non-Functional Requirements (NFR)

### 4.1 Security & Integrity
- **NFR-1.1:** প্রতিটি সংরক্ষিত পাসওয়ার্ড `bcrypt` (salt rounds >= 10) দ্বারা হ্যাশ করা থাকতে হবে।
- **NFR-1.2:** প্রতিটি রিকোয়েস্ট JSON Web Token (JWT) ভিত্তিক বিয়ারার অথেনটিকেশন দ্বারা যাচাইকৃত হতে হবে।
- **NFR-1.3:** ভূমিকা অনুযায়ী (RBAC) অননুমোদিত এন্ডপয়েন্টে অ্যাক্সেস নিলে `403 Forbidden` রিটার্ন করতে হবে।

### 4.2 Performance & Scalability
- **NFR-2.1:** ডাটাবেজের `serialNumber`, `orderNumber`, `status`, `manufacturer_company_name` ফিল্ডগুলোতে ইনডেক্সিং থাকতে হবে যাতে সার্চ কোয়েরি < ২০০ মিলিসেকেন্ডে সম্পন্ন হয়।
- **NFR-2.2:** বড় লিস্টের জন্য মেটাডাটা সহ পেজিনেশন (`page`, `limit`) বাধ্যতামূলক।

### 4.3 Reliability & Auditability
- **NFR-3.1:** কোনো সার্ভিস অর্ডারে মালামাল এন্ট্রি বা খরচ আপডেটের সময় ডেটাবেজ কনসিস্টেন্সির জন্য ACID ট্রানজ্যাকশন ব্যবহার করতে হবে।
- **NFR-3.2:** প্রতিটি রেকর্ডে `createdAt` এবং `updatedAt` টাইমস্ট্যাম্প স্বয়ংক্রিয়ভাবে সিস্টেমে বসবে।
- **NFR-3.3:** প্রতিটি গুরুত্বপূর্ণ পরিবর্তন (Approval, Status Update, Cost Change) `audit_log` টেবিলে সংরক্ষণ করা হবে যা পরে দেখা যাবে।

---

## 5. Data Constraints & Domain Rules

### 5.1 KVA Valid Values

- Single Phase: 5, 10, 15, 25, 37.5, 50, 75, 100, 167 
- Three Phase: 50, 100, 150, 200, 250, 300, 350, 500, 1000

### 5.2 Wire Gauge (SWG)

- Acceptable SWG: 12, 13, 14, 15, 16, 17, 18, 19, 20, 22

### 5.3 Transformer Receiving Types

- SALVAGE_DAMAGE: Damaged transformer from field 
- SALVAGE_GOOD: Good transformer removed from line
- EXCESS_GOOD: Taken but unused transformer 
- CUSTOMER_OWNED: Customer-purchased transformer for testing

### 5.4 Repair Stages

13 stages as defined in FR-3.1


---

## 6. API Response Format

সকল API endpoint একই ফরম্যাটে রেসপন্ড করবে:

**Success Response:**

```
{ 
    "success": true, 
    "message": "Operation successful",
    "data": { // Actual data }, 
    "timestamp": "2025-01-15T10:30:00Z" 
}
```

**Error Response:**
```
{
     "success": false, "message": "Error description",
     "error": { "code": "ERROR_CODE", "details": "More specific details if any" }, 
     "timestamp": "2025-01-15T10:30:00Z" 
}
```


---

## 7. Approval Chain Documentation

প্রতিটি অনুমোদনের পর:
```
{ 
    "approvalLevel": "JE", // or AGM, DGM, GM 
    "approvedBy": "Nazmul Ahasan", 
    "approvedAt": "2025-01-15T14:30:00Z", 
    "decision": "APPROVED", // or REJECTED 
    "comment": "Comments if any" 
}
```

---