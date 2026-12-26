
from datetime import datetime, date
from pydantic import BaseModel, EmailStr, Field, model_validator
from typing import Any, Literal


# CUSTOMER REGISTRATION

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


# LOGIN

class Login(BaseModel):
    email: EmailStr
    password: str


# USER RESPONSE

class Response(BaseModel):
    id: int
    full_name: str
    email: EmailStr
    role: str
    created_at: datetime

    class Config:
        from_attributes = True


# HOTEL ADMIN REGISTRATION REQUEST

class HotelAdminRegisterRequest(BaseModel):
    full_name: str = Field(min_length=2, max_length=100)
    email: EmailStr
    password: str = Field(min_length=8)
    confirm_password: str

    accommodation_id: int = Field(gt=0)
    contact_number: str = Field(min_length=7, max_length=20)
    verification_details: str = Field(min_length=10, max_length=1000)

    @model_validator(mode="after")
    def check_registration_details(self):
        if self.password != self.confirm_password:
            raise ValueError("Passwords do not match")
        return self



# HOTEL RECEPTIONIST REGISTRATION REQUEST

class ReceptionistRegisterRequest(BaseModel):
    full_name: str = Field(min_length=2, max_length=100)
    email: EmailStr
    password: str = Field(min_length=8)
    confirm_password: str

    accommodation_id: int = Field(gt=0)
    contact_number: str = Field(min_length=7, max_length=20)

    @model_validator(mode="after")
    def check_registration_details(self):
        if self.password != self.confirm_password:
            raise ValueError("Passwords do not match")
        return self


# TRIP PREFERENCE CREATION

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


# TRIP PREFERENCE RESPONSE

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


# ITINERARY CREATION

class ItineraryCreate(BaseModel):
    preference_id: int | None = None
    title: str = Field(min_length=2, max_length=150)
    start_date: date
    end_date: date
    total_budget: float | None = None
    itinerary_details: dict[str, Any] | None = None
    generation_source: str | None = None


# ITINERARY RESPONSE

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
#hotel staff application review
class StaffApplicationReviewRequest(BaseModel):
    decision: Literal["approve","reject"]
# forgot password
class ForgotPasswordRequest(BaseModel):
    email: EmailStr

#verify reset OTP
class VerifyResetOTPRequest(BaseModel):
    email: EmailStr
    opt: str = Field(pattern=r"^[0-9]{6}$")
# RESET PASSWORD
class ResetPasswordRequest(BaseModel):
    email: EmailStr
    opt: str = Field(pattern=r"^[0-9]{6}$")
    new_password: str = Field(min_length=8)
    confirm_password: str
    @model_validator(mode="after")
    def checkPassword(self):
        if self.new_password != self.confirm_password:
            raise ValueError("Password do not match")
        return self

