from sqlalchemy import Column,Integer,String,Text,Boolean
from sqlalchemy.sql import func
from sqlalchemy import DateTime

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
    estimated_cost =Column(String(100), nullable=False)
    is_Active = Column(Boolean, default=True, nullable=False)

    created_at = Column(
        DateTime(timezone=True),
        server_default=func.now()
    )