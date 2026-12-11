from fastapi import HTTPException
from sqlalchemy.orm import Session

from ..schemas.schema import Register, Login
from ..services.auth_service import register, login_user

#customer registration controller
def register_controller(data: Register, db: Session):
    user = register(data,db)

    if user is None:
        raise HTTPException(
            status_code = 400,
            detail= "Email is already registered"
        )
    return {
        "message" : "Registration successful!",
        "user": {
            "id": user.id,
            "full_name": user.full_name,
            "email": user.email,
            "role": user.role
        }
    }
#Customer login controller
def login_controller(data: Login, db: Session):
    result = login_user(data,db)
    if result is None: 
        raise HTTPException(
            status_code=401,
            detail = "Invalid email or password"
        )
    if result.get("error") == "pending_approval":
        raise HTTPException(
            status_code = 403,
            detail = "Your account is waiting for admin approval"
        )
    if result.get("error") == "registration_rejected":
        raise HTTPException(
            status_code=403,
            detail= "Your registration was rejected"
        )
    if result.get("error") == "account_locked":
        raise HTTPException(
            status_code=423,
            detail= "Too many incorrect attempts. Your account is temporarily locked for 15 minutes."
        )
    return result