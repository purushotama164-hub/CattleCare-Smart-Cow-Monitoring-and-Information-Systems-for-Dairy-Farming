from datetime import timedelta
from typing import Annotated, List
from app.core.deps import get_current_user
from app.database import get_db
from app.models.breeding import BreedingRecord
from app.models.cattle import Cattle
from app.models.user import User
from app.schemas.breeding import BreedingCreate, BreedingResponse, BreedingUpdate
from fastapi import APIRouter, Depends, HTTPException, status
from sqlalchemy.orm import Session

router = APIRouter(prefix="/breeding", tags=["Breeding & Calving Management"])


@router.post("/", response_model=BreedingResponse, status_code=status.HTTP_201_CREATED)
def record_breeding(
    breeding_in: BreedingCreate,
    current_user: Annotated[User, Depends(get_current_user)],
    db: Annotated[Session, Depends(get_db)],
):
    """Record an insemination.

    Rule:
    1. Auto-calculates expected calving date (~283 days gestation) if not provided.
    2. If the cow takes insemination another time before calving, drops the older
       expected_calving_date WITHOUT deleting the older insemination record/date.
    """
    cattle = db.query(Cattle).filter(Cattle.id == breeding_in.cattle_id).first()
    if not cattle:
        raise HTTPException(status_code=404, detail="Cattle not found")

    # Drop older expected_calving_date on any prior un-calved breeding records for this cow
    prior_uncalved_records = (
        db.query(BreedingRecord)
        .filter(
            BreedingRecord.cattle_id == breeding_in.cattle_id,
            BreedingRecord.calving_date.is_(None),
        )
        .all()
    )
    for old_rec in prior_uncalved_records:
        old_rec.expected_calving_date = None
        old_rec.is_pregnant = False

    data = breeding_in.model_dump()

    # Smart Feature: Bovine gestation period is typically ~283 days
    if not data.get("expected_calving_date") and data.get("insemination_date"):
        data["expected_calving_date"] = data["insemination_date"] + timedelta(days=283)

    record = BreedingRecord(**data)
    db.add(record)
    db.commit()
    db.refresh(record)
    return record


@router.get("/cattle/{cattle_id}", response_model=List[BreedingResponse])
def get_cattle_breeding_history(
    cattle_id: int,
    current_user: Annotated[User, Depends(get_current_user)],
    db: Annotated[Session, Depends(get_db)],
):
    """Get the full breeding and calving history for a cow."""
    cattle = db.query(Cattle).filter(Cattle.id == cattle_id).first()
    if not cattle:
        raise HTTPException(status_code=404, detail="Cattle not found")

    return (
        db.query(BreedingRecord)
        .filter(BreedingRecord.cattle_id == cattle_id)
        .order_by(BreedingRecord.insemination_date.desc())
        .all()
    )


@router.put("/{record_id}", response_model=BreedingResponse)
def update_breeding_record(
    record_id: int,
    update_in: BreedingUpdate,
    current_user: Annotated[User, Depends(get_current_user)],
    db: Annotated[Session, Depends(get_db)],
):
    """Update pregnancy confirmation (positive/negative) or record calving outcome."""
    record = db.query(BreedingRecord).filter(BreedingRecord.id == record_id).first()
    if not record:
        raise HTTPException(status_code=404, detail="Breeding record not found")

    update_data = update_in.model_dump(exclude_unset=True)
    for field, value in update_data.items():
        setattr(record, field, value)

    db.commit()
    db.refresh(record)
    return record