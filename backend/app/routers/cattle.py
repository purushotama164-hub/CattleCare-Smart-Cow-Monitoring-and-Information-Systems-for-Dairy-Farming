from typing import Annotated, List, Optional
from app.core.deps import get_current_user
from app.database import get_db
from app.models.cattle import Cattle, CattleStatus
from app.models.farm import Farm
from app.models.user import User, UserRole
from app.schemas.cattle import CattleCreate, CattleResponse, CattleUpdate
from fastapi import APIRouter, Depends, HTTPException, Query, status
from sqlalchemy.orm import Session

router = APIRouter(prefix="/cattle", tags=["Cattle Management"])


@router.post("/", response_model=CattleResponse, status_code=status.HTTP_201_CREATED)
def add_cattle(
    cattle_in: CattleCreate,
    current_user: Annotated[User, Depends(get_current_user)],
    db: Annotated[Session, Depends(get_db)],
):
    """Register a new cow with a unique Ear-Tag ID.
    
    Automatically links to the logged-in farmer's farm (creates default farm if none exists).
    """
    # 1. Resolve farmer's farm
    farm = db.query(Farm).filter(Farm.id == cattle_in.farm_id, Farm.owner_id == current_user.id).first()
    
    # If the provided farm_id is not owned by this user, find or auto-create their farm
    if not farm:
        user_farm = db.query(Farm).filter(Farm.owner_id == current_user.id).first()
        if not user_farm:
            user_farm = Farm(
                name=f"{current_user.full_name}'s Dairy Farm",
                owner_id=current_user.id,
                location="Main Dairy Shed",
            )
            db.add(user_farm)
            db.commit()
            db.refresh(user_farm)
        farm = user_farm

    # 2. Check if Ear-Tag ID already exists
    tag_clean = cattle_in.tag_id.strip().upper()
    existing_tag = db.query(Cattle).filter(Cattle.tag_id == tag_clean).first()
    if existing_tag:
        raise HTTPException(
            status_code=400,
            detail=f"Cattle with Ear-Tag ID '{tag_clean}' already exists in the system",
        )

    # 3. Create cattle linked to the user's verified farm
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
    """List cattle belonging to current user's farms with search and filtering."""
    query = db.query(Cattle).join(Farm)

    # Restrict to user's farms unless Admin or Veterinarian
    if current_user.role not in [UserRole.ADMIN, UserRole.VETERINARIAN]:
        query = query.filter(Farm.owner_id == current_user.id)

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


@router.put("/{cattle_id}", response_model=CattleResponse)
def update_cattle(
    cattle_id: int,
    cattle_in: CattleUpdate,
    current_user: Annotated[User, Depends(get_current_user)],
    db: Annotated[Session, Depends(get_db)],
):
    """Update cattle profile details."""
    cattle = db.query(Cattle).filter(Cattle.id == cattle_id).first()
    if not cattle:
        raise HTTPException(status_code=404, detail="Cattle not found")

    # Verify ownership
    farm = db.query(Farm).filter(Farm.id == cattle.farm_id).first()
    if farm.owner_id != current_user.id and current_user.role != UserRole.ADMIN:
        raise HTTPException(status_code=403, detail="Not authorized to edit this cattle")

    # Update only fields provided
    update_data = cattle_in.model_dump(exclude_unset=True)
    for field, value in update_data.items():
        setattr(cattle, field, value)

    db.commit()
    db.refresh(cattle)
    return cattle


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