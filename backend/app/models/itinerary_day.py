from sqlalchemy import Column, Integer, Date, Text, ForeignKey
from sqlalchemy.orm import relationship

from ..database import Base

class ItineraryDay(Base):
    __tablename__ = "itinerary_days"

    #primary key
    id = Column(Integer, primary_key=True,index=True)
    #foreign key
    itinerary_id = Column(
        Integer,
        ForeignKey("itineraries.id"),
        nullable= False,
        index=True
    )
    destination_id = Column(
        Integer,
        ForeignKey("destinations.id"),
        nullable=True,
        index = True
    )
    #Day information
    day_number = Column(Integer, nullable= False)
    date = Column(Date, nullable=False)
    notes = Column(Text, nullable=True)

    #relationships
    itinerary = relationship("Itinerary")
    destination = relationship("Destination")