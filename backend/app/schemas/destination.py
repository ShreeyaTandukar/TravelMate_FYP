
from datetime import datetime
from pydantic import BaseModel, Field


# Data received when admin creates a destination
class DestinationCreate(BaseModel):
    name: str = Field(min_length=2, max_length=150)
    location: str = Field(max_length=150)
    province: str | None = None
    description: str
    image: str | None = None
    region: str = Field(max_length=100)
    best_season: str = Field(max_length=150)
    climate_type: str | None=None
    scenery_score : float | None = Field(default=None, ge=0, le=10)
    ideal_for_tags: str | None=None
    estimated_cost: str = Field(max_length=100)
    is_active: bool = True
    is_hidden_gem: bool = False


# Data received when admin updates a destination
class DestinationUpdate(BaseModel):
    name: str | None = None
    location: str | None = None
    province: str | None=None
    description: str | None = None
    image: str | None = None
    region: str | None = None
    best_season: str | None = None
    climate_type: str | None = None
    scenery_score: float | None = Field(default=None, ge=0, le=10)
    ideal_for_tags: str | None=None
    estimated_cost: str | None = None
    is_active: bool | None = None
    is_hidden_gem: bool | None = None


# Data returned when destinations are requested
class DestinationResponse(BaseModel):
    id: int
    name: str
    location: str
    province: str | None
    description: str
    image: str | None
    region: str
    best_season: str
    climate_type: str | None
    scenery_score: float | None
    ideal_for_tags: str | None
    estimated_cost: str
    is_active: bool
    is_hidden_gem: bool
    created_at: datetime

    class Config:
        from_attributes = True
