
from sqlalchemy import (
    Column,
    Integer,
    String,
    Text,
    DECIMAL,
    ForeignKey
)
from sqlalchemy.orm import relationship

from ..database import Base


class Attraction(Base):
    __tablename__ = "attractions"

    # Primary key
    id = Column(Integer, primary_key=True, index=True)

    # Foreign key
    destination_id = Column(
        Integer,
        ForeignKey("destinations.id"),
        nullable=False,
        index=True
    )

    # Attraction information
    name = Column(String(150), nullable=False)
    category = Column(String(100), nullable=True)
    description = Column(Text, nullable=True)
    entry_fee = Column(DECIMAL(10, 2), nullable=True)
    image = Column(String(500), nullable=True)

    # Relationship
    destination = relationship("Destination")
