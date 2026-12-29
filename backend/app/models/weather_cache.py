from sqlalchemy import Column, Integer, ForeignKey, DateTime, JSON
from sqlalchemy.orm import relationship
from sqlalchemy.sql import func

from ..database import Base

class WeatherCache(Base):
    __tablename__ = "weather_cache"

    id = Column(Integer, primary_key=True, index= True)
    destination_id = Column(
        Integer,
        ForeignKey("destinations.id"),
        nullable=False,
        unique=True,
        index=True
    )
    weather_data = Column(JSON, nullable=False)

    fetched_at = Column(
        DateTime,
        server_default = func.now(),
        nullable = False
    )
    expires_at = Column(
        DateTime,
        nullable=False
    )
    destination = relationship("Destination")