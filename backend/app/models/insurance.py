from app.database import Base
from sqlalchemy import (
    Boolean,
    Column,
    Date,
    DateTime,
    ForeignKey,
    Integer,
    Numeric,
    String,
)
from sqlalchemy.orm import relationship
from sqlalchemy.sql import func


class InsuranceRecord(Base):
    __tablename__ = "insurance_records"

    id = Column(Integer, primary_key=True, index=True)
    cattle_id = Column(
        Integer,
        ForeignKey("cattle.id", ondelete="CASCADE"),
        nullable=False,
        index=True,
    )
    provider_name = Column(String(120), nullable=False)
    policy_number = Column(String(100), unique=True, nullable=False, index=True)
    start_date = Column(Date, nullable=False)
    expiry_date = Column(Date, nullable=False, index=True)
    sum_insured = Column(Numeric(10, 2), nullable=False)
    premium_amount = Column(Numeric(10, 2), nullable=True)
    document_url = Column(String(255), nullable=True)
    is_active = Column(Boolean, default=True, nullable=False)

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
    cattle = relationship("Cattle", back_populates="insurance_records")

    def __repr__(self):
        return f"<Insurance Policy: {self.policy_number} ({self.provider_name})>"