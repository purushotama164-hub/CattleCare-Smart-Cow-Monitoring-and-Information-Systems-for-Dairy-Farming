from datetime import date, datetime

from sqlalchemy import Enum as SAEnum
from sqlalchemy import Date, DateTime, ForeignKey, func
from sqlalchemy.orm import Mapped, mapped_column

from app.core.database import Base
from app.models.enums import PregnancyResult, PregnancyStatus


class PregnancyRecord(Base):
    __tablename__ = "pregnancy_records"

    pregnancy_id: Mapped[int] = mapped_column(primary_key=True)
    cow_id: Mapped[int] = mapped_column(ForeignKey("cows.cow_id"), nullable=False, index=True)
    breeding_id: Mapped[int | None] = mapped_column(ForeignKey("breeding_records.breeding_id"), nullable=True)

    pregnancy_test_date: Mapped[date | None] = mapped_column(Date, nullable=True)
    pregnancy_result: Mapped[PregnancyResult] = mapped_column(
        SAEnum(PregnancyResult, name="pregnancy_result"), default=PregnancyResult.PENDING, nullable=False
    )
    expected_delivery_date: Mapped[date | None] = mapped_column(Date, nullable=True)
    actual_delivery_date: Mapped[date | None] = mapped_column(Date, nullable=True)
    status: Mapped[PregnancyStatus] = mapped_column(
        SAEnum(PregnancyStatus, name="pregnancy_status"), default=PregnancyStatus.ONGOING, nullable=False
    )

    created_by: Mapped[int | None] = mapped_column(ForeignKey("users.user_id"), nullable=True)
    created_at: Mapped[datetime] = mapped_column(DateTime(timezone=True), server_default=func.now())
