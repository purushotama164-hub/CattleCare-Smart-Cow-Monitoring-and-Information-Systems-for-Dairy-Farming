from app.database import Base
from sqlalchemy import (
    Column,
    Date,
    DateTime,
    ForeignKey,
    Integer,
    Numeric,
    String,
    Text,
)
from sqlalchemy.orm import relationship
from sqlalchemy.sql import func


class CattleSale(Base):
    __tablename__ = "cattle_sales"

    id = Column(Integer, primary_key=True, index=True)
    cattle_id = Column(
        Integer,
        ForeignKey("cattle.id", ondelete="CASCADE"),
        nullable=False,
        index=True,
    )
    seller_user_id = Column(
        Integer,
        ForeignKey("users.id", ondelete="SET NULL"),
        nullable=True,
        index=True,
    )
    buyer_name = Column(String(120), nullable=False)
    buyer_contact = Column(String(50), nullable=True)
    buyer_unique_id = Column(String(50), nullable=True)
    sale_price = Column(Numeric(12, 2), nullable=False)
    sale_date = Column(Date, nullable=False, server_default=func.current_date())
    notes = Column(Text, nullable=True)

    created_at = Column(
        DateTime(timezone=True), server_default=func.now(), nullable=False
    )

    # Relationships
    cattle = relationship("Cattle", back_populates="sales")
    seller = relationship("User")

    def __repr__(self):
        return f"<CattleSale Cattle ID: {self.cattle_id} | Buyer: {self.buyer_name} | Price: {self.sale_price}>"
