
from fastapi import APIRouter, Depends
from sqlalchemy.orm import Session
from pydantic import BaseModel

from ..database import get_db
from ..dependencies import get_current_pending_applicant,require_roles
from ..models.user import User

from ..schemas.schema import (
    Register,
    Login,
    HotelAdminRegisterRequest,
    ReceptionistRegisterRequest,
    StaffApplicationReviewRequest,
    ForgotPasswordRequest,
    VerifyResetOTPRequest,
    ResetPasswordRequest
)

from ..controllers.auth_controller import (
    register_controller,
    hotel_admin_register_controller,
    receptionist_register_controller,
    login_controller,
    refresh_token_controller,
    review_staff_application_controller,
    forgotPasswordController,
    verify_reset_opt_controller,
    ResetPassword_Controller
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
#check application status
@router.get("/application-status")
def application_status(
    current_user =Depends(get_current_pending_applicant)
):
   return {
    "message": "Application status retrieved successfully",
    "user": {
        "id": current_user.id,
        "full_name": current_user.full_name,
        "email": current_user.email,
        "requested_role": current_user.requested_role,
        "account_status": current_user.account_status
    }
}

# REVIEW HOTEL STAFF APPLICATION
@router.post("/applications/{application_id}/review")
def review_application(
    application_id: int,
    data: StaffApplicationReviewRequest,
    reviewer: User = Depends(
        require_roles("overall_admin", "hotel_admin")
    ),
    db: Session = Depends(get_db)
):
    return review_staff_application_controller(
        application_id=application_id,
        decision=data.decision,
        reviewer=reviewer,
        db=db
    )
#forgot password
@router.post("/forgot-password")
def forgot_password(
    data: ForgotPasswordRequest,
    db: Session = Depends(get_db)
):
    return forgotPasswordController(data,db)
#verify.reset otp
@router.post("/verify-reset-otp")
def verify_reset_otp(
    data:VerifyResetOTPRequest,
    db: Session = Depends(get_db)
):
    return verify_reset_opt_controller(data,db)

#reset password
@router.post("/reset-password")
def reset_password(
    data: ResetPasswordRequest,
    db: Session = Depends(get_db)
):
    return ResetPassword_Controller(data, db)
