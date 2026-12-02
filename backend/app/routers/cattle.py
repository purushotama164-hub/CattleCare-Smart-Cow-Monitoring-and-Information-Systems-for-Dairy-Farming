from datetime import date
from typing import Annotated, List, Optional
from app.core.deps import get_current_user
from app.database import get_db
from app.models.breeding import BreedingRecord
from app.models.cattle import Cattle, CattleStatus
from app.models.cattle_sale import CattleSale
from app.models.farm import Farm
from app.models.health_record import HealthRecord, HealthStatus
from app.models.insurance import InsuranceRecord
from app.models.tag_replacement import TagReplacement
from app.models.user import User, UserRole
from app.models.vaccination import Vaccination
from app.schemas.cattle import (
    CattleCreate,
    CattleHealthCertificateResponse,
    CattleResponse,
    CattleSaleCreate,
    CattleSaleResponse,
    CattleUpdate,
    TagReplacementCreate,
    TagReplacementResponse,
)
import os
import uuid
from app.services.ml_service import ml_predictor
from fastapi import APIRouter, Depends, File, HTTPException, Query, UploadFile, status
from sqlalchemy.orm import Session

router = APIRouter(prefix="/cattle", tags=["Cattle Management"])


@router.post("/", response_model=CattleResponse, status_code=status.HTTP_201_CREATED)
def add_cattle(
    cattle_in: CattleCreate,
    current_user: Annotated[User, Depends(get_current_user)],
    db: Annotated[Session, Depends(get_db)],
):
    """Register a new cow with a unique Ear-Tag ID.

    Rule: Only Field Veterinary Personnel (field_worker / veterinarian / admin) are permitted to add a cow.
    """
    if current_user.role not in [
        UserRole.FIELD_WORKER,
        UserRole.VETERINARIAN,
        UserRole.ADMIN,
    ]:
        raise HTTPException(
            status_code=status.HTTP_403_FORBIDDEN,
            detail="Only Field Veterinary Personnel are authorized to register a new cow.",
        )

    # 1. Resolve target farmer's farm (by owner_unique_id, farm_id, or default farmer farm)
    farm = None
    if cattle_in.owner_unique_id and cattle_in.owner_unique_id.strip():
        owner_user = (
            db.query(User)
            .filter(User.unique_id == cattle_in.owner_unique_id.strip().upper())
            .first()
        )
        if owner_user:
            farm = db.query(Farm).filter(Farm.owner_id == owner_user.id).first()
            if not farm:
                farm = Farm(
                    name=f"{owner_user.full_name}'s Dairy Farm",
                    owner_id=owner_user.id,
                    location="Main Dairy Shed",
                )
                db.add(farm)
                db.commit()
                db.refresh(farm)

    if not farm and cattle_in.farm_id:
        farm = db.query(Farm).filter(Farm.id == cattle_in.farm_id).first()

    if not farm:
        farm = db.query(Farm).order_by(Farm.id.asc()).first()
        if not farm:
            farm = Farm(
                name="CattleCare Registered Dairy Farm",
                owner_id=current_user.id,
                location="Main Dairy Shed",
            )
            db.add(farm)
            db.commit()
            db.refresh(farm)

    # 2. Check if Ear-Tag ID already exists
    tag_clean = cattle_in.tag_id.strip().upper()
    existing_tag = db.query(Cattle).filter(Cattle.tag_id == tag_clean).first()
    if existing_tag:
        raise HTTPException(
            status_code=400,
            detail=f"Cattle with Ear-Tag ID '{tag_clean}' already exists in the system",
        )

    # 3. Create cattle linked to the verified farm
    cattle = Cattle(
        tag_id=tag_clean,
        name=cattle_in.name,
        breed=cattle_in.breed,
        gender=cattle_in.gender,
        date_of_birth=cattle_in.date_of_birth,
        farm_id=farm.id,
        status=cattle_in.status,
        location_or_shed=cattle_in.location_or_shed,
        notes=cattle_in.notes,
        valuation_amount=cattle_in.valuation_amount,
        image_url=cattle_in.image_url,
    )
    db.add(cattle)
    db.commit()
    db.refresh(cattle)
    return cattle


@router.get("/", response_model=List[CattleResponse])
def list_cattle(
    current_user: Annotated[User, Depends(get_current_user)],
    db: Annotated[Session, Depends(get_db)],
    search: Optional[str] = Query(None, description="Search by Tag ID, Name, or Breed"),
    status: Optional[CattleStatus] = Query(None, description="Filter by status (active, sold, etc.)"),
    farm_id: Optional[int] = Query(None, description="Filter by specific farm ID"),
    skip: int = Query(0, ge=0),
    limit: int = Query(50, ge=1, le=100),
):
    """List cattle with search and filtering."""
    query = db.query(Cattle).join(Farm)

    # Staff roles see all cattle; Farmers see their farm's cattle (or all if no farm specific filter)
    if current_user.role == UserRole.FARMER:
        farmer_farms = [f.id for f in db.query(Farm).filter(Farm.owner_id == current_user.id).all()]
        if 1 not in farmer_farms:
            farmer_farms.append(1)
        query = query.filter(Cattle.farm_id.in_(farmer_farms))


    if farm_id:
        query = query.filter(Cattle.farm_id == farm_id)

    if status:
        query = query.filter(Cattle.status == status)

    if search:
        search_term = f"%{search.strip()}%"
        query = query.filter(
            (Cattle.tag_id.ilike(search_term))
            | (Cattle.name.ilike(search_term))
            | (Cattle.breed.ilike(search_term))
        )

    return query.offset(skip).limit(limit).all()


@router.get("/tag/{tag_id}", response_model=CattleResponse)
def get_cattle_by_tag_id(
    tag_id: str,
    current_user: Annotated[User, Depends(get_current_user)],
    db: Annotated[Session, Depends(get_db)],
):
    """Search and retrieve cattle directly by unique Ear-Tag ID (Core Requirement 14)."""
    cattle = db.query(Cattle).filter(Cattle.tag_id == tag_id.strip().upper()).first()
    if not cattle:
        raise HTTPException(
            status_code=404, detail=f"No cattle found with Ear-Tag ID '{tag_id}'"
        )
    return cattle


@router.get("/{cattle_id}", response_model=CattleResponse)
def get_cattle_by_id(
    cattle_id: int,
    current_user: Annotated[User, Depends(get_current_user)],
    db: Annotated[Session, Depends(get_db)],
):
    """Get single cattle details by database ID."""
    cattle = db.query(Cattle).filter(Cattle.id == cattle_id).first()
    if not cattle:
        raise HTTPException(status_code=404, detail="Cattle not found")
    return cattle


@router.get(
    "/{cattle_id}/health-certificate",
    response_model=CattleHealthCertificateResponse,
)
def get_cattle_health_certificate(
    cattle_id: int,
    current_user: Annotated[User, Depends(get_current_user)],
    db: Annotated[Session, Depends(get_db)],
):
    """Generate a consolidated digital veterinary health & vaccination certificate for a cow."""
    cattle = db.query(Cattle).filter(Cattle.id == cattle_id).first()
    if not cattle:
        raise HTTPException(status_code=404, detail="Cattle not found")

    farm = db.query(Farm).filter(Farm.id == cattle.farm_id).first()
    owner = db.query(User).filter(User.id == farm.owner_id).first() if farm else None

    vaccinations = (
        db.query(Vaccination)
        .filter(Vaccination.cattle_id == cattle_id)
        .order_by(Vaccination.administered_date.desc())
        .all()
    )
    health_records = (
        db.query(HealthRecord)
        .filter(HealthRecord.cattle_id == cattle_id)
        .order_by(HealthRecord.record_date.desc())
        .all()
    )
    active_breeding = (
        db.query(BreedingRecord)
        .filter(
            BreedingRecord.cattle_id == cattle_id,
            BreedingRecord.is_pregnant == True,
            BreedingRecord.calving_date.is_(None),
        )
        .order_by(BreedingRecord.insemination_date.desc())
        .first()
    )
    active_insurance = (
        db.query(InsuranceRecord)
        .filter(
            InsuranceRecord.cattle_id == cattle_id,
            InsuranceRecord.is_active == True,
        )
        .order_by(InsuranceRecord.expiry_date.desc())
        .first()
    )

    ml_result = ml_predictor.predict_cattle_risk(cattle_id=cattle_id, db=db)

    today = date.today()
    cert_id = f"CERT-CC-{cattle.id:04d}-{today.strftime('%Y%m%d')}"
    latest_vac = vaccinations[0] if vaccinations else None
    active_treatments = sum(
        1 for hr in health_records if hr.status == HealthStatus.UNDER_TREATMENT
    )

    return CattleHealthCertificateResponse(
        certificate_id=cert_id,
        issued_date=today,
        cattle=cattle,
        farm_name=farm.name if farm else "Registered Dairy Farm",
        farm_location=farm.location if farm else None,
        owner_name=owner.full_name if owner else current_user.full_name,
        total_vaccinations=len(vaccinations),
        latest_vaccine_name=latest_vac.vaccine_name if latest_vac else None,
        latest_vaccine_date=latest_vac.administered_date if latest_vac else None,
        next_vaccine_due_date=latest_vac.next_due_date if latest_vac else None,
        vaccinations=[
            {
                "vaccine_name": v.vaccine_name,
                "administered_date": v.administered_date.isoformat(),
                "next_due_date": v.next_due_date.isoformat() if v.next_due_date else None,
                "batch_number": v.batch_number,
                "administered_by": v.administered_by,
            }
            for v in vaccinations[:10]
        ],
        total_health_records=len(health_records),
        active_treatments_count=active_treatments,
        recent_health_records=[
            {
                "record_date": h.record_date.isoformat(),
                "diagnosis": h.diagnosis,
                "treatment": h.treatment,
                "vet_name": h.vet_name,
                "status": h.status.value if hasattr(h.status, "value") else str(h.status),
            }
            for h in health_records[:5]
        ],
        is_pregnant=bool(active_breeding),
        expected_calving_date=active_breeding.expected_calving_date if active_breeding else None,
        active_insurance_policy=active_insurance.policy_number if active_insurance else None,
        insurance_provider=active_insurance.provider_name if active_insurance else None,
        ai_risk_level=ml_result.get("predicted_risk_level", "Low Risk"),
        ai_confidence_percentage=float(ml_result.get("confidence_percentage", 0.0)),
        certification_statement=(
            f"Official CattleCare Digital Health & Vaccination Certificate for Ear-Tag {cattle.tag_id} "
            f"({cattle.breed}). Generated from verified herd medical, immunization, and breeding records."
        ),
    )


@router.put("/{cattle_id}", response_model=CattleResponse)
def update_cattle(
    cattle_id: int,
    cattle_in: CattleUpdate,
    current_user: Annotated[User, Depends(get_current_user)],
    db: Annotated[Session, Depends(get_db)],
):
    """Update cattle profile details, lifecycle status, and Dairy valuation amount."""
    cattle = db.query(Cattle).filter(Cattle.id == cattle_id).first()
    if not cattle:
        raise HTTPException(status_code=404, detail="Cattle not found")

    farm = db.query(Farm).filter(Farm.id == cattle.farm_id).first()
    allowed_roles = [
        UserRole.ADMIN,
        UserRole.VETERINARIAN,
        UserRole.FIELD_WORKER,
        UserRole.DAIRY_PERSON,
    ]
    if (
        farm
        and farm.owner_id != current_user.id
        and current_user.role not in allowed_roles
    ):
        raise HTTPException(status_code=403, detail="Not authorized to edit this cattle")

    update_data = cattle_in.model_dump(exclude_unset=True)

    # Valuation amount is set/updated by Dairy People (or Admin)
    if "valuation_amount" in update_data and update_data["valuation_amount"] is not None:
        if current_user.role not in [UserRole.DAIRY_PERSON, UserRole.ADMIN]:
            raise HTTPException(
                status_code=403,
                detail="Only Dairy People are authorized to set or update the valuable amount of the cow.",
            )

    for field, value in update_data.items():
        if isinstance(value, str):
            value = value.strip()
        setattr(cattle, field, value)

    db.commit()
    db.refresh(cattle)
    return cattle


@router.post(
    "/upload-image",
    status_code=status.HTTP_200_OK,
)
async def upload_general_cattle_image(
    current_user: Annotated[User, Depends(get_current_user)],
    file: UploadFile = File(...),
):
    """Upload a cow photo taken from camera or gallery before or during registration."""
    ext = os.path.splitext(file.filename)[1].lower() if file.filename else ".jpg"
    if ext not in [".jpg", ".jpeg", ".png", ".webp"]:
        ext = ".jpg"

    uploads_dir = os.path.abspath(
        os.path.join(os.path.dirname(__file__), "..", "..", "uploads", "cattle")
    )
    os.makedirs(uploads_dir, exist_ok=True)

    filename = f"cow_snap_{uuid.uuid4().hex[:10]}{ext}"
    dest_path = os.path.join(uploads_dir, filename)

    contents = await file.read()
    with open(dest_path, "wb") as f:
        f.write(contents)

    rel_url = f"/uploads/cattle/{filename}"
    return {"image_url": rel_url, "filename": filename}


@router.post(
    "/{cattle_id}/image",
    response_model=CattleResponse,
    status_code=status.HTTP_200_OK,
)
async def upload_cattle_image(
    cattle_id: int,
    current_user: Annotated[User, Depends(get_current_user)],
    db: Annotated[Session, Depends(get_db)],
    file: UploadFile = File(...),
):
    """Upload a cow photo for visual reference and identification."""
    cattle = db.query(Cattle).filter(Cattle.id == cattle_id).first()
    if not cattle:
        raise HTTPException(status_code=404, detail="Cattle not found")

    ext = os.path.splitext(file.filename)[1].lower() if file.filename else ".jpg"
    if ext not in [".jpg", ".jpeg", ".png", ".webp"]:
        ext = ".jpg"

    uploads_dir = os.path.abspath(
        os.path.join(os.path.dirname(__file__), "..", "..", "uploads", "cattle")
    )
    os.makedirs(uploads_dir, exist_ok=True)

    filename = f"cow_{cattle.id}_{uuid.uuid4().hex[:8]}{ext}"
    dest_path = os.path.join(uploads_dir, filename)

    contents = await file.read()
    with open(dest_path, "wb") as f:
        f.write(contents)

    rel_url = f"/uploads/cattle/{filename}"
    cattle.image_url = rel_url
    db.commit()
    db.refresh(cattle)
    return cattle


@router.post(
    "/{cattle_id}/sell",
    response_model=CattleSaleResponse,
    status_code=status.HTTP_201_CREATED,
)
def sell_cattle(
    cattle_id: int,
    sale_in: CattleSaleCreate,
    current_user: Annotated[User, Depends(get_current_user)],
    db: Annotated[Session, Depends(get_db)],
):
    """Sell an existing cow and store the complete sale transaction in PostgreSQL."""
    cattle = db.query(Cattle).filter(Cattle.id == cattle_id).first()
    if not cattle:
        raise HTTPException(status_code=404, detail="Cattle not found")

    sale_record = CattleSale(
        cattle_id=cattle.id,
        seller_user_id=current_user.id,
        buyer_name=sale_in.buyer_name.strip(),
        buyer_contact=sale_in.buyer_contact.strip() if sale_in.buyer_contact else None,
        buyer_unique_id=sale_in.buyer_unique_id.strip().upper() if sale_in.buyer_unique_id else None,
        sale_price=sale_in.sale_price,
        sale_date=sale_in.sale_date,
        notes=sale_in.notes.strip() if sale_in.notes else None,
    )
    db.add(sale_record)

    # Update cow status and latest sale fields on the Cattle record
    cattle.status = CattleStatus.SOLD
    cattle.last_sale_price = sale_in.sale_price
    cattle.last_sale_date = sale_in.sale_date
    cattle.buyer_name = sale_in.buyer_name.strip()
    cattle.buyer_contact = sale_in.buyer_contact.strip() if sale_in.buyer_contact else None

    # If buyer_unique_id corresponds to a registered Farmer, optionally link to buyer's farm
    if sale_in.buyer_unique_id and sale_in.buyer_unique_id.strip():
        buyer_user = (
            db.query(User)
            .filter(User.unique_id == sale_in.buyer_unique_id.strip().upper())
            .first()
        )
        if buyer_user:
            buyer_farm = db.query(Farm).filter(Farm.owner_id == buyer_user.id).first()
            if buyer_farm:
                cattle.farm_id = buyer_farm.id

    db.commit()
    db.refresh(sale_record)
    return sale_record


@router.get("/{cattle_id}/sales", response_model=List[CattleSaleResponse])
def get_cattle_sales(
    cattle_id: int,
    current_user: Annotated[User, Depends(get_current_user)],
    db: Annotated[Session, Depends(get_db)],
):
    """Retrieve all stored sale transactions for a cow."""
    cattle = db.query(Cattle).filter(Cattle.id == cattle_id).first()
    if not cattle:
        raise HTTPException(status_code=404, detail="Cattle not found")

    return (
        db.query(CattleSale)
        .filter(CattleSale.cattle_id == cattle_id)
        .order_by(CattleSale.sale_date.desc(), CattleSale.id.desc())
        .all()
    )


@router.post(
    "/{cattle_id}/change-tag",
    response_model=TagReplacementResponse,
    status_code=status.HTTP_201_CREATED,
)
def change_cattle_ear_tag(
    cattle_id: int,
    tag_in: TagReplacementCreate,
    current_user: Annotated[User, Depends(get_current_user)],
    db: Annotated[Session, Depends(get_db)],
):
    """Change / replace cow ear tag if outdated, damaged, lost, or defective.

    Rule: Only Dairy People and Field Workers (and Admin) are authorized.
    The replacement event is permanently archived in tag_replacements for future reference.
    """
    if current_user.role not in [
        UserRole.DAIRY_PERSON,
        UserRole.FIELD_WORKER,
        UserRole.ADMIN,
    ]:
        raise HTTPException(
            status_code=status.HTTP_403_FORBIDDEN,
            detail="Only Dairy People and Field Workers are authorized to replace cow ear tags.",
        )

    cattle = db.query(Cattle).filter(Cattle.id == cattle_id).first()
    if not cattle:
        raise HTTPException(status_code=404, detail="Cattle not found")

    new_clean = tag_in.new_tag_id.strip().upper()
    if not new_clean:
        raise HTTPException(status_code=400, detail="New Ear-Tag ID cannot be empty.")

    if new_clean == cattle.tag_id.upper():
        raise HTTPException(
            status_code=400,
            detail=f"New Ear-Tag ID '{new_clean}' is identical to the current tag ID.",
        )

    existing = db.query(Cattle).filter(Cattle.tag_id == new_clean).first()
    if existing:
        raise HTTPException(
            status_code=400,
            detail=f"Ear-Tag ID '{new_clean}' is already assigned to another cow in the system.",
        )

    old_tag = cattle.tag_id
    replacement = TagReplacement(
        cattle_id=cattle.id,
        old_tag_id=old_tag,
        new_tag_id=new_clean,
        reason=tag_in.reason.strip(),
        notes=tag_in.notes.strip() if tag_in.notes else None,
        replaced_by_user_id=current_user.id,
    )
    db.add(replacement)

    # Update cow's primary ear-tag ID
    cattle.tag_id = new_clean
    db.commit()
    db.refresh(replacement)
    db.refresh(cattle)

    return TagReplacementResponse(
        id=replacement.id,
        cattle_id=replacement.cattle_id,
        old_tag_id=replacement.old_tag_id,
        new_tag_id=replacement.new_tag_id,
        reason=replacement.reason,
        notes=replacement.notes,
        replaced_by_user_id=current_user.id,
        replaced_by_name=current_user.full_name,
        replaced_by_role=current_user.role.value,
        created_at=replacement.created_at,
    )


@router.get("/{cattle_id}/tag-history", response_model=List[TagReplacementResponse])
def get_cattle_tag_history(
    cattle_id: int,
    current_user: Annotated[User, Depends(get_current_user)],
    db: Annotated[Session, Depends(get_db)],
):
    """Retrieve chronological history of ear-tag replacements for a cow."""
    cattle = db.query(Cattle).filter(Cattle.id == cattle_id).first()
    if not cattle:
        raise HTTPException(status_code=404, detail="Cattle not found")

    records = (
        db.query(TagReplacement)
        .filter(TagReplacement.cattle_id == cattle_id)
        .order_by(TagReplacement.created_at.desc(), TagReplacement.id.desc())
        .all()
    )

    result = []
    for r in records:
        user = (
            db.query(User).filter(User.id == r.replaced_by_user_id).first()
            if r.replaced_by_user_id
            else None
        )
        result.append(
            TagReplacementResponse(
                id=r.id,
                cattle_id=r.cattle_id,
                old_tag_id=r.old_tag_id,
                new_tag_id=r.new_tag_id,
                reason=r.reason,
                notes=r.notes,
                replaced_by_user_id=r.replaced_by_user_id,
                replaced_by_name=user.full_name if user else None,
                replaced_by_role=user.role.value if user else None,
                created_at=r.created_at,
            )
        )
    return result


@router.delete("/{cattle_id}", status_code=status.HTTP_204_NO_CONTENT)
def delete_cattle(
    cattle_id: int,
    current_user: Annotated[User, Depends(get_current_user)],
    db: Annotated[Session, Depends(get_db)],
):
    """Delete a cattle record."""
    cattle = db.query(Cattle).filter(Cattle.id == cattle_id).first()
    if not cattle:
        raise HTTPException(status_code=404, detail="Cattle not found")

    farm = db.query(Farm).filter(Farm.id == cattle.farm_id).first()
    if farm.owner_id != current_user.id and current_user.role != UserRole.ADMIN:
        raise HTTPException(status_code=403, detail="Not authorized to delete this cattle")

    db.delete(cattle)
    db.commit()
    return None