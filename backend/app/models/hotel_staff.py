from sqlalchemy import Column, Integer, DateTime, Boolean, ForeignKey
from sqlalchemy.sql import func
from sqlalchemy.orm import relationship

from ..database import Base


class HotelStaff(Base):
    __tablename__ = "hotel_staff"

    id = Column(Integer, primary_key=True, index=True)

    user_id = Column(
        Integer,
        ForeignKey("users.id"),
        nullable=False,
        index=True
    )

    accommodation_id = Column(
        Integer,
        ForeignKey("accommodations.id"),
        nullable=False,
        index=True
    )

    assigned_at = Column(
        DateTime,
        server_default=func.now()
    )

    is_active = Column(Boolean, nullable=False, default=True)

    user = relationship("User")
    accommodation = relationship("Accommodation")