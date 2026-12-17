
from sqlalchemy import Column, Integer, String, Text, Boolean, DateTime
from sqlalchemy.sql import func

from ..database import Base


class Destination(Base):
    __tablename__ = "destinations"

    id = Column(Integer, primary_key=True, index=True)

    name = Column(String(150), nullable=False)
    location = Column(String(150), nullable=False)
    description = Column(Text, nullable=False)
    image = Column(String(500), nullable=True)
    region = Column(String(100), nullable=False)
    best_season = Column(String(150), nullable=False)
    estimated_cost = Column(String(100), nullable=False)

    # Destination availability
    is_active = Column(Boolean, default=True, nullable=False)

    is_hidden_gem = Column(Boolean,default=True, nullable=False)

    # Destination creation date
    created_at = Column(
        DateTime(timezone=True),
        server_default=func.now(),
        nullable=False
    )
    is_hidden_gem = Column(
    Boolean,
    default=False,
    nullable=False
)
