from sqlalchemy.orm import Session

from ..services.booking_service import get_hotel_bookings


def get_hotel_bookings_controller(
    db: Session,
    accommodation_id: int
):
    return get_hotel_bookings(
        db=db,
        accommodation_id=accommodation_id
    )