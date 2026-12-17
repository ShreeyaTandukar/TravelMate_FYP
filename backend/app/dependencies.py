from fastapi import Depends, HTTPException
from fastapi.security import HTTPBearer, HTTPAuthorizationCredentials
from sqlalchemy.orm import Session

from .database import get_db
from .security import verify_token
from .models.user import User

#Extract the Bearer token from the request
bearer_schema = HTTPBearer()

def get_current_user(
        credentials: HTTPAuthorizationCredentials = Depends(bearer_schema),
        db: Session = Depends(get_db)
):
    #verify the access token
    token = credentials.credentials
    payload = verify_token(token,"access")

    if payload is None:
        raise HTTPException(
            status_code=401,
            detail="Invalid or expired access token"
        )
    #get user id from token
    user_id = payload.get("sub")

    if not user_id: 
        raise HTTPException(
            status_code=401,
            detail="Invalid token payload"
        )
    #find user in database
    try:
        user_id = int(user_id)
    except (ValueError,TypeError):
        raise HTTPException(
            status_code=401,
            detail="Invalid user ID in token"
        )
    user = db.query(User).filter(User.id == user_id).first()

    if user is None:
        raise HTTPException(
            status_code=401,
            detail="User not found"
        )
    if user.account_status != "active":
        raise HTTPException(
            status_code=403,
            detail="Your account is not active"
        )
    return user
# checking whether the current user is overall admin??
def get_current_admin(
        current_user: User = Depends(get_current_user)
):
    if current_user.role != "overall_admin":
        raise HTTPException(
            status_code=403,
            detail="Only Overall Admin can manage destinations"
        )
    return current_user