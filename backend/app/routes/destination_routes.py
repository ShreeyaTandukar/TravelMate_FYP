from fastapi import APIRouter, Depends
from sqlalchemy.orm import Session

from ..database import get_db
from ..dependencies import get_current_user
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
    deactivate_destination
)
from fastapi import HTTPException,status
router = APIRouter(
    prefix='/destinations',
    tags=["Destinations"]
)

#Admin authorization
def get_admin_user(
        current_users: User = Depends(get_current_user)
):
    if current_users.role !="overall_admin":
        raise HTTPException(
            status_code=status.HTTP_403_FORBIDDEN,
            detail="Only admin can manage destinations."
        )
    return current_users
# creating destination
@router.post("/",response_model=DestinationResponse)
def create_destinations(
    data: DestinationCreate,
    db: Session = Depends(get_db),
    #admin: User = Depends(get_admin_user)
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
def get_destinations(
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
    admin: User = Depends(get_admin_user)
):
    return update_destination(destination_id,data,db)

#Deactivate destination
@router.patch("/{destination_id}/deactivate")
def deactivate_destinations(
    destination_id: int,
    db: Session = Depends(get_db),
    admin: User = Depends(get_admin_user)
):
    return deactivate_destination(destination_id,db)