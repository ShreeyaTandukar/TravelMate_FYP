from sqlalchemy import Column, Integer, String, DateTime, DECIMAL, ForeignKey
from sqlalchemy.orm import relationship

from ..database import Base


class Payment(Base):
    __tablename__ = "payments"

    id = Column(Integer, primary_key=True, index=True)

    booking_id = Column(
        Integer,
        ForeignKey("bookings.id"),
        nullable=False,
        index=True
    )

    gateway = Column(String(50), nullable=False)
    transaction_ref = Column(String(255), nullable=True)
    amount = Column(DECIMAL(10, 2), nullable=False)

    status = Column(
        String(50),
        nullable=False,
        default="Pending"
    )

    paid_at = Column(DateTime, nullable=True)

    booking = relationship("Booking")