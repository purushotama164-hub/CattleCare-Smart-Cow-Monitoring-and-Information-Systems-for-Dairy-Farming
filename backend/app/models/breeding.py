import enum
from app.database import Base
from sqlalchemy import (
    Boolean,
    Column,
    Date,
    DateTime,
    Enum,
    ForeignKey,
    Integer,
    String,
    Text,
)
from sqlalchemy.orm import relationship
from sqlalchemy.sql import func


class BreedingType(str, enum.Enum):
    ARTIFICIAL_INSEMINATION = "artificial_insemination"
    NATURAL = "natural"


class CalvingOutcome(str, enum.Enum):
    SUCCESSFUL_FEMALE = "successful_female"
    SUCCESSFUL_MALE = "successful_male"
    TWINS = "twins"
    ABORTION = "abortion"
    STILLBORN = "stillborn"


class BreedingRecord(Base):
    __tablename__ = "breeding_records"

    id = Column(Integer, primary_key=True, index=True)
    cattle_id = Column(
        Integer,
        ForeignKey("cattle.id", ondelete="CASCADE"),
        nullable=False,
        index=True,
    )
    insemination_date = Column(Date, nullable=False)
    breeding_type = Column(
        Enum(BreedingType),
        default=BreedingType.ARTIFICIAL_INSEMINATION,
        nullable=False,
    )
    sire_details = Column(
        String(100), nullable=True
    )  # Bull identification / Semen straw code
    is_pregnant = Column(
        Boolean, nullable=True
    )  # None = Pending, True = Confirmed, False = Not pregnant
    pregnancy_check_date = Column(Date, nullable=True)
    expected_calving_date = Column(
        Date, nullable=True, index=True
    )  # ~280-285 days after successful service
    calving_date = Column(Date, nullable=True)
    calving_outcome = Column(Enum(CalvingOutcome), nullable=True)
    notes = Column(Text, nullable=True)

    created_at = Column(
        DateTime(timezone=True), server_default=func.now(), nullable=False
    )
    updated_at = Column(
        DateTime(timezone=True),
        server_default=func.now(),
        onupdate=func.now(),
        nullable=False,
    )

    # Relationships
    cattle = relationship("Cattle", back_populates="breeding_records")

    def __repr__(self):
        return f"<BreedingRecord Cattle ID: {self.cattle_id} - Date: {self.insemination_date}>"