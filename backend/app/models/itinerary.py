
from sqlalchemy import (
    Column,
    Integer,
    String,
    Date,
    DateTime,
    DECIMAL,
    ForeignKey,
    JSON
)
from sqlalchemy.sql import func
from sqlalchemy.orm import relationship

from ..database import Base


class Itinerary(Base):
    __tablename__ = "itineraries"

    # Primary key
    id = Column(Integer, primary_key=True, index=True)

    # Foreign keys
    user_id = Column(
        Integer,
        ForeignKey("users.id"),
        nullable=False,
        index=True
    )

    preference_id = Column(
        Integer,
        ForeignKey("trip_preferences.id"),
        nullable=True,
        index=True
    )

    # Basic itinerary information
    title = Column(String(150), nullable=False)
    start_date = Column(Date, nullable=False)
    end_date = Column(Date, nullable=False)
    total_budget = Column(DECIMAL(10, 2), nullable=True)

    # Stores Gemini's generated itinerary in JSON format
    itinerary_details = Column(JSON, nullable=True)

    # Records how the itinerary was generated
    # Example: "preferences" or "chatbot"
    generation_source = Column(String(30), nullable=True)

    # Automatically tracks creation and modification times
    created_at = Column(
        DateTime(timezone=True),
        server_default=func.now()
    )

    updated_at = Column(
        DateTime(timezone=True),
        server_default=func.now(),
        server_onupdate=func.now()
    )

    # Relationships
    user = relationship("User")
    preference = relationship("TripPreference")
