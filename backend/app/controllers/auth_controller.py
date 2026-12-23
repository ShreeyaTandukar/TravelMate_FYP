
from fastapi import HTTPException, status
from sqlalchemy.orm import Session

from ..schemas.schema import (
    Register,
    Login,
    HotelAdminRegisterRequest,
    ReceptionistRegisterRequest
)

from ..services.auth_service import (
    register,
    login_user,
    register_hotel_admin,
    register_receptionist,
    review_staff_application
)

from ..models.user import User
from ..security import verify_token, create_token


# CUSTOMER REGISTRATION
def register_controller(data: Register, db: Session):

    user = register(data, db)

    if user is None:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="Email is already registered."
        )

    return {
        "message": "Registration successful!",
        "user": {
            "id": user.id,
            "full_name": user.full_name,
            "email": user.email,
            "role": user.role
        }
    }


# HOTEL ADMIN REGISTRATION
def hotel_admin_register_controller(
    data: HotelAdminRegisterRequest,
    db: Session
):

    user = register_hotel_admin(data, db)

    return {
        "message": "Hotel Admin registration submitted successfully. Please wait for Overall Admin approval.",
        "user": {
            "id": user.id,
            "full_name": user.full_name,
            "email": user.email,
            "requested_role": user.requested_role,
            "account_status": user.account_status
        }
    }


# HOTEL RECEPTIONIST REGISTRATION
def receptionist_register_controller(
    data: ReceptionistRegisterRequest,
    db: Session
):

    user = register_receptionist(data, db)

    return {
        "message": "Receptionist registration submitted successfully. Please wait for Hotel Admin approval.",
        "user": {
            "id": user.id,
            "full_name": user.full_name,
            "email": user.email,
            "requested_role": user.requested_role,
            "account_status": user.account_status
        }
    }


# USER LOGIN
def login_controller(data: Login, db: Session):

    res
# USER LOGIN
def login_controller(data: Login, db: Session):

    result = login_user(data, db)

    if result is None:
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Invalid email or password."
        )

    if result.get("error") == "registration_rejected":
        raise HTTPException(
            status_code=status.HTTP_403_FORBIDDEN,
            detail="Your registration was rejected."
        )

    if result.get("error") == "account_locked":
        raise HTTPException(
            status_code=status.HTTP_423_LOCKED,
            detail="Too many incorrect attempts. Your account is temporarily locked for 15 minutes."
        )

    return result



# REFRESH ACCESS TOKEN
def refresh_token_controller(
    refresh_token: str,
    db: Session
):

    payload = verify_token(refresh_token, "refresh")

    if payload is None:
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Session expired. Please log in again."
        )

    user_id = int(payload["sub"])

    user = db.query(User).filter(
        User.id == user_id
    ).first()

    if not user:
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="User account not found."
        )

    if user.account_status in ["pending", "rejected"]:
        raise HTTPException(
            status_code=status.HTTP_403_FORBIDDEN,
            detail="Your account is not approved."
        )

    new_access_token = create_token(user.id)

    return {
        "access_token": new_access_token,
        "token_type": "bearer"
    }
#review hotel staff application
def review_staff_application_controller(
        application_id: int,
        decision: str,
        reviewer: User,
        db: Session
):
    applicant = review_staff_application(
        application_id = application_id,
        decision = decision,
        reviewer=reviewer,
        db=db
    )
    return{
        "message":(
            "Application approved sucessfully."
            if decision == "approve"
            else "application rejected successfully"
        ),
        "user": {
            "id": applicant.id,
            "full_name": applicant.full_name,
            "email":applicant.email,
            "requested_role": applicant.requested_role,
            "account_status": applicant.account_status
        }
    }
