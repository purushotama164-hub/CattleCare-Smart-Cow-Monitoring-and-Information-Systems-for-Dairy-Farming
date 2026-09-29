from datetime import date, timedelta
from typing import Annotated
from app.core.deps import get_current_user
from app.database import get_db
from app.models.breeding import BreedingRecord
from app.models.cattle import Cattle, CattleStatus
from app.models.farm import Farm
from app.models.health_record import HealthRecord, HealthStatus
from app.models.user import User, UserRole
from app.models.vaccination import Vaccination
from app.schemas.dashboard import (
    DashboardResponse,
    DashboardStats,
    ReminderItem,
)
from fastapi import APIRouter, Depends
from sqlalchemy.orm import Session

router = APIRouter(prefix="/dashboard", tags=["Dashboard & Analytics"])


@router.get("/summary", response_model=DashboardResponse)
def get_dashboard_summary(
    current_user: Annotated[User, Depends(get_current_user)],
    db: Annotated[Session, Depends(get_db)],
):
    """Retrieve live statistics and upcoming reminders for the logged-in farmer."""
    today = date.today()
    cutoff_30_days = today + timedelta(days=30)

    # Base query for cattle belonging to the user's farms
    cattle_query = db.query(Cattle).join(Farm)
    if current_user.role not in [UserRole.ADMIN, UserRole.VETERINARIAN]:
        cattle_query = cattle_query.filter(Farm.owner_id == current_user.id)

    user_cattle_ids = [c.id for c in cattle_query.all()]

    if not user_cattle_ids:
        # Default empty summary if no cattle exist yet
        return DashboardResponse(
            stats=DashboardStats(
                total_cattle=0,
                active_cattle=0,
                vaccinations_due=0,
                pregnant_cows=0,
                under_treatment=0,
            ),
            reminders=[],
        )

    # 1. Calculate Real Metrics
    total_cattle = len(user_cattle_ids)
    active_cattle = (
        cattle_query.filter(Cattle.status == CattleStatus.ACTIVE).count()
    )

    # Vaccinations due within 30 days
    vaccinations_due = (
        db.query(Vaccination)
        .filter(
            Vaccination.cattle_id.in_(user_cattle_ids),
            Vaccination.next_due_date >= today,
            Vaccination.next_due_date <= cutoff_30_days,
        )
        .count()
    )

    # Pregnant cows
    pregnant_cows = (
        db.query(BreedingRecord)
        .filter(
            BreedingRecord.cattle_id.in_(user_cattle_ids),
            BreedingRecord.is_pregnant == True,
            BreedingRecord.calving_date == None,
        )
        .count()
    )

    # Health records currently under treatment
    under_treatment = (
        db.query(HealthRecord)
        .filter(
            HealthRecord.cattle_id.in_(user_cattle_ids),
            HealthRecord.status == HealthStatus.UNDER_TREATMENT,
        )
        .count()
    )

    # 2. Build Actionable Reminders List
    reminders = []

    # A. Upcoming Vaccination Reminders
    upcoming_vacs = (
        db.query(Vaccination, Cattle)
        .join(Cattle, Vaccination.cattle_id == Cattle.id)
        .filter(
            Vaccination.cattle_id.in_(user_cattle_ids),
            Vaccination.next_due_date >= today,
            Vaccination.next_due_date <= cutoff_30_days,
        )
        .order_by(Vaccination.next_due_date.asc())
        .limit(5)
        .all()
    )

    for vac, cow in upcoming_vacs:
        days = (vac.next_due_date - today).days
        reminders.append(
            ReminderItem(
                reminder_type="vaccination",
                title=f"Vaccination Due: {vac.vaccine_name}",
                description=f"{cow.name or 'Cow'} ({cow.tag_id}) requires dose in {days} days",
                due_date=str(vac.next_due_date),
                days_remaining=days,
                cattle_id=cow.id,
                tag_id=cow.tag_id,
            )
        )

    # B. Expected Calving Reminders (within next 45 days)
    upcoming_calvings = (
        db.query(BreedingRecord, Cattle)
        .join(Cattle, BreedingRecord.cattle_id == Cattle.id)
        .filter(
            BreedingRecord.cattle_id.in_(user_cattle_ids),
            BreedingRecord.expected_calving_date >= today,
            BreedingRecord.expected_calving_date
            <= (today + timedelta(days=45)),
            BreedingRecord.calving_date == None,
        )
        .order_by(BreedingRecord.expected_calving_date.asc())
        .limit(5)
        .all()
    )

    for br, cow in upcoming_calvings:
        days = (br.expected_calving_date - today).days
        reminders.append(
            ReminderItem(
                reminder_type="calving",
                title="Expected Calving (Pregnancy)",
                description=f"{cow.name or 'Cow'} ({cow.tag_id}) calving expected in {days} days",
                due_date=str(br.expected_calving_date),
                days_remaining=days,
                cattle_id=cow.id,
                tag_id=cow.tag_id,
            )
        )

    return DashboardResponse(
        stats=DashboardStats(
            total_cattle=total_cattle,
            active_cattle=active_cattle,
            vaccinations_due=vaccinations_due,
            pregnant_cows=pregnant_cows,
            under_treatment=under_treatment,
        ),
        reminders=reminders,
    )