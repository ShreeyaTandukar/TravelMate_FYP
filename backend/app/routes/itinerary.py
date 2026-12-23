
from fastapi import APIRouter, Depends
from sqlalchemy.orm import Session

from ..database import get_db
from ..dependencies import get_current_customer
from ..models.user import User
from ..schemas.schema import ItineraryCreate
from ..controllers.itinerary_controller import save_itinerary


router = APIRouter(
    prefix="/itineraries",
    tags=["Itineraries"]
)


@router.post("/")
def create_itinerary(
    data: ItineraryCreate,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_customer)
):
    return save_itinerary(
        data,
        db,
        current_user
    )
