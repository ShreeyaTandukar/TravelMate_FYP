
from fastapi import Depends, HTTPException, status
from fastapi.security import HTTPBearer, HTTPAuthorizationCredentials
from sqlalchemy.orm import Session

from .database import get_db
from .security import verify_token
from .models.user import User


# Extract the Bearer token
bearer_schema = HTTPBearer()


# AUTHENTICATION: Get the currently logged-in user
def get_current_user(
    credentials: HTTPAuthorizationCredentials = Depends(bearer_schema),
    db: Session = Depends(get_db)
):

    token = credentials.credentials

    # Verify access token
    payload = verify_token(token, "access")

    if payload is None:
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Invalid or expired access token"
        )

    # Get user ID from token
    user_id = payload.get("sub")

    if not user_id:
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Invalid token payload"
        )

    try:
        user_id = int(user_id)
    except (ValueError, TypeError):
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Invalid user ID in token"
        )

    # Find user in database
    user = db.query(User).filter(
        User.id == user_id
    ).first()

    if user is None:
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="User not found"
        )

    # Check account status
    if user.account_status != "active":
        raise HTTPException(
            status_code=status.HTTP_403_FORBIDDEN,
            detail="Your account is not active"
        )

    return user


# AUTHORISATION: Reusable role checker
def require_roles(*allowed_roles: str):

    def role_checker(
        current_user: User = Depends(get_current_user)
    ):

        if current_user.role not in allowed_roles:
            raise HTTPException(
                status_code=status.HTTP_403_FORBIDDEN,
                detail="You do not have permission to access this resource"
            )

        return current_user

    return role_checker


# OVERALL ADMIN ONLY
def get_current_admin(
    current_user: User = Depends(
        require_roles("overall_admin")
    )
):
    return current_user


# HOTEL ADMIN ONLY
def get_current_hotel_admin(
    current_user: User = Depends(
        require_roles("hotel_admin")
    )
):
    return current_user


# HOTEL RECEPTIONIST ONLY
def get_current_receptionist(
    current_user: User = Depends(
        require_roles("hotel_receptionist")
    )
):
    return current_user


# CUSTOMER ONLY
def get_current_customer(
    current_user: User = Depends(
        require_roles("customer")
    )
):
    return current_user
