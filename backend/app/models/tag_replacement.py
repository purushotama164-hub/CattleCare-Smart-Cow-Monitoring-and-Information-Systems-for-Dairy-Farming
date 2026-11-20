from app.database import Base
from sqlalchemy import (
    Column,
    DateTime,
    ForeignKey,
    Integer,
    String,
    Text,
)
from sqlalchemy.orm import relationship
from sqlalchemy.sql import func


class TagReplacement(Base):
    __tablename__ = "tag_replacements"

    id = Column(Integer, primary_key=True, index=True)
    cattle_id = Column(
        Integer, ForeignKey("cattle.id", ondelete="CASCADE"), nullable=False, index=True
    )
    old_tag_id = Column(String(50), nullable=False, index=True)
    new_tag_id = Column(String(50), nullable=False, index=True)
    reason = Column(String(100), nullable=False)
    notes = Column(Text, nullable=True)
    replaced_by_user_id = Column(
        Integer, ForeignKey("users.id", ondelete="SET NULL"), nullable=True
    )
    created_at = Column(
        DateTime(timezone=True), server_default=func.now(), nullable=False
    )

    # Relationships
    cattle = relationship("Cattle", back_populates="tag_replacements")
    replaced_by = relationship("User")

    def __repr__(self):
        return f"<TagReplacement cow={self.cattle_id}: {self.old_tag_id} -> {self.new_tag_id} ({self.reason})>"
