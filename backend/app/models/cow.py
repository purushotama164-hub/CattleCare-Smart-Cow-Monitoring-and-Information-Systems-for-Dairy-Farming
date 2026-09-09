from datetime import date, datetime
from decimal import Decimal

from sqlalchemy import Enum as SAEnum
from sqlalchemy import Date, DateTime, ForeignKey, Numeric, String, func
from sqlalchemy.orm import Mapped, mapped_column, relationship

from app.core.database import Base
from app.models.enums import CowGender, CowStatus


class Cow(Base):
    __tablename__ = "cows"

    cow_id: Mapped[int] = mapped_column(primary_key=True)
    ear_tag_number: Mapped[str] = mapped_column(String(50), unique=True, nullable=False, index=True)
    cow_name: Mapped[str | None] = mapped_column(String(100), nullable=True)

    owner_id: Mapped[int] = mapped_column(ForeignKey("owners.owner_id"), nullable=False)
    breed: Mapped[str | None] = mapped_column(String(100), nullable=True)
    gender: Mapped[CowGender] = mapped_column(SAEnum(CowGender, name="cow_gender"), nullable=False)
    date_of_birth: Mapped[date | None] = mapped_column(Date, nullable=True)
    colour: Mapped[str | None] = mapped_column(String(50), nullable=True)
    weight: Mapped[Decimal | None] = mapped_column(Numeric(6, 2), nullable=True)

    purchase_date: Mapped[date | None] = mapped_column(Date, nullable=True)
    purchase_price: Mapped[Decimal | None] = mapped_column(Numeric(10, 2), nullable=True)
    current_value: Mapped[Decimal | None] = mapped_column(Numeric(10, 2), nullable=True)

    photo_url: Mapped[str | None] = mapped_column(String(500), nullable=True)
    status: Mapped[CowStatus] = mapped_column(
        SAEnum(CowStatus, name="cow_status"), default=CowStatus.ACTIVE, nullable=False
    )

    # Self-referencing FK: lets a calf's cow row point back to its mother's cow row.
    mother_cow_id: Mapped[int | None] = mapped_column(ForeignKey("cows.cow_id"), nullable=True)

    registered_by: Mapped[int | None] = mapped_column(ForeignKey("users.user_id"), nullable=True)

    created_at: Mapped[datetime] = mapped_column(DateTime(timezone=True), server_default=func.now())
    updated_at: Mapped[datetime | None] = mapped_column(DateTime(timezone=True), onupdate=func.now())

    owner: Mapped["Owner"] = relationship(back_populates="cows")
    mother: Mapped["Cow | None"] = relationship(remote_side=[cow_id])

    def __repr__(self) -> str:
        return f"<Cow {self.cow_id} tag={self.ear_tag_number}>"
