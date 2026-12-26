
from fastapi import HTTPException, status
from sqlalchemy.orm import Session

from ..schemas.schema import (
    Register,
    Login,
    HotelAdminRegisterRequest,
    ReceptionistRegisterRequest,
    ForgotPasswordRequest,
    VerifyResetOTPRequest,
    ResetPasswordRequest
)

from ..services.auth_service import (
    register,
    login_user,
    register_hotel_admin,
    register_receptionist,
    review_staff_application
)

from datetime import datetime, timedelta, timezone
from ..models.password_reset import ResetPassword
from ..services.otpService import generateOPT, hashedOPT, verifyOPT
from ..services.emailService import send_email
from ..security import hash_password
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

    if user.account_status != "active":
        raise HTTPException(
            status_code=status.HTTP_403_FORBIDDEN,
            detail="Your account is not active."
        )

    new_access_token = create_token(user.id)

    return {
        "access_token": new_access_token,
        "token_type": "bearer"
    }


# REVIEW HOTEL STAFF APPLICATION
def review_staff_application_controller(
    application_id: int,
    decision: str,
    reviewer: User,
    db: Session
):

    applicant = review_staff_application(
        application_id=application_id,
        decision=decision,
        reviewer=reviewer,
        db=db
    )

    return {
        "message": (
            "Application approved successfully."
            if decision == "approve"
            else "Application rejected successfully."
        ),
        "user": {
            "id": applicant.id,
            "full_name": applicant.full_name,
            "email": applicant.email,
            "requested_role": applicant.requested_role,
            "account_status": applicant.account_status
        }
    }


# FORGOT PASSWORD
def forgotPasswordController(data: ForgotPasswordRequest, db: Session):

    genericResponse = {
        "message": "If an account exists with this email, a password reset OTP has been sent."
    }

    user = db.query(User).filter(User.email == data.email).first()

    if not user:
        return genericResponse

    # Invalidate previous unused OTPs
    previous_opts = db.query(ResetPassword).filter(
        ResetPassword.user_id == user.id,
        ResetPassword.used == False
    ).all()

    for previous in previous_opts:
        previous.used = True

    otp = generateOPT()

    reset_record = ResetPassword(
        user_id=user.id,
        hashed_opt=hashedOPT(otp),
        expires_at=datetime.now(timezone.utc).replace(tzinfo=None)
        + timedelta(minutes=5),
        used=False,
        attempts=0
    )

    db.add(reset_record)

    try:
        db.flush()

        email_body = (
            f"Hello {user.full_name},\n\n"
            f"Your TravelMate password reset OTP is: {otp}\n\n"
            "This OTP is valid for 5 minutes.\n"
            "Do not share it with anyone.\n\n"
            "If you did not request a password reset, "
            "please ignore this email.\n\n"
            "Regards,\nTravelMate Team"
        )

        send_email(
            to_email=user.email,
            subject="TravelMate Password Reset OTP",
            body=email_body
        )

        db.commit()

    except Exception:
        db.rollback()
        raise HTTPException(
            status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
            detail="Unable to send the password reset email. Please try again later."
        )

    return genericResponse


# VERIFY PASSWORD RESET OTP
def verify_reset_opt_controller(
    data: VerifyResetOTPRequest,
    db: Session
):

    user = db.query(User).filter(User.email == data.email).first()

    if not user:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="Invalid or expired OTP."
        )

    RESET_RECORD = db.query(ResetPassword).filter(
        ResetPassword.user_id == user.id,
        ResetPassword.used == False
    ).order_by(ResetPassword.id.desc()).first()

    if not RESET_RECORD:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="Invalid or expired OTP."
        )

    now = datetime.now(timezone.utc).replace(tzinfo=None)

    if RESET_RECORD.expires_at <= now or RESET_RECORD.attempts >= 5:
        RESET_RECORD.used = True
        db.commit()

        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="Invalid or expired OTP."
        )

    # FIXED: Schema field is opt, not otp.
    if not verifyOPT(data.opt, RESET_RECORD.hashed_opt):

        RESET_RECORD.attempts += 1

        if RESET_RECORD.attempts >= 5:
            RESET_RECORD.used = True

        db.commit()

        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="Invalid or expired OTP."
        )

    return {
        "message": "OTP verified successfully. You can now reset your password."
    }


# RESET PASSWORD
def ResetPassword_Controller(
    data: ResetPasswordRequest,
    db: Session
):

    user = db.query(User).filter(User.email == data.email).first()

    if not user:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="Invalid or expired OTP."
        )

    reset_record = db.query(ResetPassword).filter(
        ResetPassword.user_id == user.id,
        ResetPassword.used == False
    ).order_by(ResetPassword.id.desc()).first()

    if not reset_record:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="Invalid or expired OTP."
        )

    now = datetime.now(timezone.utc).replace(tzinfo=None)

    if reset_record.expires_at <= now or reset_record.attempts >= 5:
        reset_record.used = True
        db.commit()

        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="Invalid or expired OTP."
        )

    # FIXED: Schema field is opt, not otp.
    if not verifyOPT(data.opt, reset_record.hashed_opt):

        reset_record.attempts += 1

        if reset_record.attempts >= 5:
            reset_record.used = True

        db.commit()

        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="Invalid or expired OTP."
        )

    # UPDATE THE PASSWORD
    user.password_hash = hash_password(data.new_password)

    # Mark all outstanding reset OTPs for this user as used.
    OutstandingOTPS = db.query(ResetPassword).filter(
        ResetPassword.user_id == user.id,
        ResetPassword.used == False
    ).all()

    for record in OutstandingOTPS:
        record.used = True

    db.commit()

    return {
        "message": "Your password has been reset successfully. Please log in with your new password."
    }
