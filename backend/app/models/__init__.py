"""
Importing every model here means a single `import app.models` (which
Alembic's env.py does) registers all tables on Base.metadata. Without
this, Alembic's autogenerate would silently miss tables that no other
module happens to import.
"""
from app.models.user import User
from app.models.owner import Owner
from app.models.cow import Cow
from app.models.health_record import HealthRecord
from app.models.vaccination import Vaccination
from app.models.breeding_record import BreedingRecord
from app.models.pregnancy_record import PregnancyRecord
from app.models.calving_record import CalvingRecord
from app.models.insurance_policy import InsurancePolicy
from app.models.veterinary_visit import VeterinaryVisit
from app.models.milk_record import MilkRecord
from app.models.expense import Expense
from app.models.notification import Notification
from app.models.document import Document
from app.models.audit_log import AuditLog

__all__ = [
    "User",
    "Owner",
    "Cow",
    "HealthRecord",
    "Vaccination",
    "BreedingRecord",
    "PregnancyRecord",
    "CalvingRecord",
    "InsurancePolicy",
    "VeterinaryVisit",
    "MilkRecord",
    "Expense",
    "Notification",
    "Document",
    "AuditLog",
]
