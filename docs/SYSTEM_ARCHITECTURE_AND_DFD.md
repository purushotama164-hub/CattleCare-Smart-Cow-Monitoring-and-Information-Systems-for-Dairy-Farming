# CattleCare: System Architecture, Data Flow & UML Design

**Course:** Master of Computer Applications (MCA)  
**Subject:** Major Project / System Design Document  

---

## 1. High-Level 3-Tier System Architecture

```text
+---------------------------------------------------------------------------------+
|                               PRESENTATION TIER                                 |
|                       Flutter Mobile & Web Client (Dart)                        |
|                                                                                 |
|   +-----------------------+ +-----------------------+ +---------------------+   |
|   |  Auth Gate & Login    | | Cattle List & Details | |  Live KPI Dashboard |   |
|   +-----------------------+ +-----------------------+ +---------------------+   |
|   +-----------------------+ +-----------------------+ +---------------------+   |
|   |  Health & Vaccines UI | | Gestation / Calving   | | QR Scanner & Viewer |   |
|   +-----------------------+ +-----------------------+ +---------------------+   |
|   +-------------------------------------------------------------------------+   |
|   |            ML Health-Risk Triage Card (Live Risk + Guidance)            |   |
|   +-------------------------------------------------------------------------+   |
+---------------------------------------------------------------------------------+
                                        |
                            JSON over HTTPS / REST API
                            Bearer JWT Access Tokens
                                        v
+---------------------------------------------------------------------------------+
|                              APPLICATION TIER                                   |
|                        FastAPI ASGI Server (Python 3.11+)                       |
|                                                                                 |
|   +-------------------+  +-------------------+  +----------------------------+  |
|   |   Auth Router     |  |   Cattle Router   |  |   Health & Vaccines Router |  |
|   | (OAuth2 + Bcrypt) |  | (CRUD & Tag Search|  |   (Due Date Calculation)   |  |
|   +-------------------+  +-------------------+  +----------------------------+  |
|   +-------------------+  +-------------------+  +----------------------------+  |
|   |  Breeding Router  |  |  Dashboard Router |  |     ML Decision Support    |  |
|   |  (~283-Day Cycle) |  |  (Aggregated KPIs)|  |    (Scikit-Learn Classifier)| |
|   +-------------------+  +-------------------+  +----------------------------+  |
|   +--------------------------------------------------------------------------+  |
|   |         SQLAlchemy 2.0 ORM Layer & Alembic Migration Engine              |  |
|   +--------------------------------------------------------------------------+  |
+---------------------------------------------------------------------------------+
                                        |
                                Connection Pool
                                        v
+---------------------------------------------------------------------------------+
|                                 DATA TIER                                       |
|                       PostgreSQL 15+ Relational DB                              |
|                                                                                 |
|   [users] ----------< [farms] ----------< [cattle]                              |
|                                               |                                 |
|          +-------------------+----------------+-------------------+             |
|          |                   |                |                   |             |
|          v                   v                v                   v             |
|  [health_records]    [vaccinations]   [breeding_records]  [insurance_records]   |
+---------------------------------------------------------------------------------+
```

---

## 2. Use Case Diagram

```mermaid
graph TD
    Farmer((Farmer))
    Vet((Veterinarian))
    Admin((Administrator))

    subgraph CattleCare System
        UC1[Register & Login]
        UC2[Add & Update Cattle Profile]
        UC3[Generate & View Ear-Tag QR]
        UC4[Search Cattle by Ear-Tag ID]
        UC5[Log Medical Diagnosis & Treatment]
        UC6[Record Vaccination & View Due Dates]
        UC7[Record Insemination & Track Calving]
        UC8[View Dashboard KPIs & Reminders]
        UC9[Get AI Health-Risk Triage Report]
        UC10[Manage User Roles & Farm Registry]
    end

    Farmer --> UC1
    Farmer --> UC2
    Farmer --> UC3
    Farmer --> UC4
    Farmer --> UC5
    Farmer --> UC6
    Farmer --> UC7
    Farmer --> UC8
    Farmer --> UC9

    Vet --> UC1
    Vet --> UC4
    Vet --> UC5
    Vet --> UC6
    Vet --> UC7
    Vet --> UC9

    Admin --> UC1
    Admin --> UC8
    Admin --> UC10
```

---

## 3. Data Flow Diagrams (DFD)

### 3.1 DFD Level 0 (Context Diagram)

```text
                  +-----------------------------------+
                  |                                   |
                  |   Credentials, Cattle Info,       |
                  |   Medical Logs, Insemination      |
                  v                                   |
           +--------------+                    +--------------+
           |              | -----------------> |              |
           |    Farmer    |                    |  CattleCare  |
           |              | <----------------- |    System    |
           +--------------+  Dashboard KPIs,   +--------------+
                             Reminders, QR,           ^
                             AI Risk Triage           |
                                                      |
                  +-----------------------------------+
                  | Clinical Diagnoses, Vaccines
                  v
           +--------------+
           |              |
           | Veterinarian |
           |              |
           +--------------+
```

### 3.2 DFD Level 1 (Detailed Subsystem Processes)

```text
 [Farmer / Vet]
       |
       | (Credentials)
       v
+--------------+     Verify Hash     +-------------+
| 1.0 Auth     | ------------------> | User DB     |
| Subsystem    | <------------------ |             |
+--------------+     JWT Token       +-------------+
       |
       | (Bearer Token + Requests)
       |
       +-------------------+--------------------+-------------------+
       |                   |                    |                   |
       v                   v                    v                   v
+--------------+    +--------------+     +--------------+    +--------------+
| 2.0 Cattle   |    | 3.0 Health & |     | 4.0 Breeding |    | 5.0 AI Risk  |
| Management   |    | Vaccines     |     | & Calving    |    | Triage       |
+--------------+    +--------------+     +--------------+    +--------------+
       |                   |                    |                   |
       | Ear-Tag           | Dose & Date Math   | ~283-Day Math     | Live Feature
       v                   v                    v                   | Extraction
+--------------+    +--------------+     +--------------+           v
| Cattle DB    |    | Medical DB   |     | Breeding DB  |    +--------------+
+--------------+    +--------------+     +--------------+    | 6.0 Scikit-  |
                                                             | Learn Model  |
                                                             +--------------+
                                                                    |
                                                             Risk + Guidance
                                                                    v
                                                             [Overview Tab]
```

---

## 4. Sequence Diagram: QR Scan & AI Health-Risk Triage

```mermaid
sequenceDiagram
    autonumber
    actor User as Farmer / Veterinarian
    participant Flutter as Flutter App
    participant API as FastAPI Backend
    participant DB as PostgreSQL DB
    participant ML as Scikit-Learn Model

    User->>Flutter: Tap Quick Scan / Enter Tag ID "1111"
    Flutter->>API: GET /api/v1/cattle/tag/1111
    API->>DB: SELECT * FROM cattle WHERE tag_id = '1111'
    DB-->>API: Cattle Record (ID: 2)
    API-->>Flutter: Cattle JSON (ID, Name, Breed)

    Flutter->>Flutter: Navigate to CattleDetailScreen(cattle_id=2)
    
    par Load Historical Records
        Flutter->>API: GET /api/v1/health-records/cattle/2
        API->>DB: Query health_records
        DB-->>API: Medical records
        API-->>Flutter: Return health records
    and Load Vaccines
        Flutter->>API: GET /api/v1/vaccinations/cattle/2
        API->>DB: Query vaccinations
        DB-->>API: Vaccination records
        API-->>Flutter: Return vaccinations
    and Load AI Triage
        Flutter->>API: GET /api/v1/ml/predict-risk/2
        API->>DB: Fetch age, vaccine count, last dose date, incidents, pregnancy
        DB-->>API: Raw Feature Vector
        API->>ML: model.predict_proba(features)
        ML-->>API: Risk Level ("Low Risk"), Probabilities (50.8%)
        API-->>Flutter: Risk, Confidence, Recommendations & Disclaimer
    end

    Flutter-->>User: Render Profile, Due Dates, and Color-Coded AI Triage Card
```
