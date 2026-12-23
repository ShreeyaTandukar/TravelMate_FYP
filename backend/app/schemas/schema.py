
from datetime import datetime, date
from pydantic import BaseModel, EmailStr, Field, model_validator
from typing import Literal
from typing import Any


# Data received when a user registers
class Register(BaseModel):
    full_name: str = Field(min_length=2, max_length=100)
    email: EmailStr
    password: str = Field(min_length=8)
    confirm_password: str

    @model_validator(mode="after")
    def check_password(self):
        if self.password != self.confirm_password:
            raise ValueError("Passwords do not match")
        return self


# Data received when a user logs in
class Login(BaseModel):
    email: EmailStr
    password: str


# Data returned about a user
class Response(BaseModel):
    id: int
    full_name: str
    email: EmailStr
    role: str
    created_at: datetime

    class Config:
        from_attributes = True


# Data received when an admin requests registration
class AdminRegisterRequest(BaseModel):
    full_name: str = Field(min_length=2, max_length=100)
    email: EmailStr
    password: str = Field(min_length=8)
    confirm_password: str
    requested_role: Literal["hotel_admin", "activity_admin"]

    @model_validator(mode="after")
    def check_password_match(self):
        if self.password != self.confirm_password:
            raise ValueError("Passwords do not match")
        return self


# Data received when a customer submits trip preferences
class TripPreferenceCreate(BaseModel):
    trip_type: str
    budget: str
    duration: str
    travel_with: str
    season: str

    preferred_destination: str | None = None
    start_date: date | None = None
    duration_days: int | None = None
    preferred_activities: str | None = None
    travel_interests: str | None = None


# Data returned when trip preferences are retrieved
class TripPreferenceResponse(BaseModel):
    id: int
    user_id: int

    trip_type: str
    budget: str
    duration: str
    travel_with: str
    season: str

    preferred_destination: str | None = None
    start_date: date | None = None
    duration_days: int | None = None
    preferred_activities: str | None = None
    travel_interests: str | None = None

    created_at: datetime | None = None

    class Config:
        from_attributes = True

# data received when a customer creates an itinerary
class ItineraryCreate(BaseModel):
    preference_id: int | None = None
    title: str = Field(min_length=2, max_length=150)
    start_date: date
    end_date: date
    total_budget: float | None = None
    itinerary_details: dict[str, Any] | None = None
    generation_source: str | None = None


class ItineraryResponse(BaseModel):
    id: int
    user_id: int
    preference_id: int | None = None
    title: str
    start_date: date
    end_date: date
    total_budget: float | None = None
    itinerary_details: dict[str, Any] | None = None
    generation_source: str | None = None
    created_at: datetime | None = None
    updated_at: datetime | None = None

    class Config:
        from_attributes = True
