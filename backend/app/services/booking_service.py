from sqlalchemy.orm import Session
from ..models.booking import Booking
from ..models.room import Room
from ..models.hotel_staff import HotelStaff
def get_hotel_bookings(
        db:Session,
        accommodation_id: int
):
    bookings = db.query(Booking).join(
        Room,
        Booking.room_id == Room.id
    ).filter(
        Room.accommodation_id == accommodation_id
    ).all()
    return bookings