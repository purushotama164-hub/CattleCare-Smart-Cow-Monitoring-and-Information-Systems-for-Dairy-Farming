from datetime import date, datetime
from app.models.breeding import BreedingType, CalvingOutcome
from pydantic import BaseModel, ConfigDict, Field


class BreedingCreate(BaseModel):
    cattle_id: int = Field(..., example=1)
    insemination_date: date = Field(default_factory=date.today, example="2026-09-27")
    breeding_type: BreedingType = BreedingType.ARTIFICIAL_INSEMINATION
    sire_details: str | None = Field(None, example="Gir Bull Straw #B-204 (NDDB)")
    is_pregnant: bool | None = Field(None, description="null: pending check, true: confirmed, false: not pregnant")
    pregnancy_check_date: date | None = Field(None, example="2026-11-27")
    expected_calving_date: date | None = Field(
        None, example="2027-07-07", description="Auto-calculated if left empty (~283 days)"
    )
    notes: str | None = Field(None, example="First AI attempt after 60-day dry period")


class BreedingUpdate(BaseModel):
    is_pregnant: bool | None = None
    pregnancy_check_date: date | None = None
    calving_date: date | None = None
    calving_outcome: CalvingOutcome | None = None
    notes: str | None = None


class BreedingResponse(BaseModel):
    id: int
    cattle_id: int
    insemination_date: date
    breeding_type: BreedingType
    sire_details: str | None
    is_pregnant: bool | None
    pregnancy_check_date: date | None
    expected_calving_date: date | None
    calving_date: date | None
    calving_outcome: CalvingOutcome | None
    notes: str | None
    created_at: datetime

    model_config = ConfigDict(from_attributes=True)