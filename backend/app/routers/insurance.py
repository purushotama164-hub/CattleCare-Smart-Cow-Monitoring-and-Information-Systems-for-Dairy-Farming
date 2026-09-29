from datetime import date, timedelta
from typing import Annotated, List
from app.core.deps import get_current_user
from app.database import get_db
from app.models.cattle import Cattle
from app.models.insurance import InsuranceRecord
from app.models.user import User
from app.schemas.insurance import InsuranceCreate, InsuranceResponse
from fastapi import APIRouter, Depends, HTTPException, Query, status
from sqlalchemy.orm import Session

router = APIRouter(prefix="/insurance", tags=["Insurance Management"])


@router.post("/", response_model=InsuranceResponse, status_code=status.HTTP_201_CREATED)
def create_insurance_policy(
    insurance_in: InsuranceCreate,
    current_user: Annotated[User, Depends(get_current_user)],
    db: Annotated[Session, Depends(get_db)],
):
    """Register an insurance policy for a cow."""
    cattle = db.query(Cattle).filter(Cattle.id == insurance_in.cattle_id).first()
    if not cattle:
        raise HTTPException(status_code=404, detail="Cattle not found")

    # Check for duplicate policy number
    existing = (
        db.query(InsuranceRecord)
        .filter(InsuranceRecord.policy_number == insurance_in.policy_number.strip())
        .first()
    )
    if existing:
        raise HTTPException(
            status_code=400,
            detail=f"Policy number '{insurance_in.policy_number}' is already registered",
        )

    policy = InsuranceRecord(**insurance_in.model_dump())
    db.add(policy)
    db.commit()
    db.refresh(policy)
    return policy


@router.get("/cattle/{cattle_id}", response_model=List[InsuranceResponse])
def get_cattle_insurance_policies(
    cattle_id: int,
    current_user: Annotated[User, Depends(get_current_user)],
    db: Annotated[Session, Depends(get_db)],
):
    """Retrieve all insurance policies (current & past) for a specific cow."""
    cattle = db.query(Cattle).filter(Cattle.id == cattle_id).first()
    if not cattle:
        raise HTTPException(status_code=404, detail="Cattle not found")

    return (
        db.query(InsuranceRecord)
        .filter(InsuranceRecord.cattle_id == cattle_id)
        .order_by(InsuranceRecord.expiry_date.desc())
        .all()
    )


@router.get("/expiring-soon", response_model=List[InsuranceResponse])
def get_expiring_policies(
    current_user: Annotated[User, Depends(get_current_user)],
    db: Annotated[Session, Depends(get_db)],
    days_ahead: int = Query(30, description="Find policies expiring within N days"),
):
    """Find all active insurance policies expiring within the next N days (for renewal reminders)."""
    today = date.today()
    cutoff_date = today + timedelta(days=days_ahead)

    return (
        db.query(InsuranceRecord)
        .filter(
            InsuranceRecord.is_active == True,
            InsuranceRecord.expiry_date >= today,
            InsuranceRecord.expiry_date <= cutoff_date,
        )
        .order_by(InsuranceRecord.expiry_date.asc())
        .all()
    )