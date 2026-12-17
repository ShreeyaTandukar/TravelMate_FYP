
from sqlalchemy.orm import Session
from fastapi import HTTPException, status

from ..models.destination import Destination
from ..schemas.destination import (
    DestinationCreate,
    DestinationUpdate
)
# Create a new destination
def create_destination(
    data: DestinationCreate,
    db: Session
):
    new_destination = Destination(
        name=data.name,
        location=data.location,
        description=data.description,
        image=data.image,
        region=data.region,
        best_season=data.best_season,
        estimated_cost=data.estimated_cost
    )
    db.add(new_destination)
    db.commit()
    db.refresh(new_destination)

    return new_destination


#Get all active destinations
def get_active_destinations(db: Session):

    destinations = db.query(Destination).filter(
        Destination.is_Active == True
    ).all()
    return destinations

#Get destination by ID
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
            Destination.is_Active == True
        )

    destination = query.first()

    if not destination:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Destination not found"
        )
    return destination


#Update an existing destination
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


#Deactivate a destination
def deactivate_destination(
    destination_id: int,
    db: Session
):

    destination = get_destination_by_id(
        destination_id,
        db,
        include_inactive=True
    )

    if not destination.is_Active:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="Destination is already inactive"
        )

    destination.is_Active = False

    db.commit()
    db.refresh(destination)

    return destination
