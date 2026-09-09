from datetime import date, datetime

from sqlalchemy import Date, DateTime, ForeignKey, String, Text, func
from sqlalchemy.orm import Mapped, mapped_column

from app.core.database import Base


class BreedingRecord(Base):
    """
    Records an insemination EVENT only. Pregnancy confirmation is a
    separate concept, tracked in pregnancy_records — never assume
    insemination = pregnancy.
    """
    __tablename__ = "breeding_records"

    breeding_id: Mapped[int] = mapped_column(primary_key=True)
    cow_id: Mapped[int] = mapped_column(ForeignKey("cows.cow_id"), nullable=False, index=True)

    insemination_date: Mapped[date] = mapped_column(Date, nullable=False)
    semen_bull_id: Mapped[str | None] = mapped_column(String(100), nullable=True)
    bull_breed: Mapped[str | None] = mapped_column(String(100), nullable=True)
    semen_batch: Mapped[str | None] = mapped_column(String(100), nullable=True)
    technician: Mapped[str | None] = mapped_column(String(120), nullable=True)
    remarks: Mapped[str | None] = mapped_column(Text, nullable=True)

    created_by: Mapped[int | None] = mapped_column(ForeignKey("users.user_id"), nullable=True)
    created_at: Mapped[datetime] = mapped_column(DateTime(timezone=True), server_default=func.now())
