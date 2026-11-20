from datetime import datetime
from app.models.user import UserRole
from pydantic import BaseModel, ConfigDict, EmailStr, Field


# Schema for User Registration
class UserCreate(BaseModel):
    email: EmailStr
    password: str = Field(
        ..., min_length=6, description="Password must be at least 6 characters"
    )
    full_name: str = Field(..., min_length=2, max_length=100)
    phone_number: str | None = None
    role: UserRole = UserRole.FIELD_WORKER
    unique_id: str | None = None


# Schema for User Login (accepts Email OR Unique ID such as VET-001, FRM-001)
class UserLogin(BaseModel):
    email: str = Field(..., description="Email address or Unique ID (e.g., VET-001, FRM-001)")
    password: str
    role: UserRole | None = None


# Schema for User Profile Output (never returns hashed_password)
class UserResponse(BaseModel):
    id: int
    unique_id: str | None = None
    email: EmailStr
    full_name: str
    phone_number: str | None
    role: UserRole
    is_active: bool
    created_at: datetime

    model_config = ConfigDict(from_attributes=True)


# Schema for JWT Token Response
class TokenResponse(BaseModel):
    access_token: str
    token_type: str = "bearer"
    user: UserResponse


# Detailed User Response including Farm details (for Dairy People directory)
class UserDetailResponse(BaseModel):
    id: int
    unique_id: str | None = None
    email: EmailStr
    full_name: str
    phone_number: str | None = None
    role: UserRole
    is_active: bool
    created_at: datetime
    farm_id: int | None = None
    farm_name: str | None = None
    farm_location: str | None = None
    cattle_count: int = 0

    model_config = ConfigDict(from_attributes=True)


# Registration Statistics breakdown
class UsersDirectoryStats(BaseModel):
    total_users: int = 0
    farmers_count: int = 0
    field_workers_count: int = 0
    veterinarians_count: int = 0
    insurance_agents_count: int = 0
    dairy_people_count: int = 0


# Full Directory Response for Dairy People
class UsersDirectoryResponse(BaseModel):
    stats: UsersDirectoryStats
    users: list[UserDetailResponse]


# Schema for Dairy People updating a Farmer's details
class FarmerUpdateByDairy(BaseModel):
    full_name: str | None = Field(None, min_length=2, max_length=100)
    phone_number: str | None = Field(None, max_length=20)
    email: EmailStr | None = None
    farm_name: str | None = Field(None, min_length=2, max_length=150)
    farm_location: str | None = Field(None, max_length=150)
    is_active: bool | None = None
    password: str | None = Field(
        None, min_length=6, description="Optional new password for the farmer"
    )