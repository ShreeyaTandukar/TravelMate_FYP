from sqlalchemy import Column, Integer, DateTime, DECIMAL, String, ForeignKey
from sqlalchemy.sql import func
from sqlalchemy.orm import relationship

from ..database import Base


class Booking(Base):
    __tablename__ = "bookings"

    id = Column(Integer, primary_key=True, index=True)

    user_id = Column(
        Integer,
        ForeignKey("users.id"),
        nullable=False,
        index=True
    )

    room_id = Column(
        Integer,
        ForeignKey("rooms.id"),
        nullable=False,
        index=True
    )

    booking_date = Column(
        DateTime,
        nullable=False,
        server_default=func.now()
    )

    total_amount = Column(DECIMAL(10, 2), nullable=False)

    status = Column(
        String(50),
        nullable=False,
        default="Pending"
    )

    user = relationship("User")
    room = relationship("Room")