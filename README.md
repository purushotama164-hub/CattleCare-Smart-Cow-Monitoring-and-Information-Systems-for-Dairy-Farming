# CattleCare: AI-Driven Cattle Health and Farm Monitoring System

This repository is being developed in incremental phases. The current milestone is Phase 1: architecture, system requirements, role model, and database design.

## Project status
- Phase 1: Completed
- Next phase: FastAPI backend scaffold and PostgreSQL configuration

## Project overview
CattleCare is a mobile-first cattle management platform for farmers, owners, veterinary workers, and field workers. It focuses on practical farm workflows such as cattle registration, health tracking, vaccination reminders, breeding and pregnancy records, insurance tracking, and AI-assisted health risk analysis.

## Key constraints
- Android-first Flutter mobile app
- Python FastAPI backend
- PostgreSQL + SQLAlchemy + Alembic
- Role-based access control
- AI component separated from main backend
- Offline-first local storage in mobile app

## Documentation
- [docs/Architecture.md](docs/Architecture.md)
- [docs/SRS.md](docs/SRS.md)
- [docs/ER-Diagram.md](docs/ER-Diagram.md)
- [docs/API.md](docs/API.md)

## Folder structure
```text
cattlecare/
├── backend/
│   ├── app/
│   │   ├── api/
│   │   ├── models/
│   │   ├── schemas/
│   │   ├── services/
│   │   ├── repositories/
│   │   ├── ai/
│   │   ├── core/
│   │   └── main.py
│   ├── tests/
│   ├── alembic/
│   ├── requirements.txt
│   └── .env.example
├── mobile/
│   ├── lib/
│   └── pubspec.yaml
├── admin-web/
├── docs/
├── README.md
└── .gitignore
```
