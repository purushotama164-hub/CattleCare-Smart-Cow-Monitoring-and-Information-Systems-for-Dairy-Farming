from datetime import date, datetime
from decimal import Decimal

from sqlalchemy import Date, DateTime, ForeignKey, Numeric, String, func
from sqlalchemy.orm import Mapped, mapped_column

from app.core.database import Base


class MilkRecord(Base):
    __tablename__ = "milk_records"

    milk_record_id: Mapped[int] = mapped_column(primary_key=True)
    cow_id: Mapped[int] = mapped_column(ForeignKey("cows.cow_id"), nullable=False, index=True)

    date: Mapped[date] = mapped_column(Date, nullable=False)
    morning_yield: Mapped[Decimal | None] = mapped_column(Numeric(5, 2), nullable=True)
    evening_yield: Mapped[Decimal | None] = mapped_column(Numeric(5, 2), nullable=True)
    quality_notes: Mapped[str | None] = mapped_column(String(255), nullable=True)

    created_at: Mapped[datetime] = mapped_column(DateTime(timezone=True), server_default=func.now())
