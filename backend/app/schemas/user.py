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
    role: UserRole = UserRole.FARMER


# Schema for User Login
class UserLogin(BaseModel):
    email: EmailStr
    password: str


# Schema for User Profile Output (never returns hashed_password)
class UserResponse(BaseModel):
    id: int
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