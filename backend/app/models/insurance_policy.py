from datetime import date, datetime
from decimal import Decimal

from sqlalchemy import Enum as SAEnum
from sqlalchemy import Date, DateTime, ForeignKey, Numeric, String, func
from sqlalchemy.orm import Mapped, mapped_column

from app.core.database import Base
from app.models.enums import ClaimStatus, PolicyStatus


class InsurancePolicy(Base):
    __tablename__ = "insurance_policies"

    insurance_id: Mapped[int] = mapped_column(primary_key=True)
    cow_id: Mapped[int] = mapped_column(ForeignKey("cows.cow_id"), nullable=False, index=True)

    insurance_company: Mapped[str] = mapped_column(String(150), nullable=False)
    policy_number: Mapped[str] = mapped_column(String(100), unique=True, nullable=False)
    insured_amount: Mapped[Decimal] = mapped_column(Numeric(10, 2), nullable=False)
    premium: Mapped[Decimal | None] = mapped_column(Numeric(10, 2), nullable=True)
    start_date: Mapped[date] = mapped_column(Date, nullable=False)
    expiry_date: Mapped[date] = mapped_column(Date, nullable=False, index=True)

    policy_status: Mapped[PolicyStatus] = mapped_column(
        SAEnum(PolicyStatus, name="policy_status"), default=PolicyStatus.ACTIVE, nullable=False
    )
    claim_status: Mapped[ClaimStatus] = mapped_column(
        SAEnum(ClaimStatus, name="claim_status"), default=ClaimStatus.NONE, nullable=False
    )
    claim_amount: Mapped[Decimal | None] = mapped_column(Numeric(10, 2), nullable=True)
    claim_date: Mapped[date | None] = mapped_column(Date, nullable=True)
    document_url: Mapped[str | None] = mapped_column(String(500), nullable=True)

    created_at: Mapped[datetime] = mapped_column(DateTime(timezone=True), server_default=func.now())
