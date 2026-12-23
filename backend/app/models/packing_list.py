
from sqlalchemy import Column, Integer, String, DateTime, ForeignKey
from sqlalchemy.sql import func
from sqlalchemy.orm import relationship

from ..database import Base


class PackingList(Base):
    __tablename__ = "packing_lists"

    # Primary key
    id = Column(Integer, primary_key=True, index=True)

    # Foreign key
    itinerary_id = Column(
        Integer,
        ForeignKey("itineraries.id"),
        nullable=False,
        index=True
    )

    # Packing list information
    title = Column(String(150), nullable=False)

    created_at = Column(
        DateTime(timezone=True),
        server_default=func.now()
    )

    # Relationship
    itinerary = relationship("Itinerary")
