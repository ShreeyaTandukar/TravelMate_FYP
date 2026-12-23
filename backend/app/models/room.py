from sqlalchemy import Column, Integer, String, DECIMAL, Boolean, ForeignKey
from sqlalchemy.orm import relationship

from ..database import Base


class Room(Base):
    __tablename__ = "rooms"

    id = Column(Integer, primary_key=True, index=True)

    accommodation_id = Column(
        Integer,
        ForeignKey("accommodations.id"),
        nullable=False,
        index=True
    )

    room_type = Column(String(100), nullable=False)
    capacity = Column(Integer, nullable=False)
    price_per_night = Column(DECIMAL(10, 2), nullable=False)
    is_available = Column(Boolean, nullable=False, default=True)

    accommodation = relationship("Accommodation")