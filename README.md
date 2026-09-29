# CattleCare: Smart Cow Monitoring and Information System for Dairy Farming

[![FastAPI](https://img.shields.io/badge/FastAPI-0.110+-009688?logo=fastapi&logoColor=white)](https://fastapi.tiangolo.com)
[![Flutter](https://img.shields.io/badge/Flutter-3.x-02569B?logo=flutter&logoColor=white)](https://flutter.dev)
[![PostgreSQL](https://img.shields.io/badge/PostgreSQL-15+-336791?logo=postgresql&logoColor=white)](https://www.postgresql.org)
[![Python](https://img.shields.io/badge/Python-3.11+-3776AB?logo=python&logoColor=white)](https://python.org)
[![Scikit-Learn](https://img.shields.io/badge/Scikit--Learn-1.4+-F7931E?logo=scikitlearn&logoColor=white)](https://scikit-learn.org)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)

**Degree:** Master of Computer Applications (MCA) Final Year Project  
**Domain:** Smart Agriculture, Dairy Herd Management & Machine Learning Decision Support  

---

## 📋 Executive Overview

**CattleCare** is a production-grade digital dairy farming platform designed to replace error-prone paper ledgers, fragmented WhatsApp notes, and manual registers with an integrated mobile and cloud solution. 

CattleCare empowers small-to-large dairy farmers, veterinarians, and farm managers to track each cow throughout its entire lifecycle using unique **Ear-Tag IDs** and **scannable QR Codes**. It automates vaccination reminder scheduling, calculates bovine gestation cycles (~283 days), and delivers intelligent **AI/ML Health-Risk Triage** powered by Scikit-Learn to proactively flag vulnerable cattle before severe outbreaks occur.

---

## 🌟 Key Functional Features

| Feature Module | Technical Implementation | Description |
|---|---|---|
| **Cattle Lifecycle Management** | PostgreSQL + FastAPI + Flutter | Complete profile tracking per cow (Tag ID, Name, Breed, Gender, Status, DOB, Shed/Stall, Notes). |
| **Instant Ear-Tag QR Code** | `qr_flutter` (Client) | Generates high-contrast QR codes directly on-device with cow identification metadata for physical ear-tag laminate printing. |
| **Quick Ear-Tag Search** | Indexed Tag Lookup (`ilike`) | Farmers and visiting veterinarians can look up cattle profiles by tag or scan without typing IDs manually. |
| **Health & Medical Records** | Relational Models + Timestamps | Logs clinical diagnoses (e.g., Mastitis, Foot Rot), observed symptoms, treatments administered, and veterinarian details. |
| **Vaccine Scheduling & Reminders** | Date Math + Automated Query | Tracks administered doses (FMD, Brucellosis, Blackleg) with auto-calculated next-due dates and automated reminder alerts. |
| **Breeding & Gestation Tracking** | ~283-Day Bovine Cycle Algorithm | Logs Artificial Insemination (AI) dates, straw/sire IDs, auto-calculates expected calving date, and monitors pregnancy stages. |
| **Insurance Policy Management** | Policy Registry & Expiry Tracking | Tracks policy number, insurance provider, sum insured, premium, and active coverage status. |
| **Live KPI Dashboard** | Aggregated DB Queries | Live summary cards showing Total Herd, Active Cows, Vaccinations Due, Pregnant Cows, and Cows Under Treatment. |
| **AI Health-Risk Triage** | Random Forest Classifier (Scikit-Learn) | Live decision-support model assessing age, vaccination history, days since booster, past illnesses, and pregnancy to output risk level and recommendations. |

---

## 🏗️ System Architecture

```text
+-------------------------------------------------------------+
|                     PRESENTATION TIER                       |
|           Flutter Mobile & Web Client (Dart)                |
|  - Material Design 3 (Forest Green / Dairy Theme)           |
|  - Role-Based Navigation (Farmer, Vet, Worker)              |
|  - Live Dashboard KPIs, Ear-Tag QR Generator & Scanner      |
+-------------------------------------------------------------+
                              |
                     HTTPS / REST API
                     JWT Bearer Tokens
                              v
+-------------------------------------------------------------+
|                      APPLICATION TIER                       |
|              FastAPI Micro-Framework (Python)               |
|  - Asynchronous Request Processing (Uvicorn / ASGI)         |
|  - Passlib (Bcrypt) Password Hashing & PyJWT Verification   |
|  - Alembic Database Migration Management                    |
|  - Scikit-Learn Random Forest Health-Risk Inference Engine  |
+-------------------------------------------------------------+
                              |
                    SQLAlchemy 2.0 ORM
                              v
+-------------------------------------------------------------+
|                        DATA TIER                            |
|                 PostgreSQL Relational DB                    |
|  - Normalized 3NF Relational Tables                         |
|  - Strict Foreign Key Constraints & Cascading Deletes       |
|  - B-Tree Indexes on Ear-Tag IDs, Dates, & Foreign Keys     |
+-------------------------------------------------------------+
```

---

## 🛠️ Technology Stack

- **Frontend:** Flutter SDK 3.x, Dart 3.x, `provider`, `http`, `qr_flutter`, `intl`
- **Backend API:** Python 3.11+, FastAPI 0.110+, Uvicorn, Pydantic V2
- **Database:** PostgreSQL 15+, SQLAlchemy 2.0 ORM, Psycopg2 / Psycopg 3
- **Database Migrations:** Alembic 1.13+
- **Machine Learning:** Scikit-Learn 1.4+, Pandas, NumPy, Joblib
- **Security:** OAuth2 Password Bearer, PyJWT (HS256), Bcrypt (Password Hashing)
- **Testing:** Pytest 9.x, `httpx` (Backend), Flutter Test (Frontend)

---

## 🗄️ Database Entity-Relationship (ER) Overview

```mermaid
erDiagram
    USERS ||--o{ FARMS : "owns"
    FARMS ||--o{ CATTLE : "houses"
    CATTLE ||--o{ HEALTH_RECORDS : "has"
    CATTLE ||--o{ VACCINATIONS : "receives"
    CATTLE ||--o{ BREEDING_RECORDS : "undergoes"
    CATTLE ||--o{ INSURANCE_RECORDS : "covered_by"
    CATTLE ||--o{ VETERINARY_VISITS : "inspected_in"

    USERS {
        int id PK
        string email UK
        string hashed_password
        string full_name
        string role
        string phone_number
        boolean is_active
        datetime created_at
    }

    FARMS {
        int id PK
        int owner_id FK
        string name
        string location
        string contact_number
        datetime created_at
    }

    CATTLE {
        int id PK
        string tag_id UK
        int farm_id FK
        string name
        string breed
        string gender
        date date_of_birth
        string status
        string location_or_shed
        string notes
        datetime created_at
    }

    HEALTH_RECORDS {
        int id PK
        int cattle_id FK
        date record_date
        string diagnosis
        string symptoms
        string treatment
        string vet_name
        string status
        string notes
    }

    VACCINATIONS {
        int id PK
        int cattle_id FK
        string vaccine_name
        date administered_date
        date next_due_date
        string batch_number
        string administered_by
    }

    BREEDING_RECORDS {
        int id PK
        int cattle_id FK
        date insemination_date
        string sire_details
        boolean is_pregnant
        date expected_calving_date
        date calving_date
        string calving_outcome
    }

    INSURANCE_RECORDS {
        int id PK
        int cattle_id FK
        string provider_name
        string policy_number UK
        date start_date
        date expiry_date
        decimal sum_insured
        decimal premium_amount
    }
```

---

## 🚀 Installation and Setup Guide

### 1. Prerequisites
- **Python:** 3.11 or higher
- **Flutter SDK:** 3.22 or higher
- **PostgreSQL:** 14 or higher (Running locally or remote)
- **Node.js / Chrome:** For Flutter Web testing

---

### 2. Backend Setup

1. Open PowerShell and navigate to the backend folder:
   ```powershell
   cd C:\Users\purus\CattleCare_MCA\backend
   ```

2. Create and activate a Python virtual environment:
   ```powershell
   python -m venv venv
   .\venv\Scripts\Activate.ps1
   ```

3. Install required dependencies:
   ```powershell
   pip install -r requirements.txt
   ```

4. Configure environment variables in `backend/.env`:
   ```ini
   PROJECT_NAME="CattleCare"
   PROJECT_VERSION="1.0.0"
   DB_HOST=localhost
   DB_PORT=5432
   DB_USER=postgres
   DB_PASSWORD=your_postgres_password
   DB_NAME=cattlecare_mca_db
   SECRET_KEY=cattlecare-secret-key-super-secure-change-in-prod-2026-mca
   ```

5. Run database migrations with Alembic:
   ```powershell
   alembic upgrade head
   ```

6. Train and export the Scikit-Learn ML Model:
   ```powershell
   python -m app.ml.train_model
   ```

7. Start the FastAPI development server:
   ```powershell
   uvicorn app.main:app --reload
   ```
   - **Interactive API Documentation (Swagger UI):** `http://127.0.0.1:8000/docs`
   - **Alternative ReDoc Docs:** `http://127.0.0.1:8000/redoc`

---

### 3. Frontend Setup

1. In a new terminal, navigate to the frontend folder:
   ```powershell
   cd C:\Users\purus\CattleCare_MCA\frontend
   ```

2. Fetch Flutter packages:
   ```powershell
   flutter pub get
   ```

3. Verify codebase health:
   ```powershell
   flutter analyze
   ```

4. Launch the application in Chrome (Web) or Android Device/Emulator:
   ```powershell
   flutter run -d chrome
   ```

---

## 🧪 Automated Testing Suite

### Running Backend Tests (`pytest`)
From `C:\Users\purus\CattleCare_MCA\backend`:
```powershell
.\venv\Scripts\python -m pytest -v -p no:warnings
```
**Test Coverage Includes (21 Automated Tests):**
- `test_01_health.py`: Root `/`, `/health`, and `/health/db` connectivity.
- `test_02_auth.py`: Registration, duplicate rejection, login validation, token issuance, profile `/auth/me`, and 401 unauthorized guards.
- `test_03_cattle.py`: CRUD cattle, Ear-Tag uniqueness, Ear-Tag lookup `/cattle/tag/{tag_id}`, and search filtering.
- `test_04_records.py`: Health records, vaccine due date calculation, and AI breeding gestation (~283 days auto-calculation).
- `test_05_dashboard.py`: Live stats KPIs calculation and dynamic reminder feed.
- `test_06_ml_risk.py`: Scikit-learn inference, confidence score, triage recommendations, and ethical veterinary disclaimer.

### Running Frontend Tests (`flutter test`)
From `C:\Users\purus\CattleCare_MCA\frontend`:
```powershell
flutter test
```

---

## 🛡️ Ethical AI & Medical Disclaimer

The CattleCare Machine Learning Health-Risk Triage component is engineered strictly as a **Clinical Decision Support System (CDSS)** for agricultural risk prioritization. It assists dairy farmers and veterinarians by flagging animals requiring prioritized clinical inspection. It is **not** a substitute for professional veterinary diagnosis, surgical intervention, or prescription medication.

---

## 👨‍💻 Project Information

- **Author:** MCA Candidate
- **Institution:** MCA Department
- **Academic Year:** 2025–2026
- **Repository:** CattleCare MCA Project