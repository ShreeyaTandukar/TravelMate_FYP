
from sqlalchemy.orm import Session
from fastapi import HTTPException, status
from sqlalchemy import func

from ..models.destination import Destination
from ..schemas.destination import (
    DestinationCreate,
    DestinationUpdate
)
from ..models.attraction import Attraction
from ..models.accommodation import Accommodation
from ..models.activity import Activity
from ..models.destination_img import DestinationImage


# Create a new destination
def create_destination(
    data: DestinationCreate,
    db: Session
):
    # Normalize destination name
    destination_name = data.name.strip()

    # Check whether destination already exists
    existing_destination = db.query(Destination).filter(
        func.lower(Destination.name) == destination_name.lower()
    ).first()

    if existing_destination:
        raise HTTPException(
            status_code=status.HTTP_409_CONFLICT,
            detail="Destination already exists."
        )

    new_destination = Destination(
        name=destination_name,
        location=data.location,
        province=data.province,
        description=data.description,
        image=data.image,
        region=data.region,
        best_season=data.best_season,
        climate_type=data.climate_type,
        scenery_score = data.scenery_score,
        ideal_for_tags = data.ideal_for_tags,
        estimated_cost=data.estimated_cost,
        is_active=data.is_active,
        is_hidden_gem=data.is_hidden_gem
    )

    db.add(new_destination)
    db.commit()
    db.refresh(new_destination)

    return new_destination


# Get all active destinations
def get_active_destinations(db: Session):

    destinations = db.query(Destination).filter(
        Destination.is_active == True
    ).all()

    return destinations


# Get destination by ID
def get_destination_by_id(
    destination_id: int,
    db: Session,
    include_inactive: bool = False
):

    query = db.query(Destination).filter(
        Destination.id == destination_id
    )

    if not include_inactive:
        query = query.filter(
            Destination.is_active == True
        )

    destination = query.first()

    if not destination:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Destination not found"
        )

    return destination


# Update an existing destination
def update_destination(
    destination_id: int,
    data: DestinationUpdate,
    db: Session
):

    destination = get_destination_by_id(
        destination_id,
        db,
        include_inactive=True
    )

    update_data = data.model_dump(
        exclude_unset=True,
        exclude_none=True
    )

    for field, value in update_data.items():
        setattr(destination, field, value)

    db.commit()
    db.refresh(destination)

    return destination


# Deactivate a destination
def deactivate_destination(
    destination_id: int,
    db: Session
):

    destination = get_destination_by_id(
        destination_id,
        db,
        include_inactive=True
    )

    if not destination.is_active:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="Destination is already inactive"
        )

    destination.is_active = False

    db.commit()
    db.refresh(destination)

    return destination

#get complete destination details
def get_destination_details(
        destination_id: int, db:Session
):
    #check whether destination exists and is active
    destination = get_destination_by_id(destination_id, db)
    #get destination gallery images
    images = db.query(DestinationImage).filter(
        DestinationImage.destination_id == destination_id
    ).order_by(
        DestinationImage.is_primary.desc(),
        DestinationImage.id.asc()
    ).all()
    #get destination attraction
    attractions = db.query(Attraction).filter(
        Attraction.destination_id == destination_id
    ).all()
    #get verified hotels
    hotels = db.query(Accommodation).filter(
        Accommodation.destination_id == destination_id,
        Accommodation.accommodation_type == "hotel",
        Accommodation.is_verified == True
    ).all()
    #get verified homestay
    homestays = db.query(Accommodation).filter(
            Accommodation.destination_id == destination_id,
            Accommodation.accommodation_type == "homestay",
            Accommodation.is_verified == True
        ).all()
    #get destination activities
    activities = db.query(Activity).filter(
        Activity.destination_id == destination_id
    ).all()

    return{
        "id": destination.id,
        "name": destination.name,
        "location": destination.location,
        "province": destination.province,
        "description": destination.description,
        "image": destination.image,
        "region": destination.region,
        "best_season": destination.best_season,
        "climate_type": destination.climate_type,
        "scenery_score": destination.scenery_score,
        "ideal_for_tags": destination.ideal_for_tags,
        "estimated_cost": destination.estimated_cost,
        "is_hidden_gem": destination.is_hidden_gem,
        "created_at": destination.created_at,
        "attractions": attractions,
        "hotels": hotels,
        "homestays": homestays,
        "activities": activities,
        "images":images
    }
