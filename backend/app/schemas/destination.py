
from datetime import datetime
from pydantic import BaseModel, Field


# Data received when admin creates a destination
class DestinationCreate(BaseModel):
    name: str = Field(min_length=2, max_length=150)
    location: str = Field(max_length=150)
    description: str
    image: str | None = None
    region: str = Field(max_length=100)
    best_season: str = Field(max_length=150)
    estimated_cost: str = Field(max_length=100)
    is_active: bool | None = None
    is_hidden_gem: bool = False


# Data received when admin updates a destination
class DestinationUpdate(BaseModel):
    name: str | None = None
    location: str | None = None
    description: str | None = None
    image: str | None = None
    region: str | None = None
    best_season: str | None = None
    estimated_cost: str | None = None
    is_active: bool | None = None
    is_hidden_gem: bool | None = None


# Data returned when destinations are requested
class DestinationResponse(BaseModel):
    id: int
    name: str
    location: str
    description: str
    image: str | None
    region: str
    best_season: str
    estimated_cost: str
    is_active: bool
    is_hidden_gem: bool
    created_at: datetime

    class Config:
        from_attributes = True
