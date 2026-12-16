
from sqlalchemy import Column, Integer, String, DateTime, ForeignKey
from sqlalchemy.sql import func
from sqlalchemy.orm import relationship

from ..database import Base


class TripPreference(Base):
    __tablename__ = "trip_preferences"

    # Primary key
    id = Column(Integer, primary_key=True, index=True)

    # Foreign key connecting to users table
    user_id = Column(
        Integer,
        ForeignKey("users.id"),
        nullable=False,
        index=True
    )

    # Questionnaire answers
    trip_type = Column(String(100), nullable=False)
    budget = Column(String(100), nullable=False)
    duration = Column(String(100), nullable=False)
    travel_with = Column(String(100), nullable=False)
    season = Column(String(100), nullable=False)

    # Submission date
    created_at = Column(
        DateTime(timezone=True),
        server_default=func.now()
    )

    # Relationship with User model
    user = relationship(
        "User",
        back_populates="trip_preferences"
    )
