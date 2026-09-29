from datetime import date, datetime
from app.models.health_record import HealthStatus
from pydantic import BaseModel, ConfigDict, Field


# ================= HEALTH RECORDS =================
class HealthRecordCreate(BaseModel):
    cattle_id: int = Field(..., example=1)
    record_date: date = Field(default_factory=date.today, example="2026-09-27")
    diagnosis: str = Field(..., min_length=2, max_length=255, example="Mastitis (Mild)")
    symptoms: str | None = Field(None, example="Swelling in left rear quarter, reduced milk yield")
    treatment: str | None = Field(None, example="Intramammary antibiotic infusion for 3 days")
    vet_name: str | None = Field(None, example="Dr. Anand Sharma")
    status: HealthStatus = HealthStatus.UNDER_TREATMENT
    notes: str | None = Field(None, example="Keep cow isolated in Shed 2")


class HealthRecordResponse(BaseModel):
    id: int
    cattle_id: int
    record_date: date
    diagnosis: str
    symptoms: str | None
    treatment: str | None
    vet_name: str | None
    status: HealthStatus
    notes: str | None
    created_at: datetime

    model_config = ConfigDict(from_attributes=True)


# ================= VACCINATIONS =================
class VaccinationCreate(BaseModel):
    cattle_id: int = Field(..., example=1)
    vaccine_name: str = Field(..., min_length=2, max_length=120, example="FMD (Foot and Mouth Disease)")
    administered_date: date = Field(default_factory=date.today, example="2026-09-27")
    next_due_date: date | None = Field(None, example="2027-03-27", description="Next due date for reminder alerts")
    batch_number: str | None = Field(None, example="FMD-2026-B44")
    administered_by: str | None = Field(None, example="Dr. Anand Sharma")
    remarks: str | None = Field(None, example="Booster dose scheduled in 6 months")


class VaccinationResponse(BaseModel):
    id: int
    cattle_id: int
    vaccine_name: str
    administered_date: date
    next_due_date: date | None
    batch_number: str | None
    administered_by: str | None
    remarks: str | None
    created_at: datetime

    model_config = ConfigDict(from_attributes=True)


# ================= VETERINARY VISITS =================
class VeterinaryVisitCreate(BaseModel):
    cattle_id: int = Field(..., example=1)
    vet_name: str = Field(..., min_length=2, max_length=100, example="Dr. Anand Sharma")
    visit_date: date = Field(default_factory=date.today, example="2026-09-27")
    reason_for_visit: str = Field(..., min_length=2, max_length=255, example="Routine health & lactation checkup")
    clinical_observations: str | None = Field(None, example="Normal body temperature (38.6°C), good rumination")
    recommendations: str | None = Field(None, example="Add mineral mixture 50g daily to feed")
    prescribed_medication: str | None = Field(None, example="Vitamin AD3E supplement")
    follow_up_date: date | None = Field(None, example="2026-10-27")


class VeterinaryVisitResponse(BaseModel):
    id: int
    cattle_id: int
    vet_name: str
    visit_date: date
    reason_for_visit: str
    clinical_observations: str | None
    recommendations: str | None
    prescribed_medication: str | None
    follow_up_date: date | None
    created_at: datetime

    model_config = ConfigDict(from_attributes=True)