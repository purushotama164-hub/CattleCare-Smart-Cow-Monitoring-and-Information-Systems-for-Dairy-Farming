from datetime import date, datetime
from decimal import Decimal
from app.models.cattle import CattleGender, CattleStatus
from pydantic import BaseModel, ConfigDict, Field


class CattleCreate(BaseModel):
    tag_id: str = Field(..., min_length=2, max_length=50, example="CC-001", description="Unique Ear-Tag identifier")
    name: str | None = Field(None, max_length=100, example="Gauri")
    breed: str = Field(..., min_length=2, max_length=100, example="Gir", description="e.g., Gir, Sahiwal, Jersey, HF")
    gender: CattleGender = CattleGender.FEMALE
    date_of_birth: date | None = Field(None, example="2022-03-15")
    farm_id: int = Field(1, example=1)
    owner_unique_id: str | None = Field(None, description="Optional Farmer Unique ID (e.g. FRM-001)")
    status: CattleStatus = CattleStatus.ACTIVE
    location_or_shed: str | None = Field(None, max_length=100, example="Shed A - Stall 4")
    notes: str | None = Field(None, example="High milk yield, calm temperament")
    valuation_amount: Decimal | None = Field(None, ge=0, description="Valuable amount of cow set by Dairy People")
    image_url: str | None = Field(None, description="Cow photo URL or base64 image data for visual identification")


class CattleUpdate(BaseModel):
    name: str | None = Field(None, max_length=100)
    breed: str | None = Field(None, min_length=2, max_length=100)
    gender: CattleGender | None = None
    date_of_birth: date | None = None
    status: CattleStatus | None = None
    location_or_shed: str | None = Field(None, max_length=100)
    notes: str | None = None
    valuation_amount: Decimal | None = Field(None, ge=0, description="Valuable amount of the cow (in ₹)")
    image_url: str | None = Field(None, description="Updated cow photo URL or base64 image data")


class CattleSaleCreate(BaseModel):
    buyer_name: str = Field(..., min_length=2, max_length=120)
    buyer_contact: str | None = Field(None, max_length=50)
    buyer_unique_id: str | None = Field(None, max_length=50, description="Optional Buyer Farmer ID (e.g. FRM-002)")
    sale_price: Decimal = Field(..., gt=0, description="Sale price in ₹")
    sale_date: date = Field(default_factory=date.today)
    notes: str | None = None


class CattleSaleResponse(BaseModel):
    id: int
    cattle_id: int
    seller_user_id: int | None
    buyer_name: str
    buyer_contact: str | None
    buyer_unique_id: str | None
    sale_price: Decimal
    sale_date: date
    notes: str | None
    created_at: datetime

    model_config = ConfigDict(from_attributes=True)


class TagReplacementCreate(BaseModel):
    new_tag_id: str = Field(..., min_length=2, max_length=50, description="New replacement Ear-Tag ID")
    reason: str = Field(..., min_length=2, max_length=100, description="Reason for replacement (damaged, outdated, lost, etc.)")
    notes: str | None = Field(None, description="Optional notes regarding the replacement")


class TagReplacementResponse(BaseModel):
    id: int
    cattle_id: int
    old_tag_id: str
    new_tag_id: str
    reason: str
    notes: str | None
    replaced_by_user_id: int | None
    replaced_by_name: str | None = None
    replaced_by_role: str | None = None
    created_at: datetime

    model_config = ConfigDict(from_attributes=True)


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
    valuation_amount: Decimal | None = None
    last_sale_price: Decimal | None = None
    last_sale_date: date | None = None
    buyer_name: str | None = None
    buyer_contact: str | None = None
    image_url: str | None = None
    created_at: datetime
    updated_at: datetime

    model_config = ConfigDict(from_attributes=True)


class CattleImageUploadResponse(BaseModel):
    success: bool
    image_url: str
    message: str


class CattleHealthCertificateResponse(BaseModel):
    certificate_id: str
    issued_date: date
    cattle: CattleResponse
    farm_name: str
    farm_location: str | None
    owner_name: str
    total_vaccinations: int
    latest_vaccine_name: str | None
    latest_vaccine_date: date | None
    next_vaccine_due_date: date | None
    vaccinations: list[dict]
    total_health_records: int
    active_treatments_count: int
    recent_health_records: list[dict]
    is_pregnant: bool
    expected_calving_date: date | None
    active_insurance_policy: str | None
    insurance_provider: str | None
    ai_risk_level: str
    ai_confidence_percentage: float
    certification_statement: str