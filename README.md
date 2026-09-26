# CattleCare: Smart Cow Monitoring and Information System for Dairy Farming

**MCA Final Year Academic Project**

## 1. Project Purpose
CattleCare is a centralized digital management system designed for dairy farming. It replaces manual, error-prone paper notebooks and scattered records with a secure mobile platform. Each cow is uniquely tracked using its ear-tag ID across its entire lifecycle—including health checks, vaccinations, breeding cycles, insurance, and veterinary visits.

## 2. System Architecture
```text
Flutter Mobile App (Android)
        |
        | REST API (HTTP/JSON + JWT)
        v
FastAPI Backend (Python)
        |
        v
PostgreSQL Database