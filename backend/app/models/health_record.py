import enum
from app.database import Base
from sqlalchemy import (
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


class HealthStatus(str, enum.Enum):
    HEALTHY = "healthy"
    UNDER_TREATMENT = "under_treatment"
    RECOVERED = "recovered"
    CHRONIC = "chronic"


class HealthRecord(Base):
    __tablename__ = "health_records"

    id = Column(Integer, primary_key=True, index=True)
    cattle_id = Column(
        Integer,
        ForeignKey("cattle.id", ondelete="CASCADE"),
        nullable=False,
        index=True,
    )
    record_date = Column(Date, nullable=False, server_default=func.current_date())
    diagnosis = Column(String(255), nullable=False)
    symptoms = Column(Text, nullable=True)
    treatment = Column(Text, nullable=True)
    vet_name = Column(String(100), nullable=True)
    status = Column(
        Enum(HealthStatus), default=HealthStatus.UNDER_TREATMENT, nullable=False
    )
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
    cattle = relationship("Cattle", back_populates="health_records")

    def __repr__(self):
        return (
            f"<HealthRecord Cattle ID: {self.cattle_id} - {self.diagnosis}>"
        )   