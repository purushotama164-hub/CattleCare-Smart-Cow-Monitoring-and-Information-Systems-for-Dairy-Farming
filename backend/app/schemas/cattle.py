from datetime import date, datetime
from app.models.cattle import CattleGender, CattleStatus
from pydantic import BaseModel, ConfigDict, Field


class CattleCreate(BaseModel):
    tag_id: str = Field(..., min_length=2, max_length=50, example="CC-001", description="Unique Ear-Tag identifier")
    name: str | None = Field(None, max_length=100, example="Gauri")
    breed: str = Field(..., min_length=2, max_length=100, example="Gir", description="e.g., Gir, Sahiwal, Jersey, HF")
    gender: CattleGender = CattleGender.FEMALE
    date_of_birth: date | None = Field(None, example="2022-03-15")
    farm_id: int = Field(..., example=1)
    status: CattleStatus = CattleStatus.ACTIVE
    location_or_shed: str | None = Field(None, max_length=100, example="Shed A - Stall 4")
    notes: str | None = Field(None, example="High milk yield, calm temperament")


class CattleUpdate(BaseModel):
    name: str | None = None
    breed: str | None = None
    gender: CattleGender | None = None
    date_of_birth: date | None = None
    status: CattleStatus | None = None
    location_or_shed: str | None = None
    notes: str | None = None


class CattleResponse(BaseModel):
    id: int
    tag_id: str
    name: str | None
    breed: str
    gender: CattleGender
    date_of_birth: date | None
    farm_id: int
    status: CattleStatus
    location_or_shed: str | None
    notes: str | None
    created_at: datetime
    updated_at: datetime

    model_config = ConfigDict(from_attributes=True)