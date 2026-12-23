
from sqlalchemy.orm import Session

from ..models.trip_preference import TripPreference
from ..models.user import User
from ..schemas.schema import TripPreferenceCreate


# Save customer trip preferences
def save_trip_preferences(
    data: TripPreferenceCreate,
    db: Session,
    current_user: User
):
    preferences = TripPreference(
        user_id=current_user.id,

        # Existing questionnaire answers
        trip_type=data.trip_type,
        budget=data.budget,
        duration=data.duration,
        travel_with=data.travel_with,
        season=data.season,

        # Additional proposal fields
        preferred_destination=data.preferred_destination,
        start_date=data.start_date,
        duration_days=data.duration_days,
        preferred_activities=data.preferred_activities,
        travel_interests=data.travel_interests
    )

    db.add(preferences)
    db.commit()
    db.refresh(preferences)

    return {
        "message": "Trip preferences saved successfully!",
        "preferences": {
            "id": preferences.id,
            "user_id": preferences.user_id,

            # Existing questionnaire answers
            "trip_type": preferences.trip_type,
            "budget": preferences.budget,
            "duration": preferences.duration,
            "travel_with": preferences.travel_with,
            "season": preferences.season,

            # Additional proposal fields
            "preferred_destination": preferences.preferred_destination,
            "start_date": preferences.start_date,
            "duration_days": preferences.duration_days,
            "preferred_activities": preferences.preferred_activities,
            "travel_interests": preferences.travel_interests,

            "created_at": preferences.created_at
        }
    }
