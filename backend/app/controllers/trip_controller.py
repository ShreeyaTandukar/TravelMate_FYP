from sqlalchemy.orm import Session
from ..models.trip_preference import TripPreference
from ..models.user import User
from ..schemas.schema import TripPreferenceCreate

#Save customer trip preference

def save_trip_preferences(
        data: TripPreferenceCreate,
        db:Session,
        current_user: User
):
    preferences = TripPreference(
        user_id = current_user.id,
        trip_type=data.trip_type,
        budget=data.budget,
        duration=data.duration,
        travel_with=data.travel_with,
        season =data.season
    )
    db.add(preferences)
    db.commit()
    db.refresh(preferences)
    return {
        "message": "Trip preferences saved sucessfully!",
        "preferences":{
            "id": preferences.id,
            "user_id":preferences.user_id,
            "trip_type": preferences.trip_type,
            "budget": preferences.budget,
            "duration":preferences.duration,
            "travel_with" : preferences.travel_with,
            "season": preferences.season,
            "created_at": preferences.created_at
        }
    }