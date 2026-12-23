
from fastapi import APIRouter, Depends
from sqlalchemy.orm import Session
from pydantic import BaseModel

from ..database import get_db

from ..schemas.schema import (
    Register,
    Login,
    HotelAdminRegisterRequest,
    ReceptionistRegisterRequest
)

from ..controllers.auth_controller import (
    register_controller,
    hotel_admin_register_controller,
    receptionist_register_controller,
    login_controller,
    refresh_token_controller
)


router = APIRouter(
    prefix="/auth",
    tags=["Authentication"]
)


# Refresh token request body
class RefreshRequest(BaseModel):
    refresh_token: str


# CUSTOMER REGISTRATION
@router.post("/register")
def customer_register(
    data: Register,
    db: Session = Depends(get_db)
):
    return register_controller(data, db)


# HOTEL ADMIN REGISTRATION
@router.post("/register/hotel-admin")
def hotel_admin_register(
    data: HotelAdminRegisterRequest,
    db: Session = Depends(get_db)
):
    return hotel_admin_register_controller(data, db)


# HOTEL RECEPTIONIST REGISTRATION
@router.post("/register/receptionist")
def receptionist_register(
    data: ReceptionistRegisterRequest,
    db: Session = Depends(get_db)
):
    return receptionist_register_controller(data, db)


# USER LOGIN
@router.post("/login")
def login(
    data: Login,
    db: Session = Depends(get_db)
):
    return login_controller(data, db)


# REFRESH ACCESS TOKEN
@router.post("/refresh")
def refresh_token(
    data: RefreshRequest,
    db: Session = Depends(get_db)
):
    return refresh_token_controller(data.refresh_token, db)
