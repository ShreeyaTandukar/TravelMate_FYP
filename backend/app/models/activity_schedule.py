from sqlalchemy import Column, Integer, Date, Time, ForeignKey
from sqlalchemy.orm import relationship

from ..database import Base


class ActivitySchedule(Base):
    __tablename__ = "activity_schedules"

    id = Column(Integer, primary_key=True, index=True)

    activity_id = Column(
        Integer,
        ForeignKey("activities.id"),
        nullable=False,
        index=True
    )

    scheduled_date = Column(Date, nullable=False)
    start_time = Column(Time, nullable=False)
    end_time = Column(Time, nullable=False)

    available_slots = Column(
        Integer,
        nullable=False,
        default=0
    )

    activity = relationship("Activity")