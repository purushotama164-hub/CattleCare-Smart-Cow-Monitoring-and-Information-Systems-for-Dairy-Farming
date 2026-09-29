from datetime import datetime
from pydantic import BaseModel, ConfigDict, Field


class FarmCreate(BaseModel):
    name: str = Field(..., min_length=2, max_length=120, example="Green Valley Dairy Farm")
    location: str | None = Field(None, max_length=255, example="Pune, Maharashtra")
    contact_number: str | None = Field(None, max_length=20, example="9876543210")


class FarmUpdate(BaseModel):
    name: str | None = None
    location: str | None = None
    contact_number: str | None = None


class FarmResponse(BaseModel):
    id: int
    name: str
    location: str | None
    contact_number: str | None
    owner_id: int
    created_at: datetime

    model_config = ConfigDict(from_attributes=True)