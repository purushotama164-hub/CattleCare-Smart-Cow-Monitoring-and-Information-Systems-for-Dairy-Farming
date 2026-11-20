from datetime import date, datetime
from decimal import Decimal
from pydantic import BaseModel, ConfigDict, Field


class InsuranceCreate(BaseModel):
    cattle_id: int = Field(..., example=1)
    provider_name: str = Field(..., min_length=2, max_length=120, example="United India Insurance")
    policy_number: str = Field(..., min_length=2, max_length=100, example="POL-2026-CC101")
    start_date: date = Field(default_factory=date.today, example="2026-09-27")
    expiry_date: date = Field(..., example="2027-09-26")
    sum_insured: Decimal = Field(..., gt=0, example=65000.00, description="Coverage amount in Rupees")
    premium_amount: Decimal | None = Field(None, gt=0, example=2500.00)
    document_url: str | None = Field(None, example="https://storage.cattlecare.com/policies/pol_101.pdf")
    is_active: bool = True


class InsuranceUpdate(BaseModel):
    provider_name: str | None = Field(None, min_length=2, max_length=120)
    policy_number: str | None = Field(None, min_length=2, max_length=100)
    start_date: date | None = None
    expiry_date: date | None = None
    sum_insured: Decimal | None = Field(None, gt=0, description="Updated coverage amount in Rupees")
    premium_amount: Decimal | None = Field(None, gt=0)
    is_active: bool | None = None


class InsuranceResponse(BaseModel):
    id: int
    cattle_id: int
    provider_name: str
    policy_number: str
    start_date: date
    expiry_date: date
    sum_insured: Decimal
    premium_amount: Decimal | None
    document_url: str | None
    is_active: bool
    created_at: datetime

    model_config = ConfigDict(from_attributes=True)