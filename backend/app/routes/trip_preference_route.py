from fastapi import APIRouter, Depends
from sqlalchemy.orm import Session

from ..database import get_db
from ..dependencies import get_current_customer
from ..models.user import User
from ..schemas.schema import TripPreferenceCreate
from ..controllers.trip_controller import save_trip_preferences

router =APIRouter(prefix="/trip-preferences",tags=["Trip Preferences"])

@router.post("/")
def create_trip_preferences(
    data:TripPreferenceCreate,
    db:Session = Depends(get_db),
    current_user: User = Depends(get_current_customer)
):
    return save_trip_preferences(
        data,
        db,
        current_user
    )