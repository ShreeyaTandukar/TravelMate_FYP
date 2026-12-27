from sqlalchemy import Column, Integer, String, Text, Float, Boolean, ForeignKey
from sqlalchemy.orm import relationship

from ..database import Base


class Accommodation(Base):
    __tablename__ = "accommodations"

    id = Column(Integer, primary_key=True, index=True)

    destination_id = Column(
        Integer,
        ForeignKey("destinations.id"),
        nullable=False,
        index=True
    )

    name = Column(String(150), nullable=False)
    address = Column(String(255), nullable=True)
    description = Column(Text, nullable=True)
    rating = Column(Float, nullable=True)
    image = Column(String(500), nullable=True)
    is_verified = Column(Boolean, nullable=False, default=False)
    accommodation_type = Column(String(50), nullable=False, default="hotel")

    destination = relationship("Destination")