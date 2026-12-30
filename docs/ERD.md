# Database Design & Entity Relationship Specifications (ERD)

## Project: Workshop Transformer Service Order Management API

---

## ডাটাবেজ ডিজাইন ফিলোসফি

1. **Normalization (3NF):** প্রতিটি ডাটা শুধুমাত্র একবার স্টোর করা হয়।
2. **Repair Cycle Pattern:** একটি ট্রান্সফরমার কখনো ডুপ্লিকেট এন্ট্রি হবে না। বারবার নষ্ট হলে শুধু নতুন `service_orders` রেকর্ড যুক্ত হবে।
3. **Referential Integrity:** প্রতিটি Foreign Key দৃঢ়ভাবে লিংকড থাকবে।

---

## মূল টেবিলগুলো

### 1. `manufacturers` Table (প্রস্তুতকারক কোম্পানি মাস্টার)

| Column Name      | Data Type    | Constraints                            | Description                         |
| :--------------- | :----------- | :------------------------------------- | :---------------------------------- |
| `id`             | UUID         | PRIMARY KEY, DEFAULT gen_random_uuid() | কোম্পানির ইউনিক আইডি                |
| `name`           | VARCHAR(100) | UNIQUE, NOT NULL                       | যেমন: Siemens, ABB, GE, Local Brand |
| `country_origin` | VARCHAR(50)  | NULLABLE                               | প্রস্তুতকারকের মূল দেশ              |
| `created_at`     | TIMESTAMP    | DEFAULT now()                          | রেকর্ড তৈরির সময়                   |

**Example Data:**

```
[

    {
        id: uuid-001,
        name: "Siemens",
        country_origin: "Germany"
    },
    {
        id: uuid-002
        , name: "ABB",
         country_origin: "Switzerland"
        },
    {
        id: uuid-003,
         name: "Local Brand XYZ",
          country_origin: "Bangladesh"
    }
]
```

---

### 2. `transformers` Table (ট্রান্সফরমার মাস্টার - Compact Version)

| Column Name        | Data Type     | Constraints                            | Description                                 |
| :----------------- | :------------ | :------------------------------------- | :------------------------------------------ |
| `id`               | UUID          | PRIMARY KEY, DEFAULT gen_random_uuid() | ট্রান্সফরমারের ইউনিক আইডি (সারাজীবনের জন্য) |
| `manufacturer_id`  | UUID          | FOREIGN KEY -> `manufacturers(id)`     | প্রস্তুতকারক কোম্পানি                       |
| `serial_number`    | VARCHAR(100)  | NOT NULL                               | প্রস্তুতকারক কর্তৃক খোদাইকৃত সিরিয়াল       |
| `kva`              | DECIMAL(6, 1) | NOT NULL                               | অনুমোদিত KVA রেটিং                          |
| `phase`            | ENUM          | NOT NULL                               | `SINGLE_PHASE`, `THREE_PHASE`               |
| `manufacture_year` | INT           | NOT NULL                               | উৎপাদনের বছর                                |
| `created_at`       | TIMESTAMP     | DEFAULT now()                          | ডাটাবেজে ফার্স্ট এন্ট্রির সময়              |

**Composite Unique Constraint:**
UNIQUE(serial_number, manufacturer_id)

_(একই কোম্পানির একই সিরিয়াল নম্বর কখনো ডুপ্লিকেট হবে না)_

**Example Data:**

```
[
    {
        id: uuid-t001,
        manufacturer_id: uuid-001 (Siemens),
        serial_number: "TR-2024-001",
        kva: 100,
        phase: "THREE_PHASE",
        manufacture_year: 2020
    },
    {
        id: uuid-t002,
        manufacturer_id: uuid-002 (ABB),
        serial_number: "TR-2024-001",
        kva: 50,
        phase: "SINGLE_PHASE",
        manufacture_year: 2022
    }
]
```

**Key Point:** একই সিরিয়াল নম্বর `Siemens` এবং `ABB`-র ক্ষেত্রে গ্রহণযোগ্য কারণ তারা ভিন্ন কোম্পানি। কিন্তু একই কোম্পানির দুটি ট্রান্সফরমারে একই সিরিয়াল হবে না।

---

### 3. `users` Table (সিস্টেম অ্যাডমিন ও অফিসার)

| Column Name   | Data Type    | Constraints                            | Description                                                      |
| :------------ | :----------- | :------------------------------------- | :--------------------------------------------------------------- |
| `id`          | UUID         | PRIMARY KEY, DEFAULT gen_random_uuid() | ইউজারের ইউনিক আইডি                                               |
| `name`        | VARCHAR(100) | NOT NULL                               | সম্পূর্ণ নাম                                                     |
| `phone`       | VARCHAR(20)  | UNIQUE, NOT NULL                       | মোবাইল নম্বর (লগইন ID হিসেবেও ব্যবহার হয়)                       |
| `password`    | VARCHAR(255) | NOT NULL                               | Bcrypt হ্যাশড পাসওয়ার্ড                                         |
| `designation` | VARCHAR(100) | NOT NULL                               | যেমন: Lineman Grade-1, JE, AGM ইত্যাদি                           |
| `role`        | ENUM         | NOT NULL                               | `LINEMAN_GRADE_1`, `JUNIOR_ENGINEER`, `AGM_EC`, `DGM_TECH`, `GM` |
| `office`      | VARCHAR(100) | NOT NULL                               | যে অফিসে কাজ করেন                                                |
| `created_at`  | TIMESTAMP    | DEFAULT now()                          | তৈরির সময়                                                       |
| `updated_at`  | TIMESTAMP    | AUTO UPDATE                            | আপডেটের সময়                                                     |

---

### 4. `workers` Table (ওয়ার্কশপের দক্ষ ও অদক্ষ শ্রমিক)

| Column Name                 | Data Type    | Constraints                            | Description                        |
| :-------------------------- | :----------- | :------------------------------------- | :--------------------------------- |
| `id`                        | UUID         | PRIMARY KEY, DEFAULT gen_random_uuid() | শ্রমিকের ইউনিক আইডি                |
| `name`                      | VARCHAR(100) | NOT NULL                               | পুরো নাম                           |
| `phone`                     | VARCHAR(20)  | UNIQUE, NOT NULL                       | প্রাথমিক মোবাইল নম্বর              |
| `backup_phone_number`       | VARCHAR(20)  | NULLABLE                               | জরুরি যোগাযোগের জন্য               |
| `address`                   | TEXT         | NOT NULL                               | বাসস্থান                           |
| `picture_url`               | VARCHAR(255) | NULLABLE                               | ছবির লিংক (AWS S3 বা CDN)          |
| `worker_type`               | ENUM         | NOT NULL                               | `SKILLED`, `UNSKILLED`             |
| `educational_qualification` | VARCHAR(100) | NULLABLE                               | পড়াশোনা (যেমন: SSC, HSC, Diploma) |
| `join_date`                 | DATE         | NOT NULL                               | চাকরিতে যোগদানের তারিখ             |
| `promotion_date`            | DATE         | NULLABLE                               | পদোন্নতির তারিখ (যদি থাকে)         |
| `join_reference_by`         | VARCHAR(100) | NULLABLE                               | যার রেফারেন্সে নিয়োগ পেয়েছেন     |
| `is_active`                 | BOOLEAN      | DEFAULT true                           | বর্তমানে সক্রিয় কিনা              |
| `created_at`                | TIMESTAMP    | DEFAULT now()                          | রেকর্ড তৈরির সময়                  |

---

### 5. `transformer_receiving` Table (ট্রান্সফরমার জমার রেকর্ড)

| Column Name           | Data Type    | Constraints                            | Description                                                       |
| :-------------------- | :----------- | :------------------------------------- | :---------------------------------------------------------------- |
| `id`                  | UUID         | PRIMARY KEY, DEFAULT gen_random_uuid() | রিসিভ ইভেন্টের আইডি                                               |
| `transformer_id`      | UUID         | FOREIGN KEY -> `transformers(id)`      | কোন ট্রান্সফরমার জমা হয়েছে                                       |
| `receiving_type`      | ENUM         | NOT NULL                               | `SALVAGE_DAMAGE`, `SALVAGE_GOOD`, `EXCESS_GOOD`, `CUSTOMER_OWNED` |
| `source_office`       | VARCHAR(100) | NOT NULL                               | যে অফিস থেকে এসেছে                                                |
| `received_date`       | DATE         | NOT NULL                               | জমা নেওয়ার তারিখ                                                 |
| `received_by_id`      | UUID         | FOREIGN KEY -> `users(id)`             | জমা নিয়েছেন কে (Lineman)                                         |
| `is_store_received`   | BOOLEAN      | DEFAULT false                          | স্টোর কিপার ফিজিক্যালি নিয়েছেন কিনা                              |
| `store_received_date` | DATE         | NULLABLE                               | স্টোরে গ্রহণের তারিখ                                              |
| `created_at`          | TIMESTAMP    | DEFAULT now()                          | রেকর্ড তৈরির সময়                                                 |

---

### 6. `salvage_damage_details` Table (নষ্ট ট্রান্সফরমারের বিস্তারিত তথ্য)

| Column Name                  | Data Type    | Constraints                                | Description                              |
| :--------------------------- | :----------- | :----------------------------------------- | :--------------------------------------- |
| `id`                         | UUID         | PRIMARY KEY, DEFAULT gen_random_uuid()     | আইডি                                     |
| `receiving_id`               | UUID         | FOREIGN KEY -> `transformer_receiving(id)` | জমার ইভেন্ট                              |
| `damage_date`                | DATE         | NOT NULL                                   | নষ্ট হওয়ার তারিখ                        |
| `install_date_before_damage` | DATE         | NOT NULL                                   | নষ্টের আগে কত তারিখে ইনস্টল ছিল          |
| `damage_reason`              | TEXT         | NOT NULL                                   | শর্ট-সার্কিট, ওভারলোড, ফিউজ ব্লো ইত্যাদি |
| `recommended_by_name`        | VARCHAR(100) | NOT NULL                                   | সুপারিশকারী অফিসার                       |
| `recommended_by_rank`        | VARCHAR(100) | NOT NULL                                   | Lineman Grade-1 / Line Tech              |
| `comments`                   | TEXT         | NULLABLE                                   | অতিরিক্ত মন্তব্য                         |
| `created_at`                 | TIMESTAMP    | DEFAULT now()                              | রেকর্ড তৈরির সময়                        |

---

### 7. `service_orders` Table (মেরামত/সার্ভিসিং এর অর্ডার - Repair Cycle)

| Column Name            | Data Type      | Constraints                                | Description                                    |
| :--------------------- | :------------- | :----------------------------------------- | :--------------------------------------------- |
| `id`                   | UUID           | PRIMARY KEY, DEFAULT gen_random_uuid()     | অর্ডারের ইউনিক আইডি                            |
| `order_number`         | VARCHAR(50)    | UNIQUE, NOT NULL                           | ফরম্যাট: `SO-YYYY-XXXXX` (যেমন: SO-2025-00001) |
| `transformer_id`       | UUID           | FOREIGN KEY -> `transformers(id)`          | কোন ট্রান্সফরমার মেরামত হচ্ছে                  |
| `receiving_id`         | UUID           | FOREIGN KEY -> `transformer_receiving(id)` | জমার ইভেন্ট (ট্র্যাকিং এর জন্য)                |
| `target_month`         | VARCHAR(20)    | NOT NULL                                   | যেমন: `January-2025`, `February-2025`          |
| `is_carried_forward`   | BOOLEAN        | DEFAULT false                              | আগের মাসের কাজ এ মাসে চলছে কিনা                |
| `current_repair_stage` | ENUM           | NOT NULL                                   | বর্তমান কাজের ধাপ                              |
| `total_cost`           | DECIMAL(12, 2) | DEFAULT 0.00                               | মোট মেরামত খরচ                                 |
| `initiated_by_id`      | UUID           | FOREIGN KEY -> `users(id)`                 | অর্ডার ইস্যু করেছেন কে (Lineman)               |
| `supervisor_id`        | UUID           | FOREIGN KEY -> `users(id)`                 | সুপারভাইজার (JE)                               |
| `start_date`           | DATE           | NOT NULL                                   | কাজ শুরু হয়েছে কত তারিখে                      |
| `completion_date`      | DATE           | NULLABLE                                   | কাজ শেষ হয়েছে কত তারিখে                       |
| `completion_status`    | ENUM           | DEFAULT `IN_PROGRESS`                      | `IN_PROGRESS`, `COMPLETED`, `ON_HOLD`          |
| `created_at`           | TIMESTAMP      | DEFAULT now()                              | অর্ডার তৈরির সময়                              |

**Key Point:** একটি ট্রান্সফরমার বারবার নষ্ট হলে:

1. ট্রান্সফরমার টেবিলে নতুন এন্ট্রি হয় না (পুরাতন `transformer_id` ব্যবহার হয়)।
2. `transformer_receiving` টেবিলে নতুন রিসিভ রেকর্ড তৈরি হয়।
3. `service_orders` টেবিলে নতুন অর্ডার তৈরি হয়।

উদাহরণ:

```
Transformer (id: uuid-t001) ট্রান্সফরমার
    ├─ Receiving #1 (Jan 2025) → Service Order #1 (SO-2025-00001)
    ├─ Receiving #2 (Apr 2025) → Service Order #2 (SO-2025-00050)
    └─ Receiving #3 (Jul 2025) → Service Order #3 (SO-2025-00100)
```

---

### 8. `repair_stages` Table (১৬টি ধাপের অগ্রগতি ট্র্যাকিং)

| Column Name           | Data Type     | Constraints                            | Description                                           |
| :-------------------- | :------------ | :------------------------------------- | :---------------------------------------------------- |
| `id`                  | UUID          | PRIMARY KEY, DEFAULT gen_random_uuid() | আইডি                                                  |
| `service_order_id`    | UUID          | FOREIGN KEY -> `service_orders(id)`    | কোন অর্ডারের কাজ এটি                                  |
| `stage_sequence`      | INT           | NOT NULL                               | ১, ২, ৩... ১৬ (অর্ডারের মধ্যে)                        |
| `stage_name`          | ENUM          | NOT NULL                               | `ISSUED`, `OPENED`, `INVENTORY_DONE`, ... `COMPLETED` |
| `wire_gauge_swg`      | VARCHAR(20)   | NULLABLE                               | যখন কয়েল খোলা হয়: SWG-12, SWG-16 ইত্যাদি            |
| `good_wire_weight_kg` | DECIMAL(8, 3) | NULLABLE                               | পুরাতন তারের ওজন (কেজি)                               |
| `new_wire_weight_kg`  | DECIMAL(8, 3) | NULLABLE                               | নতুন তারের ওজন (কেজি)                                 |
| `notes`               | TEXT          | NULLABLE                               | বিশেষ পর্যবেক্ষণ                                      |
| `completed_at`        | TIMESTAMP     | NOT NULL                               | ধাপটি সম্পন্ন হওয়ার সময়                             |
| `verified_by_id`      | UUID          | FOREIGN KEY -> `users(id)`             | ভেরিফাইকারী (Lineman/JE)                              |
| `created_at`          | TIMESTAMP     | DEFAULT now()                          | রেকর্ড তৈরির সময়                                     |

---

### 9. `service_order_assignments` Table (একটি অর্ডারে কতজন শ্রমিক কাজ করলো)

| Column Name        | Data Type | Constraints                            | Description                  |
| :----------------- | :-------- | :------------------------------------- | :--------------------------- |
| `id`               | UUID      | PRIMARY KEY, DEFAULT gen_random_uuid() | আইডি                         |
| `service_order_id` | UUID      | FOREIGN KEY -> `service_orders(id)`    | কোন অর্ডার                   |
| `worker_id`        | UUID      | FOREIGN KEY -> `workers(id)`           | কোন শ্রমিক                   |
| `assigned_stage`   | ENUM      | NOT NULL                               | যে স্টেজে দায়িত্ব পালন করলো |
| `assigned_by_id`   | UUID      | FOREIGN KEY -> `users(id)`             | কে দায়িত্ব দিলো (Lineman)   |
| `assignment_date`  | TIMESTAMP | DEFAULT now()                          | দায়িত্ব প্রদানের সময়       |

**Example:**

```
[
    {
        service_order: SO-2025-00001,
        worker_id: worker-w001,
        assigned_stage: TANKING_UP,
    },
    {
        service_order: SO-2025-00001,
        worker_id: worker-w002,
        assigned_stage: TANKING_UP
    },
    {
        service_order: SO-2025-00001,
        worker_id: worker-w003,
        assigned_stage: TANKING_UP
    }
]
    (একই অর্ডারের TANKING_UP ধাপে ৩ জন শ্রমিক কাজ করলো)
```

---

### 10. `parts` Table (ওয়ার্কশপ স্টোরের মালামাল মাস্টার)

| Column Name  | Data Type      | Constraints                            | Description                                     |
| :----------- | :------------- | :------------------------------------- | :---------------------------------------------- |
| `id`         | UUID           | PRIMARY KEY, DEFAULT gen_random_uuid() | পার্টের আইডি                                    |
| `name`       | VARCHAR(100)   | UNIQUE, NOT NULL                       | যেমন: 11KV Bushing, Transformer Oil, Cork Sheet |
| `unit`       | VARCHAR(20)    | NOT NULL                               | Liter, Pcs (Piece), Kg                          |
| `unit_price` | DECIMAL(10, 2) | NOT NULL                               | একক মূল্য                                       |
| `created_at` | TIMESTAMP      | DEFAULT now()                          | রেকর্ড তৈরির সময়                               |

**Example Data:**

```
[

    {
        id: uuid-p001,
        name: "11KV Bushing",
        unit: "Pcs",
        unit_price: 500.00
    },
    {
        id: uuid-p002,
        name: "Transformer Oil (Mineral)",
        unit: "Liter",
        unit_price: 450.00
    },
    {
        id: uuid-p003,
        name: "Copper Wire (SWG-16)",
        unit: "Kg",
        unit_price: 850.00
    }
];

```

---

### 11. `order_parts` Table (একটি অর্ডারে কোন পার্টস লেগেছে)

| Column Name        | Data Type      | Constraints                            | Description                                  |
| :----------------- | :------------- | :------------------------------------- | :------------------------------------------- |
| `id`               | UUID           | PRIMARY KEY, DEFAULT gen_random_uuid() | আইডি                                         |
| `service_order_id` | UUID           | FOREIGN KEY -> `service_orders(id)`    | কোন অর্ডার                                   |
| `part_id`          | UUID           | FOREIGN KEY -> `parts(id)`             | কোন পার্টস                                   |
| `quantity`         | DECIMAL(10, 3) | NOT NULL                               | কতটুকু ব্যবহার করা হয়েছে                    |
| `cost`             | DECIMAL(12, 2) | NOT NULL                               | `quantity * parts.unit_price` (ক্যালকুলেটেড) |
| `used_date`        | DATE           | NOT NULL                               | ব্যবহারের তারিখ                              |
| `created_at`       | TIMESTAMP      | DEFAULT now()                          | রেকর্ডের সময়                                |

**Example:**

```
[
    {
        service_order: SO-2025-00001,
        part: 11KV Bushing,
        quantity: 2,
        cost: 1000.00
    },
    {
        service_order: SO-2025-00001,
        part: Transformer Oil,
        quantity: 50,
        cost: 22500.00
    }
]
    (মোট খরচ: 23500.00)

```


---

### 12. `approvals` Table (কন্ডেম/ওয়ারেন্টি ক্লেইমের ৫-স্তরীয় অনুমোদন)
| Column Name | Data Type | Constraints | Description |
| :--- | :--- | :--- | :--- |
| `id` | UUID | PRIMARY KEY, DEFAULT gen_random_uuid() | আইডি |
| `service_order_id` | UUID | FOREIGN KEY -> `service_orders(id)` | কোন অর্ডার |
| `approval_type` | ENUM | NOT NULL | `CONDEMNATION`, `WARRANTY_CLAIM`, `CUSTOMER_ESTIMATE` |
| `step_level` | INT | NOT NULL | 1 (Lineman), 2 (JE), 3 (AGM), 4 (DGM), 5 (GM) |
| `reviewed_by_id` | UUID | FOREIGN KEY -> `users(id)` | অনুমোদনকারী অফিসার |
| `decision` | ENUM | NOT NULL | `PENDING`, `RECOMMENDED`, `APPROVED`, `REJECTED` |
| `comment` | TEXT | NULLABLE | মন্তব্য |
| `created_at` | TIMESTAMP | DEFAULT now() | অনুমোদনের সময় |

**Example Flow (Condemnation):**
```
    Step 1: Lineman initiates → decision: RECOMMENDED 
    Step 2: JE reviews → decision: RECOMMENDED 
    Step 3: AGM reviews → decision: APPROVED Step 
    4: DGM reviews → decision: APPROVED Step 
    5: GM final → decision: APPROVED ✓
```


---

### 13. `oil_tests` Table (Phase-2 Ready: অয়েল টেস্টের ডাটা)
| Column Name | Data Type | Constraints | Description |
| :--- | :--- | :--- | :--- |
| `id` | UUID | PRIMARY KEY, DEFAULT gen_random_uuid() | আইডি |
| `service_order_id` | UUID | FOREIGN KEY -> `service_orders(id)` | কোন অর্ডারের পরে |
| `test_type` | ENUM | NOT NULL | `WORKSHOP_CENTRIFUGED`, `SUBSTATION_EQUIPMENT`, `CONSUMER_TRANSFORMER` |
| `equipment_name` | VARCHAR(100) | NULLABLE | যেমন: 10MVA Power Transformer |
| `breakdown_voltage_bdv` | DECIMAL(5, 2) | NOT NULL | BDV টেস্ট (KV) |
| `dielectric_strength` | DECIMAL(5, 2) | NULLABLE | ডাই-ইলেকট্রিক শক্তি |
| `color_condition` | VARCHAR(50) | NULLABLE | Clear, Dark, Brown ইত্যাদি |
| `moisture_ppm` | DECIMAL(6, 2) | NULLABLE | জলীয় বাষ্পের পরিমাণ (ppm) |
| `test_passed` | BOOLEAN | NOT NULL | পাস করেছে কিনা |
| `tested_by_id` | UUID | FOREIGN KEY -> `users(id)` | টেস্টকারী |
| `test_date` | DATE | NOT NULL | টেস্টের তারিখ |
| `created_at` | TIMESTAMP | DEFAULT now() | রেকর্ড তৈরির সময় |

---

## রিলেশনশিপ ডায়াগ্রাম (Normalized Version)

```
                                                    ┌─────────────────────┐
                                                    │ manufacturers       │ 
                                                    │ (id, name, country) │
                                                    └──────────┬──────────┘ 
                                                               │1:N 
                                                               │ 
                                        ┌──────────────────────┴──────────────────────┐ 
                                        │                                             │ 
                                        ▼                                             ▼
                            ┌────────────────────┐                          ┌──────────────────────┐ 
                            │ transformers       │                          │ users                │ 
                            │ (id,               │  ◄────────────────────── │ (id, name, role...)  │ 
                            │ manufacturer_id,   │          FOREIGN KEY     │                      │ 
                            │ serial_number,     │                          └──────────────────────┘ 
                            │ kva, phase...)     │ 
                            └────────┬───────────┘ 
                                     │ 1:N 
                                     │ 
                            ┌────────▼──────────┐ 
                            │transformer_       │ 
                            │receiving          │                   
                            │(id, transformer_id, 
                            │ receiving_type...)│ 
                            └────────┬──────────┘ 
                                     │ 1:1 
                                     ▼ 
                            ┌──────────────────────┐ 
                            │salvage_damage_       │ 
                            │details               │ 
                            │(damage_date,         │ 
                            │ damage_reason...)    │ 
                            └──────────────────────┘          
                            ┌──────────────────────┐ 
                            │service_orders        │
                            │(id, order_number,    │◄──────┐ 
                            │ transformer_id...)   │       │ 
                            └────────┬─────────────┘       │ 
                                     │ 1:N                 │ FOREIGN KEY 
                                     │                     │ 
                            ┌────────▼─────────────┐       │ 
                            │repair_stages         │       │ 
                            │(stage_name, wire_...)│       │
                            └──────────────────────┘       │ 
                                                           │ 
                            ┌──────────────────────────────┘ 
                            │ 
                            ├─────► service_order_assignments ──► workers 
                            │ 
                            ├─────► order_parts ──────────► parts 
                            │ 
                            ├─────► approvals 
                            │ 
                            └─────► oil_tests (Phase-2)
                        
```


---

## Repair Cycle Example (বারবার নষ্ট ট্রান্সফরমার)

**Scenario:** একটি ট্রান্সফরমার (Siemens, Serial: TR-2024-001) তিনবার নষ্ট হয়েছে।

**Database Records:**
```

1. transformers (এক্সট্রি)
    id: uuid-t001 
    manufacturer_id: uuid-siemens 
    serial_number: TR-2024-001 
    kva: 100 
    phase: THREE_PHASE 
    manufacture_year: 2020 
    created_at: 2024-10-15 (প্রথম এন্ট্রির সময়)

1. transformer_receiving (প্রথম জমা)
   id: uuid-recv-001 
   transformer_id: uuid-t001 
   receiving_type: SALVAGE_DAMAGE 
   source_office: Zonal Office, Munshiganj 
   received_date: 2024-10-20→ service_orders (প্রথম সার্ভিস অর্ডার) 
   order_number: SO-2025-00001 
   transformer_id: uuid-t001 
   receiving_id: uuid-recv-001 
   target_month: October-2024 
   current_repair_stage: COMPLETED 
   completion_date: 2024-11-10

1. transformer_receiving (দ্বিতীয় জমা - ৬ মাস পর)
    id: uuid-recv-002 
    transformer_id: uuid-t001 (একই ট্রান্সফরমার!)
    receiving_type: SALVAGE_DAMAGE 
    source_office: Sub-Zonal Office, Nimtola
    received_date: 2025-04-15→ service_orders (দ্বিতীয় সার্ভিস অর্ডার) 
    order_number: SO-2025-00050 
    transformer_id: uuid-t001 
    receiving_id: uuid-recv-002 
    target_month: April-2025 
    current_repair_stage: IN_PROGRESS

1. transformer_receiving (তৃতীয় জমা)
    id: uuid-recv-003 
    transformer_id: uuid-t001 (পুনরায় একই!) 
    receiving_type: SALVAGE_DAMAGE 
    source_office: Electrical Division, Dhaka 
    received_date: 2025-07-20→ service_orders (তৃতীয় সার্ভিস অর্ডার) 
    order_number: SO-2025-00100 
    transformer_id: uuid-t001 
    receiving_id: uuid-recv-003 
    target_month: July-2025 
    current_repair_stage: OPENED

```


**বাস্তবিক সুবিধা:**
- ✓ ট্রান্সফরমারের সম্পূর্ণ ইতিহাস এক `transformer_id` দিয়ে ট্র্যাক করা যায়।
- ✓ ডাটা ডুপ্লিকেশন শূন্য।
- ✓ কোস্টিং, স্ট্যাটিস্টিক্স, রিপোর্ট সহজ।

---

## কী কী API Endpoints হবে?

**Transformer Management:**
- `POST /api/transformers` - নতুন ট্রান্সফরমার এন্ট্রি
- `GET /api/transformers/:id` - ট্রান্সফরমারের সম্পূর্ণ ইতিহাস দেখা
- `GET /api/transformers/:id/service-orders` - একটি ট্রান্সফরমারের সব সার্ভিস অর্ডার

**Service Order:**
- `POST /api/service-orders` - নতুন অর্ডার ইস্যু
- `PUT /api/service-orders/:id/stage` - স্টেজ আপডেট
- `GET /api/service-orders?month=January-2025` - মাসিক অর্ডার দেখা

**Worker Assignment:**
- `POST /api/service-orders/:id/assign-worker` - শ্রমিক যোগ করা
- `GET /api/workers/:id/assignments` - শ্রমিকের কাজের রেকর্ড

---