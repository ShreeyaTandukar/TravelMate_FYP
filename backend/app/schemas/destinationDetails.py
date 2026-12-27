
from datetime import datetime
from decimal import Decimal

from pydantic import BaseModel, Field


class DestinationImageDetail(BaseModel):
    id: int
    image_url: str
    is_primary: bool

    class Config:
        from_attributes = True


class AttractionDetail(BaseModel):
    id: int
    name: str
    category: str | None = None
    description: str | None = None
    entry_fee: Decimal | None = None
    image: str | None = None

    class Config:
        from_attributes = True


class AccommodationDetail(BaseModel):
    id: int
    name: str
    address: str | None = None
    description: str | None = None
    rating: float | None = None
    image: str | None = None
    accommodation_type: str

    class Config:
        from_attributes = True


class ActivityDetails(BaseModel):
    id: int
    title: str
    category: str | None = None
    description: str | None = None
    duration_hours: float | None = None
    price_per_person: Decimal | None = None
    image_url: str | None = None
    external_booking_url: str | None = None

    class Config:
        from_attributes = True


class DestinationDetails(BaseModel):
    id: int
    name: str
    location: str
    province: str | None = None
    description: str
    image: str | None = None
    region: str
    best_season: str
    climate_type: str | None = None
    scenery_score: float | None = None
    ideal_for_tags: str | None = None
    estimated_cost: str
    is_hidden_gem: bool
    created_at: datetime

    images: list[DestinationImageDetail] = Field(default_factory=list)
    attractions: list[AttractionDetail] = Field(default_factory=list)
    hotels: list[AccommodationDetail] = Field(default_factory=list)
    homestays: list[AccommodationDetail] = Field(default_factory=list)
    activities: list[ActivityDetails] = Field(default_factory=list)

    class Config:
        from_attributes = True
