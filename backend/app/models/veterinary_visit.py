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


class VeterinaryVisit(Base):
    __tablename__ = "veterinary_visits"

    id = Column(Integer, primary_key=True, index=True)
    cattle_id = Column(
        Integer,
        ForeignKey("cattle.id", ondelete="CASCADE"),
        nullable=False,
        index=True,
    )
    vet_id = Column(
        Integer,
        ForeignKey("users.id", ondelete="SET NULL"),
        nullable=True,
        index=True,
    )
    vet_name = Column(String(100), nullable=False)
    visit_date = Column(Date, nullable=False, server_default=func.current_date())
    reason_for_visit = Column(String(255), nullable=False)
    clinical_observations = Column(Text, nullable=True)
    recommendations = Column(Text, nullable=True)
    prescribed_medication = Column(Text, nullable=True)
    follow_up_date = Column(Date, nullable=True)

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
    cattle = relationship("Cattle", back_populates="veterinary_visits")
    veterinarian = relationship("User")

    def __repr__(self):
        return f"<VeterinaryVisit Cattle ID: {self.cattle_id} - Vet: {self.vet_name}>"