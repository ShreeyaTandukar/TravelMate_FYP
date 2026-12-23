
from sqlalchemy import (
    Column,
    Integer,
    String,
    DateTime,
    Date,
    Text,
    ForeignKey
)
from sqlalchemy.sql import func
from sqlalchemy.orm import relationship

from ..database import Base


class TripPreference(Base):
    __tablename__ = "trip_preferences"

    # Primary key
    # Keeping the existing database column name for compatibility.
    id = Column(Integer, primary_key=True, index=True)

    # Foreign key connecting to users
    user_id = Column(
        Integer,
        ForeignKey("users.id"),
        nullable=False,
        index=True
    )

    # Existing questionnaire fields
    trip_type = Column(String(100), nullable=False)
    budget = Column(String(100), nullable=False)
    duration = Column(String(100), nullable=False)
    travel_with = Column(String(100), nullable=False)
    season = Column(String(100), nullable=False)

    # Additional proposal fields
    preferred_destination = Column(String(150), nullable=True)
    start_date = Column(Date, nullable=True)
    duration_days = Column(Integer, nullable=True)
    preferred_activities = Column(Text, nullable=True)
    travel_interests = Column(Text, nullable=True)

    # Submission date
    created_at = Column(
        DateTime(timezone=True),
        server_default=func.now()
    )

    # Relationship with User
    user = relationship(
        "User",
        back_populates="trip_preferences"
    )
