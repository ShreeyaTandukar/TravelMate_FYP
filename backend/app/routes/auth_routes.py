from fastapi import APIRouter, Depends
from sqlalchemy.orm import Session

from ..database import get_db
from ..schemas.schema import Register, Login
from ..controllers.auth_controller import(
    register_controller,
    login_controller
)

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