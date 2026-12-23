
from sqlalchemy.orm import Session
from fastapi import HTTPException, status

from ..models.user import User
from ..models.role import Role
from ..schemas.schema import Register, Login, AdminRegisterRequest

from ..security import (
    hash_password,
    verifypassword,
    create_token,
    create_refresh_token
)

from datetime import datetime, timedelta, timezone


# HELPER: Find a role using its name
def get_role_by_name(role_name: str, db: Session):

    role = db.query(Role).filter(
        Role.role_name == role_name
    ).first()

    if not role:
        raise HTTPException(
            status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
            detail=f"Role '{role_name}' is not configured."
        )

    return role


# CUSTOMER REGISTRATION
def register(data: Register, db: Session):

    # Check whether email already exists
    existing_email = db.query(User).filter(
        User.email == data.email
    ).first()

    if existing_email:
        return None

    # Find customer role
    customer_role = get_role_by_name("customer", db)

    # Hash password
    hashed_password = hash_password(data.password)

    # Create customer with role relationship
    new_user = User(
        full_name=data.full_name,
        email=data.email,
        password_hash=hashed_password,
        role="customer",
        role_id=customer_role.role_id
    )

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

    if not user:
        return None

    # Get current time
    current_time = datetime.now(
        timezone.utc
    ).replace(tzinfo=None)

    # CHECK ACCOUNT LOCK
    if user.locked_until:

        if user.locked_until > current_time:
            return {
                "error": "account_locked",
                "locked_until": user.locked_until.isoformat()
            }

        else:
            user.failed_login_attempts = 0
            user.locked_until = None
            db.commit()

    # CHECK PASSWORD
    if not verifypassword(
        data.password,
        user.password_hash
    ):

        user.failed_login_attempts += 1

        # Lock after 5 incorrect attempts
        if user.failed_login_attempts >= 5:

            user.locked_until = (
                current_time + timedelta(minutes=15)
            )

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

    # SUCCESSFUL LOGIN
    user.failed_login_attempts = 0
    user.locked_until = None

    db.commit()

    # Generate tokens
    access_token = create_token(user.id)
    refresh_token = create_refresh_token(user.id)

    return {
        "access_token": access_token,
        "refresh_token": refresh_token,
        "token_type": "bearer",
        "user": {
            "id": user.id,
            "full_name": user.full_name,
            "email": user.email,
            "role": user.role,
            "role_id": user.role_id
        }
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

    # Only allow requests for roles that require approval.
    # Overall admin accounts must be created through a
    # controlled administrative process.
    requested_role = data.requested_role.strip().lower()

    if requested_role not in [
        "hotel_admin",
        "hotel_receptionist"
    ]:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="This role cannot be requested through registration."
        )

    # Find requested role
    role_details = get_role_by_name(
        requested_role,
        db
    )

    # Hash password
    hashed_password = hash_password(data.password)

    # Create pending registration
    new_user = User(
        full_name=data.full_name,
        email=data.email,
        password_hash=hashed_password,
        role=requested_role,
        role_id=role_details.role_id,
        account_status="pending"
    )

    db.add(new_user)
    db.commit()
    db.refresh(new_user)

    return new_user
