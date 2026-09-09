"""
Central place for all enum types used across models.
Keeping them here (instead of scattered in each model file) avoids duplicate
enum definitions and makes it obvious what the valid values are system-wide.
"""
import enum


class UserRole(str, enum.Enum):
    ADMIN = "ADMIN"
    FARMER = "FARMER"
    VETERINARY_WORKER = "VETERINARY_WORKER"
    FIELD_WORKER = "FIELD_WORKER"


class CowGender(str, enum.Enum):
    FEMALE = "FEMALE"
    MALE = "MALE"


class CowStatus(str, enum.Enum):
    ACTIVE = "ACTIVE"
    SOLD = "SOLD"
    DECEASED = "DECEASED"
    INACTIVE = "INACTIVE"


class PregnancyResult(str, enum.Enum):
    POSITIVE = "POSITIVE"
    NEGATIVE = "NEGATIVE"
    PENDING = "PENDING"


class PregnancyStatus(str, enum.Enum):
    ONGOING = "ONGOING"
    DELIVERED = "DELIVERED"
    FAILED = "FAILED"


class DeliveryType(str, enum.Enum):
    NORMAL = "NORMAL"
    ASSISTED = "ASSISTED"
    CAESAREAN = "CAESAREAN"


class PolicyStatus(str, enum.Enum):
    ACTIVE = "ACTIVE"
    EXPIRED = "EXPIRED"
    CANCELLED = "CANCELLED"


class ClaimStatus(str, enum.Enum):
    NONE = "NONE"
    FILED = "FILED"
    APPROVED = "APPROVED"
    REJECTED = "REJECTED"


class ExpenseType(str, enum.Enum):
    MEDICAL = "MEDICAL"
    VACCINATION = "VACCINATION"
    BREEDING = "BREEDING"
    INSURANCE = "INSURANCE"
    FEED = "FEED"
    OTHER = "OTHER"


class NotificationType(str, enum.Enum):
    VACCINATION_DUE = "VACCINATION_DUE"
    INSURANCE_EXPIRY = "INSURANCE_EXPIRY"
    PREGNANCY_TEST = "PREGNANCY_TEST"
    EXPECTED_DELIVERY = "EXPECTED_DELIVERY"
    FOLLOW_UP = "FOLLOW_UP"
