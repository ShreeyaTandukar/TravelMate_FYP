from sqlalchemy import Column, Integer, String, Boolean, ForeignKey
from sqlalchemy.orm import relationship

from ..database import Base


class DestinationImage(Base):
    __tablename__ = "destination_images"

    id = Column(Integer, primary_key=True, index=True)

    destination_id = Column(
        Integer,
        ForeignKey("destinations.id"),
        nullable=False,
        index=True
    )

    image_url = Column(String(500), nullable=False)

    is_primary = Column(
        Boolean,
        nullable=False,
        default=False
    )

    destination = relationship("Destination")