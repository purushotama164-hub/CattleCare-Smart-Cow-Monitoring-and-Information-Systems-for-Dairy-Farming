from typing import Annotated, List, Optional
from app.core.bootstrap import generate_unique_id
from app.core.deps import get_current_user
from app.core.security import (
    create_access_token,
    decode_access_token,
    hash_password,
    verify_password,
)
from app.database import get_db
from app.models.cattle import Cattle
from app.models.farm import Farm
from app.models.user import User, UserRole
from app.schemas.user import (
    FarmerUpdateByDairy,
    TokenResponse,
    UserCreate,
    UserDetailResponse,
    UserLogin,
    UserResponse,
    UsersDirectoryResponse,
    UsersDirectoryStats,
)
from fastapi import APIRouter, Depends, Header, HTTPException, status
from fastapi.security import OAuth2PasswordRequestForm
from sqlalchemy import or_
from sqlalchemy.orm import Session


router = APIRouter(prefix="/auth", tags=["Authentication"])


def _create_user_with_unique_id(db: Session, user_in: UserCreate) -> User:
    email_clean = user_in.email.lower().strip()
    existing_user = db.query(User).filter(User.email == email_clean).first()
    if existing_user:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="A user with this email is already registered",
        )

    uid = (
        user_in.unique_id.strip().upper()
        if user_in.unique_id and user_in.unique_id.strip()
        else generate_unique_id(db, user_in.role)
    )
    existing_uid = db.query(User).filter(User.unique_id == uid).first()
    if existing_uid:
        uid = generate_unique_id(db, user_in.role)

    new_user = User(
        unique_id=uid,
        email=email_clean,
        hashed_password=hash_password(user_in.password),
        full_name=user_in.full_name.strip(),
        phone_number=user_in.phone_number,
        role=user_in.role,
        is_active=True,
    )
    db.add(new_user)
    db.commit()
    db.refresh(new_user)

    # Auto-provision a default farm if the registered user is a Farmer
    if new_user.role == UserRole.FARMER:
        farm = Farm(
            name=f"{new_user.full_name}'s Dairy Farm",
            owner_id=new_user.id,
            location="Main Dairy Village",
            contact_number=new_user.phone_number,
        )
        db.add(farm)
        db.commit()

    return new_user


@router.post(
    "/register",
    response_model=UserResponse,
    status_code=status.HTTP_201_CREATED,
)
def register_user(
    user_in: UserCreate,
    db: Annotated[Session, Depends(get_db)],
    authorization: Optional[str] = Header(None),
):
    """Register a user.

    Rule: Farmers can ONLY be registered by Dairy People (or Admin).
    Veterinary Doctors, Field Workers, Insurance People, and Dairy People can register directly.
    """
    if user_in.role == UserRole.FARMER:
        caller_authorized = False
        if authorization and authorization.startswith("Bearer "):
            token = authorization.split(" ", 1)[1].strip()
            payload = decode_access_token(token)
            if payload:
                caller_id = payload.get("sub")
                caller = db.query(User).filter(User.id == int(caller_id)).first() if caller_id else None
                if caller and caller.role in [UserRole.DAIRY_PERSON, UserRole.ADMIN]:
                    caller_authorized = True

        if not caller_authorized:
            raise HTTPException(
                status_code=status.HTTP_403_FORBIDDEN,
                detail="Farmers can only be registered by Dairy People. Please log in as a Dairy Person to register a Farmer.",
            )

    return _create_user_with_unique_id(db, user_in)


@router.post(
    "/register-farmer",
    response_model=UserResponse,
    status_code=status.HTTP_201_CREATED,
)
def register_farmer_by_dairy(
    user_in: UserCreate,
    current_user: Annotated[User, Depends(get_current_user)],
    db: Annotated[Session, Depends(get_db)],
):
    """Exclusive endpoint for Dairy People to register a new Farmer and generate their FRM-XXX Unique ID."""
    if current_user.role not in [UserRole.DAIRY_PERSON, UserRole.ADMIN]:
        raise HTTPException(
            status_code=status.HTTP_403_FORBIDDEN,
            detail="Only Dairy People are authorized to register Farmers.",
        )
    user_in.role = UserRole.FARMER
    return _create_user_with_unique_id(db, user_in)


@router.get("/farmers", response_model=List[UserResponse])
def list_registered_farmers(
    current_user: Annotated[User, Depends(get_current_user)],
    db: Annotated[Session, Depends(get_db)],
):
    """List all registered farmers with their FRM-XXX Unique IDs."""
    return (
        db.query(User)
        .filter(User.role == UserRole.FARMER)
        .order_by(User.id.asc())
        .all()
    )


@router.get("/users", response_model=UsersDirectoryResponse)
def get_registered_users_directory(
    current_user: Annotated[User, Depends(get_current_user)],
    db: Annotated[Session, Depends(get_db)],
):
    """Retrieve full registered users directory and statistics.

    Restricted exclusively to Dairy People and Admins.
    """
    if current_user.role not in [UserRole.DAIRY_PERSON, UserRole.ADMIN]:
        raise HTTPException(
            status_code=status.HTTP_403_FORBIDDEN,
            detail="Only Dairy People and Admins are authorized to view all registered users.",
        )

    users = db.query(User).order_by(User.id.asc()).all()

    stats = UsersDirectoryStats(
        total_users=len(users),
        farmers_count=sum(1 for u in users if u.role == UserRole.FARMER),
        field_workers_count=sum(1 for u in users if u.role == UserRole.FIELD_WORKER),
        veterinarians_count=sum(1 for u in users if u.role == UserRole.VETERINARIAN),
        insurance_agents_count=sum(1 for u in users if u.role == UserRole.INSURANCE_AGENT),
        dairy_people_count=sum(1 for u in users if u.role == UserRole.DAIRY_PERSON),
    )

    user_details = []
    for u in users:
        farm = db.query(Farm).filter(Farm.owner_id == u.id).first()
        cattle_count = (
            db.query(Cattle).filter(Cattle.farm_id == farm.id).count() if farm else 0
        )
        user_details.append(
            UserDetailResponse(
                id=u.id,
                unique_id=u.unique_id,
                email=u.email,
                full_name=u.full_name,
                phone_number=u.phone_number,
                role=u.role,
                is_active=u.is_active,
                created_at=u.created_at,
                farm_id=farm.id if farm else None,
                farm_name=farm.name if farm else None,
                farm_location=farm.location if farm else None,
                cattle_count=cattle_count,
            )
        )

    return UsersDirectoryResponse(stats=stats, users=user_details)


@router.put("/farmers/{farmer_id}", response_model=UserDetailResponse)
def update_farmer_details_by_dairy(
    farmer_id: int,
    farmer_in: FarmerUpdateByDairy,
    current_user: Annotated[User, Depends(get_current_user)],
    db: Annotated[Session, Depends(get_db)],
):
    """Update a Farmer's personal, contact, status, or farm details.

    Restricted exclusively to Dairy People and Admins.
    """
    if current_user.role not in [UserRole.DAIRY_PERSON, UserRole.ADMIN]:
        raise HTTPException(
            status_code=status.HTTP_403_FORBIDDEN,
            detail="Only Dairy People and Admins are authorized to update Farmer details.",
        )

    farmer = db.query(User).filter(User.id == farmer_id).first()
    if not farmer or farmer.role != UserRole.FARMER:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail=f"Farmer with ID {farmer_id} not found.",
        )

    if farmer_in.email is not None and farmer_in.email.strip().lower() != farmer.email:
        new_email = farmer_in.email.strip().lower()
        conflict = db.query(User).filter(User.email == new_email).first()
        if conflict:
            raise HTTPException(
                status_code=status.HTTP_400_BAD_REQUEST,
                detail=f"Email '{new_email}' is already in use by another user.",
            )
        farmer.email = new_email

    if farmer_in.full_name is not None and farmer_in.full_name.strip():
        farmer.full_name = farmer_in.full_name.strip()

    if farmer_in.phone_number is not None:
        farmer.phone_number = (
            farmer_in.phone_number.strip() if farmer_in.phone_number.strip() else None
        )

    if farmer_in.is_active is not None:
        farmer.is_active = farmer_in.is_active

    if farmer_in.password is not None and len(farmer_in.password.strip()) >= 6:
        farmer.hashed_password = hash_password(farmer_in.password.strip())

    # Farm update or auto-provision
    farm = db.query(Farm).filter(Farm.owner_id == farmer.id).first()
    if farm:
        if farmer_in.farm_name is not None and farmer_in.farm_name.strip():
            farm.name = farmer_in.farm_name.strip()
        if farmer_in.farm_location is not None and farmer_in.farm_location.strip():
            farm.location = farmer_in.farm_location.strip()
        if farmer_in.phone_number is not None:
            farm.contact_number = farmer.phone_number
    else:
        if (farmer_in.farm_name and farmer_in.farm_name.strip()) or (
            farmer_in.farm_location and farmer_in.farm_location.strip()
        ):
            farm = Farm(
                name=farmer_in.farm_name.strip()
                if (farmer_in.farm_name and farmer_in.farm_name.strip())
                else f"{farmer.full_name}'s Farm",
                owner_id=farmer.id,
                location=farmer_in.farm_location.strip()
                if (farmer_in.farm_location and farmer_in.farm_location.strip())
                else "Main Village Sector",
                contact_number=farmer.phone_number,
            )
            db.add(farm)

    db.commit()
    db.refresh(farmer)
    if farm:
        db.refresh(farm)

    cattle_count = (
        db.query(Cattle).filter(Cattle.farm_id == farm.id).count() if farm else 0
    )

    return UserDetailResponse(
        id=farmer.id,
        unique_id=farmer.unique_id,
        email=farmer.email,
        full_name=farmer.full_name,
        phone_number=farmer.phone_number,
        role=farmer.role,
        is_active=farmer.is_active,
        created_at=farmer.created_at,
        farm_id=farm.id if farm else None,
        farm_name=farm.name if farm else None,
        farm_location=farm.location if farm else None,
        cattle_count=cattle_count,
    )



def _find_user_by_identifier(db: Session, identifier: str) -> User | None:
    ident_clean = identifier.strip()
    user = (
        db.query(User)
        .filter(
            or_(
                User.email == ident_clean.lower(),
                User.unique_id == ident_clean.upper(),
            )
        )
        .first()
    )
    if user and not user.unique_id:
        user.unique_id = generate_unique_id(db, user.role)
        db.commit()
        db.refresh(user)
    return user


@router.post("/login", response_model=TokenResponse)
def login(
    form_data: Annotated[OAuth2PasswordRequestForm, Depends()],
    db: Annotated[Session, Depends(get_db)],
):
    """OAuth2 compatible login endpoint (accepts Email OR Unique ID)."""
    user = _find_user_by_identifier(db, form_data.username)
    if not user or not verify_password(form_data.password, user.hashed_password):
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Incorrect Unique ID/email or password",
            headers={"WWW-Authenticate": "Bearer"},
        )

    access_token = create_access_token(subject=user.id, role=user.role.value)
    return TokenResponse(access_token=access_token, user=user)


@router.post("/login/json", response_model=TokenResponse)
def login_json(
    credentials: UserLogin, db: Annotated[Session, Depends(get_db)]
):
    """Standard JSON login endpoint accepting Unique ID (e.g. VET-001, FRM-001) or Email."""
    user = _find_user_by_identifier(db, credentials.email)
    if not user or not verify_password(
        credentials.password, user.hashed_password
    ):
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Incorrect Unique ID/email or password",
        )

    if credentials.role and user.role != credentials.role:
        raise HTTPException(
            status_code=status.HTTP_403_FORBIDDEN,
            detail=f"Account '{user.unique_id}' belongs to role '{user.role.value}', not '{credentials.role.value}'",
        )

    access_token = create_access_token(subject=user.id, role=user.role.value)
    return TokenResponse(access_token=access_token, user=user)


@router.get("/me", response_model=UserResponse)
def get_current_user_profile(
    current_user: Annotated[User, Depends(get_current_user)],
):
    """Protected endpoint: Returns the profile of the currently logged-in user."""
    return current_user