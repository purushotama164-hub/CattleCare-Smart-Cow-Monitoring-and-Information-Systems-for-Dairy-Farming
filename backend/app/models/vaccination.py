from app.database import Base
from sqlalchemy import (
    Column,
    Date,
    DateTime,
    ForeignKey,
    Integer,
    String,
    Text,
)
from sqlalchemy.orm import relationship
from sqlalchemy.sql import func


class Vaccination(Base):
    __tablename__ = "vaccinations"

    id = Column(Integer, primary_key=True, index=True)
    cattle_id = Column(
        Integer,
        ForeignKey("cattle.id", ondelete="CASCADE"),
        nullable=False,
        index=True,
    )
    vaccine_name = Column(
        String(120), nullable=False
    )  # e.g., FMD, Brucellosis, Anthrax, Blackleg
    administered_date = Column(Date, nullable=False)
    next_due_date = Column(
        Date, nullable=True, index=True
    )  # Used for Phase 13 reminder alerts!
    batch_number = Column(String(50), nullable=True)
    administered_by = Column(String(100), nullable=True)
    remarks = Column(Text, nullable=True)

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
    cattle = relationship("Cattle", back_populates="vaccinations")

    def __repr__(self):
        return f"<Vaccination {self.vaccine_name} for Cattle ID: {self.cattle_id}>"