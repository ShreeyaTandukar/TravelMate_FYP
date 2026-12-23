from sqlalchemy import Column, Integer, String, Float, ForeignKey
from sqlalchemy.orm import relationship

from ..database import Base


class DestinationWeather(Base):
    __tablename__ = "destination_weather"

    id = Column(Integer, primary_key=True, index=True)

    destination_id = Column(
        Integer,
        ForeignKey("destinations.id"),
        nullable=False,
        index=True
    )

    month = Column(String(20), nullable=False)
    avg_temp_c = Column(Float, nullable=True)
    rainfall_mm = Column(Float, nullable=True)

    # Maps the Python attribute to the database column named `condition`
    weather_condition = Column("condition", String(100), nullable=True)

    destination = relationship("Destination")