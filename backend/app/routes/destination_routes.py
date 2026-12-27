from fastapi import APIRouter, Depends
from sqlalchemy.orm import Session

from ..database import get_db
from ..dependencies import get_current_admin
from ..models.user import User
from ..schemas.destination import (
    DestinationCreate,
    DestinationUpdate,
    DestinationResponse
)
from ..controllers.destination_controller import(
    create_destination,
    get_active_destinations,
    get_destination_by_id,
    update_destination,
    deactivate_destination,
    get_destination_details
)
from ..schemas.destinationDetails import DestinationDetails
from fastapi import HTTPException,status
router = APIRouter(
    prefix='/destinations',
    tags=["Destinations"]
)


# creating destination
@router.post("/",response_model=DestinationResponse)
def create_destinations(
    data: DestinationCreate,
    db: Session = Depends(get_db),
    admin: User = Depends(get_current_admin)
):
    return create_destination(data,db)

#get all active destinations
@router.get("/",response_model=list[DestinationResponse])
def get_destinations(
    db: Session = Depends(get_db)
):
    return get_active_destinations(db)

#get destination by ID
@router.get("/{destination_id}", response_model=DestinationResponse)
def get_destination(
    destination_id : int,
    db: Session = Depends(get_db)
):
    return get_destination_by_id(destination_id,db)

#update destination
@router.put("/{destination_id}", response_model=DestinationResponse)
def update_destinations(
    destination_id: int,
    data: DestinationUpdate,
    db: Session = Depends(get_db),
    admin: User = Depends(get_current_admin)
):
    return update_destination(destination_id,data,db)

#Deactivate destination
@router.patch("/{destination_id}/deactivate")
def deactivate_destinations(
    destination_id: int,
    db: Session = Depends(get_db),
    admin: User = Depends(get_current_admin)
):
    return deactivate_destination(destination_id,db)
#get complete destination details
@router.get(
    "/{destination_id}/details",
    response_model=DestinationDetails
)
def get_complete_destination_details(
    destination_id: int,
    db: Session = Depends(get_db)
):
    return get_destination_details(
        destination_id,
        db
    )