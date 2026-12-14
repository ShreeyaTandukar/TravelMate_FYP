from fastapi import APIRouter, Depends
from sqlalchemy.orm import Session

from ..database import get_db
from ..schemas.schema import Register, Login
from ..controllers.auth_controller import(
    register_controller,
    login_controller
)
from pydantic import BaseModel
from ..controllers.auth_controller import(register_controller,login_controller,refresh_token_controller)

class RefreshRequest(BaseModel):
    refresh_token: str
router = APIRouter(
    prefix="/auth", tags=["Authentication"]
)
#Customer registration
@router.post("/register")
def register(
    data: Register,
    db: Session = Depends(get_db)
):
    return register_controller(data,db)

#Customer login
@router.post("/login")
def login(
    data:Login,
    db: Session = Depends(get_db)
):
    return login_controller(data,db)
# Refresh access token
@router.post("/refresh")
def refresh_token(
    data: RefreshRequest,
    db: Session = Depends(get_db)
):
    return refresh_token_controller(
        data.refresh_token,
        db
    )