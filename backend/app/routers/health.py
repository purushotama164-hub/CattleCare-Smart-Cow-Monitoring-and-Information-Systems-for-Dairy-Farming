from datetime import date, timedelta
from typing import Annotated, List, Optional
from app.core.deps import get_current_user
from app.database import get_db
from app.models.cattle import Cattle
from app.models.health_record import HealthRecord
from app.models.user import User
from app.models.vaccination import Vaccination
from app.models.veterinary_visit import VeterinaryVisit
from app.schemas.health import (
    HealthRecordCreate,
    HealthRecordResponse,
    VaccinationCreate,
    VaccinationResponse,
    VeterinaryVisitCreate,
    VeterinaryVisitResponse,
)
from fastapi import APIRouter, Depends, HTTPException, Query, status
from sqlalchemy.orm import Session

router = APIRouter(tags=["Health & Veterinary Management"])


# ---------------- HEALTH RECORDS ----------------
@router.post("/health-records/", response_model=HealthRecordResponse, status_code=status.HTTP_201_CREATED)
def create_health_record(
    record_in: HealthRecordCreate,
    current_user: Annotated[User, Depends(get_current_user)],
    db: Annotated[Session, Depends(get_db)],
):
    """Add a new medical/health diagnosis record for a cow."""
    cattle = db.query(Cattle).filter(Cattle.id == record_in.cattle_id).first()
    if not cattle:
        raise HTTPException(status_code=404, detail="Cattle not found")

    record = HealthRecord(**record_in.model_dump())
    db.add(record)
    db.commit()
    db.refresh(record)
    return record


@router.get("/health-records/cattle/{cattle_id}", response_model=List[HealthRecordResponse])
def get_cattle_health_records(
    cattle_id: int,
    current_user: Annotated[User, Depends(get_current_user)],
    db: Annotated[Session, Depends(get_db)],
):
    """Retrieve full medical history for a specific cow."""
    cattle = db.query(Cattle).filter(Cattle.id == cattle_id).first()
    if not cattle:
        raise HTTPException(status_code=404, detail="Cattle not found")

    return (
        db.query(HealthRecord)
        .filter(HealthRecord.cattle_id == cattle_id)
        .order_by(HealthRecord.record_date.desc())
        .all()
    )


# ---------------- VACCINATIONS ----------------
@router.post("/vaccinations/", response_model=VaccinationResponse, status_code=status.HTTP_201_CREATED)
def create_vaccination(
    vaccination_in: VaccinationCreate,
    current_user: Annotated[User, Depends(get_current_user)],
    db: Annotated[Session, Depends(get_db)],
):
    """Record an administered vaccine and set the next due date for reminders."""
    cattle = db.query(Cattle).filter(Cattle.id == vaccination_in.cattle_id).first()
    if not cattle:
        raise HTTPException(status_code=404, detail="Cattle not found")

    vaccination = Vaccination(**vaccination_in.model_dump())
    db.add(vaccination)
    db.commit()
    db.refresh(vaccination)
    return vaccination


@router.get("/vaccinations/cattle/{cattle_id}", response_model=List[VaccinationResponse])
def get_cattle_vaccinations(
    cattle_id: int,
    current_user: Annotated[User, Depends(get_current_user)],
    db: Annotated[Session, Depends(get_db)],
):
    """Retrieve vaccination history for a specific cow."""
    cattle = db.query(Cattle).filter(Cattle.id == cattle_id).first()
    if not cattle:
        raise HTTPException(status_code=404, detail="Cattle not found")

    return (
        db.query(Vaccination)
        .filter(Vaccination.cattle_id == cattle_id)
        .order_by(Vaccination.administered_date.desc())
        .all()
    )


@router.get("/vaccinations/upcoming", response_model=List[VaccinationResponse])
def get_upcoming_vaccinations(
    current_user: Annotated[User, Depends(get_current_user)],
    db: Annotated[Session, Depends(get_db)],
    days_ahead: int = Query(30, description="Number of days ahead to check for due vaccines"),
):
    """List all upcoming vaccinations due within the specified days (Core Reminder feature)."""
    today = date.today()
    cutoff_date = today + timedelta(days=days_ahead)

    return (
        db.query(Vaccination)
        .filter(Vaccination.next_due_date >= today, Vaccination.next_due_date <= cutoff_date)
        .order_by(Vaccination.next_due_date.asc())
        .all()
    )


# ---------------- VETERINARY VISITS ----------------
@router.post("/vet-visits/", response_model=VeterinaryVisitResponse, status_code=status.HTTP_201_CREATED)
def create_vet_visit(
    visit_in: VeterinaryVisitCreate,
    current_user: Annotated[User, Depends(get_current_user)],
    db: Annotated[Session, Depends(get_db)],
):
    """Log a veterinary doctor's checkup visit, clinical notes, and recommendations."""
    cattle = db.query(Cattle).filter(Cattle.id == visit_in.cattle_id).first()
    if not cattle:
        raise HTTPException(status_code=404, detail="Cattle not found")

    visit = VeterinaryVisit(**visit_in.model_dump())
    db.add(visit)
    db.commit()
    db.refresh(visit)
    return visit


@router.get("/vet-visits/cattle/{cattle_id}", response_model=List[VeterinaryVisitResponse])
def get_cattle_vet_visits(
    cattle_id: int,
    current_user: Annotated[User, Depends(get_current_user)],
    db: Annotated[Session, Depends(get_db)],
):
    """Retrieve all veterinary visit logs for a specific cow."""
    cattle = db.query(Cattle).filter(Cattle.id == cattle_id).first()
    if not cattle:
        raise HTTPException(status_code=404, detail="Cattle not found")

    return (
        db.query(VeterinaryVisit)
        .filter(VeterinaryVisit.cattle_id == cattle_id)
        .order_by(VeterinaryVisit.visit_date.desc())
        .all()
    )