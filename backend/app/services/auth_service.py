
from sqlalchemy.orm import Session

from ..models.user import User
from ..schemas.schema import Register, Login, AdminRegisterRequest
from ..security import (
    hash_password,
    verifypassword,
    create_token
)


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

    # Check email and password
    if not user or not verifypassword(
        data.password,
        user.password_hash
    ):
        return None

    # Check account approval status if the model has this field
    if hasattr(user, "account_status"):
        if user.account_status == "pending":
            return {"error": "pending_approval"}

        if user.account_status == "rejected":
            return {"error": "registration_rejected"}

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
