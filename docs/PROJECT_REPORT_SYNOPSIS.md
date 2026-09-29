# CattleCare: Project Report Synopsis & Academic Specification

**Master of Computer Applications (MCA) Final Year Project Report Outline**  
**Project Title:** CattleCare: Smart Cow Monitoring and Information System for Dairy Farming  

---

## CHAPTER 1: INTRODUCTION

### 1.1 Background & Motivation
In rural and semi-urban dairy farming, livestock records—such as vaccination dates, artificial insemination cycles, disease history, and milk yields—are traditionally recorded in physical paper registers or remembered by word-of-mouth. This causes:
1. **Missed Vaccination Windows:** Leading to preventable disease outbreaks like Foot-and-Mouth Disease (FMD) and Brucellosis.
2. **Untracked Gestation Periods:** Resulting in unassisted calvings and calf mortality.
3. **Loss of Livestock Pedigree:** Difficulty maintaining breed purity and insurance compliance.

### 1.2 Problem Statement
To engineer a secure, highly responsive, and fault-tolerant mobile-first livestock management and clinical decision support system capable of tracking cattle across their lifecycle via unique Ear-Tag identification, calculating bovine physiological dates, and predicting health risk levels using machine learning.

### 1.3 Project Objectives
- Provide a cross-platform mobile client (Flutter) for farmers and veterinary practitioners.
- Build an asynchronous RESTful backend (FastAPI) backed by an ACID-compliant relational store (PostgreSQL).
- Implement unique Ear-Tag tracking with instant on-device QR code generation and quick tag searching.
- Automate reproductive cycle calculations (gestation period ~283 days).
- Integrate an AI/ML Health-Risk Triage model (Scikit-Learn) with clinical decision support recommendations.

---

## CHAPTER 2: LITERATURE SURVEY & EXISTING SYSTEM ANALYSIS

| Metric | Existing Paper-Based System | CattleCare Automated Platform |
|---|---|---|
| **Identification** | Visual memory or manual ear notch | Unique digital Tag ID + Scannable QR Code |
| **Record Retrieval** | Minutes to hours searching paper books | < 100 milliseconds via indexed queries |
| **Vaccine Scheduling** | Manual wall calendars, often missed | Automated 30-day reminder pipeline |
| **Gestation Tracking** | Rough mental estimates | Algorithmic +283 days expected calving |
| **Health Triage** | Reactive (after cow stops eating) | Proactive ML triage based on health trajectory |

---

## CHAPTER 3: SYSTEM REQUIREMENTS SPECIFICATION (SRS)

### 3.1 Functional Requirements
- **FR1 (Authentication):** Multi-role registration (Farmer, Vet, Admin) with Bcrypt hashing and JWT bearer tokens.
- **FR2 (Cattle Management):** Register cattle with Ear-Tag ID, Breed, DOB, Status, and Shed location.
- **FR3 (QR Generation & Scan):** Generate valid QR matrix containing identification metadata.
- **FR4 (Medical Logging):** Log diagnosis, symptoms, treatments, and attending veterinarian.
- **FR5 (Vaccination Scheduling):** Record administered doses and generate next-due alerts.
- **FR6 (Gestation Calculation):** Automatically calculate expected calving date from insemination date.
- **FR7 (AI Decision Support):** Predict health-risk level (Low, Moderate, High) with confidence score.

### 3.2 Non-Functional Requirements
- **Performance:** API response times under 200ms under standard loads.
- **Security:** Passwords salted with bcrypt; all protected endpoints enforce JWT signature verification.
- **Reliability:** Relational integrity enforced via PostgreSQL foreign key constraints.
- **Usability:** High contrast Material Design 3 interface suitable for outdoor farm conditions.

---

## CHAPTER 4: MATHEMATICAL FORMULATIONS & ALGORITHMS

### 4.1 Bovine Gestation Date Algorithm
The gestation period of domestic cattle (*Bos taurus* and *Bos indicus*) averages **283 days** (ranging between 279 and 287 days depending on breed).

$$\text{Expected Calving Date} = \text{Insemination Date} + 283 \text{ days}$$

When an insemination event is submitted without a specified calving date, the system executes an automated date-shift transaction:
```python
if not expected_calving_date and insemination_date:
    expected_calving_date = insemination_date + timedelta(days=283)
```

### 4.2 Machine Learning Health-Risk Triage Formulation
The classification model employs an ensemble **Random Forest Classifier** composed of $B = 100$ decorrelated decision trees.

For each split in tree $b$, the Gini Impurity metric $I_G(p)$ is minimized:
$$I_G(p) = 1 - \sum_{k=1}^{K} p_k^2$$
Where $K = 3$ represents the class labels:
1. $\text{Class } 0$: Low Risk
2. $\text{Class } 1$: Moderate Risk
3. $\text{Class } 2$: High Risk

The feature vector $\mathbf{x} \in \mathbb{R}^5$ comprises:
$$\mathbf{x} = [\text{age\_months}, \text{vaccine\_count}, \text{days\_since\_last\_vaccine}, \text{past\_health\_incidents}, \text{is\_pregnant}]$$

Final predicted class probability:
$$P(Y = k \mid \mathbf{x}) = \frac{1}{B} \sum_{b=1}^{B} f_b(k \mid \mathbf{x})$$

---

## CHAPTER 5: DATABASE NORMALIZATION (1NF, 2NF, 3NF PROOFS)

1. **First Normal Form (1NF):**
   - Each table has a primary key (`id`).
   - Every column contains atomic (indivisible) values. No repeating groups or array strings are used for multi-valued attributes.
2. **Second Normal Form (2NF):**
   - The schema is in 1NF.
   - All non-key attributes are fully functionally dependent on the entire primary key (no partial dependencies, as single-column surrogate keys `id` are used).
3. **Third Normal Form (3NF):**
   - The schema is in 2NF.
   - There are no transitive dependencies: non-key attributes depend only on the primary key, and not on other non-key attributes (e.g., Farm details are separated into `farms`, not duplicated on `cattle`).
