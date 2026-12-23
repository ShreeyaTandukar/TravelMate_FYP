
from sqlalchemy.orm import Session

from ..models.itinerary import Itinerary
from ..models.user import User
from ..schemas.schema import ItineraryCreate
from ..models.trip_preference import TripPreference
from fastapi import HTTPException


# Save a generated itinerary
def save_itinerary(
    data: ItineraryCreate,
    db: Session,
    current_user: User
):
    #Verify that the preference belongs to the logged in customer
    if data.preference_id is not None:
        preference = db.query(TripPreference).filter(
            TripPreference.id == data.preference_id,
            TripPreference.user_id == current_user.id
        ).first()
        if preference is None:
            raise HTTPException(
                status_code=404,
                detail= "Trip prefernece not found"
            )
    itinerary = Itinerary(
        user_id=current_user.id,
        preference_id=data.preference_id,
        title=data.title,
        start_date=data.start_date,
        end_date=data.end_date,
        total_budget=data.total_budget,
        itinerary_details=data.itinerary_details,
        generation_source=data.generation_source
    )

    db.add(itinerary)
    db.commit()
    db.refresh(itinerary)

    return {
        "message": "Itinerary saved successfully!",
        "itinerary": {
            "id": itinerary.id,
            "user_id": itinerary.user_id,
            "preference_id": itinerary.preference_id,
            "title": itinerary.title,
            "start_date": itinerary.start_date,
            "end_date": itinerary.end_date,
            "total_budget": itinerary.total_budget,
            "itinerary_details": itinerary.itinerary_details,
            "generation_source": itinerary.generation_source,
            "created_at": itinerary.created_at,
            "updated_at": itinerary.updated_at
        }
    }
