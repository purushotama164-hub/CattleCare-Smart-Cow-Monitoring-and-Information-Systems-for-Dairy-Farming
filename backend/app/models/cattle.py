import enum
from app.database import Base
from sqlalchemy import (
    Column,
    Date,
    DateTime,
    Enum,
    ForeignKey,
    Integer,
    Numeric,
    String,
    Text,
)
from sqlalchemy.orm import relationship
from sqlalchemy.sql import func


class CattleGender(str, enum.Enum):
    FEMALE = "female"
    MALE = "male"


class CattleStatus(str, enum.Enum):
    ACTIVE = "active"
    SOLD = "sold"
    DECEASED = "deceased"
    QUARANTINED = "quarantined"


class Cattle(Base):
    __tablename__ = "cattle"

    id = Column(Integer, primary_key=True, index=True)
    # Unique identification via Ear-Tag ID (Core Requirement 1)
    tag_id = Column(String(50), unique=True, index=True, nullable=False)
    name = Column(String(100), nullable=True)
    breed = Column(String(100), nullable=False)
    gender = Column(
        Enum(CattleGender), default=CattleGender.FEMALE, nullable=False
    )
    date_of_birth = Column(Date, nullable=True)
    farm_id = Column(
        Integer, ForeignKey("farms.id", ondelete="CASCADE"), nullable=False
    )
    status = Column(
        Enum(CattleStatus), default=CattleStatus.ACTIVE, nullable=False
    )
    location_or_shed = Column(String(100), nullable=True)
    notes = Column(Text, nullable=True)

    # Dairy Valuation & Sale Tracking
    valuation_amount = Column(Numeric(12, 2), nullable=True)
    last_sale_price = Column(Numeric(12, 2), nullable=True)
    last_sale_date = Column(Date, nullable=True)
    buyer_name = Column(String(120), nullable=True)
    buyer_contact = Column(String(50), nullable=True)
    # Cow Photo for Visual Reference & Identification
    image_url = Column(Text, nullable=True)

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
    farm = relationship("Farm", back_populates="cattle")
    health_records = relationship(
        "HealthRecord", back_populates="cattle", cascade="all, delete-orphan"
    )
    vaccinations = relationship(
        "Vaccination", back_populates="cattle", cascade="all, delete-orphan"
    )
    breeding_records = relationship(
        "BreedingRecord", back_populates="cattle", cascade="all, delete-orphan"
    )
    insurance_records = relationship(
        "InsuranceRecord", back_populates="cattle", cascade="all, delete-orphan"
    )
    veterinary_visits = relationship(
        "VeterinaryVisit", back_populates="cattle", cascade="all, delete-orphan"
    )
    sales = relationship(
        "CattleSale", back_populates="cattle", cascade="all, delete-orphan"
    )
    tag_replacements = relationship(
        "TagReplacement",
        back_populates="cattle",
        cascade="all, delete-orphan",
        order_by="TagReplacement.created_at.desc()",
    )

    def __repr__(self):
        return f"<Cattle Tag: {self.tag_id} | Breed: {self.breed}>"