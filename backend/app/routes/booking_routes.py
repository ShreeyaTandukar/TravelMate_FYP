from fastapi import APIRouter, Depends
from sqlalchemy.orm import Session

from ..database import get_db
from ..dependencies import (
    get_current_staff_accommodation,
    get_current_user
)
from ..models.user import User
from ..controllers.booking_controller import (
    get_hotel_bookings_controller
)

router = APIRouter(
    prefix="/bookings",
    tags=["Bookings"]
)


@router.get("/hotel")
def view_hotel_bookings(
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
    accommodation_id: int = Depends(get_current_staff_accommodation)
):
    return get_hotel_bookings_controller(
        db=db,
        accommodation_id=accommodation_id
    )