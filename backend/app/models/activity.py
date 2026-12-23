from sqlalchemy import (
    Column, Integer, String, Text,
    Float, DECIMAL, ForeignKey
)
from sqlalchemy.orm import relationship

from ..database import Base


class Activity(Base):
    __tablename__ = "activities"

    id = Column(Integer, primary_key=True, index=True)

    destination_id = Column(
        Integer,
        ForeignKey("destinations.id"),
        nullable=False,
        index=True
    )

    title = Column(String(150), nullable=False)
    category = Column(String(100), nullable=True)
    description = Column(Text, nullable=True)
    duration_hours = Column(Float, nullable=True)
    price_per_person = Column(DECIMAL(10, 2), nullable=True)
    image_url = Column(String(500), nullable=True)
    external_booking_url = Column(String(500), nullable=True)

    destination = relationship("Destination")