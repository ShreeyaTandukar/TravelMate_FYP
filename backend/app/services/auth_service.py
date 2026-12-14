
from sqlalchemy.orm import Session

from ..models.user import User
from ..schemas.schema import Register, Login, AdminRegisterRequest
from ..security import (
    hash_password,
    verifypassword,
    create_token,
    create_refresh_token,
    verify_token
)
from datetime import datetime, timedelta,timezone

# CUSTOMER REGISTRATION
def register(data: Register, db: Session):

    # Check whether email already exists
    existing_email = db.query(User).filter(
        User.email == data.email
    ).first()

    if existing_email:
        return None

    # Hash the password
    hashed_password = hash_password(data.password)

    # Create new customer
    new_user = User(
        full_name=data.full_name,
        email=data.email,
        password_hash=hashed_password,
        role="customer"
    )

    # Save customer in database
    db.add(new_user)
    db.commit()
    db.refresh(new_user)

    return new_user



# USER LOGIN
def login_user(data: Login, db: Session):

    # Find user using email
    user = db.query(User).filter(
        User.email == data.email
    ).first()

    # Check whether email exists
    if not user:
        return None

    # Get current time (UTC, stored as naive datetime)
    current_time = datetime.now(timezone.utc).replace(tzinfo=None)

    # CHECK ACCOUNT LOCK
    if user.locked_until:

        if user.locked_until > current_time:
            return {
                "error": "account_locked",
                "locked_until": user.locked_until.isoformat()
            }

        else:
            # Lock period has expired
            user.failed_login_attempts = 0
            user.locked_until = None
            db.commit()
            #generate access and refresh tokens
            access_token = create_token(user.id)
            refresh_token = create_refresh_token(user.id)
            return{
                "access_token":access_token,
                "refresh_token": refresh_token,
                "token_type": "bearer",
                "user": {
                    "id": user.id,
                    "full_name": user.full_name,
                    "email": user.email,
                    "role": user.role
                }
            }

    # CHECK PASSWORD
    if not verifypassword(
        data.password,
        user.password_hash
    ):

        # Increase failed attempts
        user.failed_login_attempts += 1

        # Lock after 5 incorrect attempts
        if user.failed_login_attempts >= 5:

            user.locked_until = current_time + timedelta(minutes=15)

            db.commit()

            return {
                "error": "account_locked",
                "locked_until": user.locked_until.isoformat()
            }

        db.commit()

        return None

    # CHECK ACCOUNT APPROVAL STATUS
    if user.account_status == "pending":
        return {"error": "pending_approval"}

    if user.account_status == "rejected":
        return {"error": "registration_rejected"}

    # SUCCESSFUL LOGIN: Reset failed attempts
    user.failed_login_attempts = 0
    user.locked_until = None

    db.commit()

    # Generate JWT token
    access_token = create_token(user.id)

    return {
        "access_token": access_token,
        "token_type": "bearer"
    }



# ADMIN REGISTRATION REQUEST
def request_admin_registration(
    data: AdminRegisterRequest,
    db: Session
):

    # Check whether email already exists
    existing_user = db.query(User).filter(
        User.email == data.email
    ).first()

    if existing_user:
        return None

    # Hash the password
    hashed_password = hash_password(data.password)

    # Create admin registration request
    new_user = User(
        full_name=data.full_name,
        email=data.email,
        password_hash=hashed_password,
        role=data.requested_role,
        account_status="pending"
    )

    db.add(new_user)
    db.commit()
    db.refresh(new_user)

    return new_user
