from datetime import date, timedelta
from typing import Annotated, List
from app.core.deps import get_current_user
from app.database import get_db
from app.models.cattle import Cattle
from app.models.insurance import InsuranceRecord
from app.models.user import User, UserRole
from app.schemas.insurance import (
    InsuranceCreate,
    InsuranceResponse,
    InsuranceUpdate,
)
from fastapi import APIRouter, Depends, HTTPException, Query, status
from sqlalchemy.orm import Session

router = APIRouter(prefix="/insurance", tags=["Insurance Management"])


@router.post("/", response_model=InsuranceResponse, status_code=status.HTTP_201_CREATED)
def create_or_update_insurance_policy(
    insurance_in: InsuranceCreate,
    current_user: Annotated[User, Depends(get_current_user)],
    db: Annotated[Session, Depends(get_db)],
):
    """Register or update an insurance policy and insured amount for a cow (Insurance People / Admin)."""
    if current_user.role not in [
        UserRole.INSURANCE_AGENT,
        UserRole.DAIRY_PERSON,
        UserRole.ADMIN,
    ]:
        raise HTTPException(
            status_code=status.HTTP_403_FORBIDDEN,
            detail="Only Insurance People (or authorized staff) can add or update cow insurance amounts.",
        )

    cattle = db.query(Cattle).filter(Cattle.id == insurance_in.cattle_id).first()
    if not cattle:
        raise HTTPException(status_code=404, detail="Cattle not found")

    # If policy number already exists for this cow, update its insured amount & dates
    existing = (
        db.query(InsuranceRecord)
        .filter(InsuranceRecord.policy_number == insurance_in.policy_number.strip())
        .first()
    )
    if existing:
        existing.provider_name = insurance_in.provider_name.strip()
        existing.start_date = insurance_in.start_date
        existing.expiry_date = insurance_in.expiry_date
        existing.sum_insured = insurance_in.sum_insured
        existing.premium_amount = insurance_in.premium_amount
        existing.is_active = insurance_in.is_active
        db.commit()
        db.refresh(existing)
        return existing

    policy = InsuranceRecord(**insurance_in.model_dump())
    db.add(policy)
    db.commit()
    db.refresh(policy)
    return policy


@router.put("/{policy_id}", response_model=InsuranceResponse)
def update_insurance_policy(
    policy_id: int,
    update_in: InsuranceUpdate,
    current_user: Annotated[User, Depends(get_current_user)],
    db: Annotated[Session, Depends(get_db)],
):
    """Update insurance coverage amount, premium, or validity for a cow."""
    if current_user.role not in [
        UserRole.INSURANCE_AGENT,
        UserRole.DAIRY_PERSON,
        UserRole.ADMIN,
    ]:
        raise HTTPException(
            status_code=status.HTTP_403_FORBIDDEN,
            detail="Only Insurance People are authorized to update cow insurance amounts.",
        )

    policy = db.query(InsuranceRecord).filter(InsuranceRecord.id == policy_id).first()
    if not policy:
        raise HTTPException(status_code=404, detail="Insurance policy not found")

    update_data = update_in.model_dump(exclude_unset=True)
    for field, value in update_data.items():
        if isinstance(value, str):
            value = value.strip()
        setattr(policy, field, value)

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