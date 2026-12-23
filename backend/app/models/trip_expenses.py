
from sqlalchemy import (
    Column,
    Integer,
    String,
    Date,
    DateTime,
    DECIMAL,
    Text,
    ForeignKey
)
from sqlalchemy.orm import relationship

from ..database import Base


class TripExpense(Base):
    __tablename__ = "trip_expenses"

    # Primary key
    id = Column(Integer, primary_key=True, index=True)

    # Foreign key
    itinerary_id = Column(
        Integer,
        ForeignKey("itineraries.id"),
        nullable=False,
        index=True
    )

    # Expense information
    category = Column(String(100), nullable=False)
    amount = Column(DECIMAL(10, 2), nullable=False)
    description = Column(Text, nullable=True)
    expense_date = Column(Date, nullable=False)

    # Relationship
    itinerary = relationship("Itinerary")
