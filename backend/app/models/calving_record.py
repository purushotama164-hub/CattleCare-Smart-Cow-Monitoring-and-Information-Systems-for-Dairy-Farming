from datetime import date, datetime
from decimal import Decimal

from sqlalchemy import Enum as SAEnum
from sqlalchemy import Date, DateTime, ForeignKey, Integer, Numeric, String, Text, func
from sqlalchemy.orm import Mapped, mapped_column

from app.core.database import Base
from app.models.enums import CowGender, DeliveryType


class CalvingRecord(Base):
    __tablename__ = "calving_records"

    calving_id: Mapped[int] = mapped_column(primary_key=True)
    pregnancy_id: Mapped[int | None] = mapped_column(ForeignKey("pregnancy_records.pregnancy_id"), nullable=True)
    mother_cow_id: Mapped[int] = mapped_column(ForeignKey("cows.cow_id"), nullable=False, index=True)

    delivery_date: Mapped[date] = mapped_column(Date, nullable=False)
    delivery_type: Mapped[DeliveryType] = mapped_column(SAEnum(DeliveryType, name="delivery_type"), nullable=False)
    number_of_calves: Mapped[int] = mapped_column(Integer, default=1, nullable=False)
    calf_gender: Mapped[CowGender | None] = mapped_column(SAEnum(CowGender, name="calf_gender"), nullable=True)
    calf_ear_tag: Mapped[str | None] = mapped_column(String(50), nullable=True)

    # If the calf is registered as its own cow row, link it here.
    calf_cow_id: Mapped[int | None] = mapped_column(ForeignKey("cows.cow_id"), nullable=True)

    calf_weight: Mapped[Decimal | None] = mapped_column(Numeric(6, 2), nullable=True)
    complications: Mapped[str | None] = mapped_column(Text, nullable=True)
    veterinarian: Mapped[str | None] = mapped_column(String(120), nullable=True)
    remarks: Mapped[str | None] = mapped_column(Text, nullable=True)

    created_at: Mapped[datetime] = mapped_column(DateTime(timezone=True), server_default=func.now())
