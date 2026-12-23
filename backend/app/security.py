import os
import jwt
from datetime import datetime, timedelta,timezone
from dotenv import load_dotenv
from pwdlib import PasswordHash

load_dotenv()

password_hash = PasswordHash.recommended()
SECRET_KEY = os.getenv("SECRET_KEY")
ALGORITHM = os.getenv("ALGORITHM", "HS256")
ACCESS_TOKEN_EXPIRE_MINS = int(os.getenv("ACCESS_TOKEN_EXPIRE_MINS", 15))
REFRESH_TOKEN_EXPIRE_DAYS =int(os.getenv("REFRESH_TOKEN_EXPIRE_DAYS",30))


#Hash password
def hash_password(password:str):
    return password_hash.hash(password)

#verify password
def verifypassword(password:str, hashed_password:str):
    return password_hash.verify(password, hashed_password)

#Generate JWT token
def create_token(user_id: int):
    expired = datetime.now(timezone.utc) + timedelta(
        minutes = ACCESS_TOKEN_EXPIRE_MINS
    )
    PAYLOAD = {
        "sub":str(user_id),
        "exp": expired,
        "type": "access"
    }
    return jwt.encode(PAYLOAD,SECRET_KEY,algorithm=ALGORITHM)

#Generate refresh token
def create_refresh_token(user_id: int):
    expired = datetime.now(timezone.utc) + timedelta(days=REFRESH_TOKEN_EXPIRE_DAYS)
    payload = {
        "sub": str(user_id),
        "exp": expired,
        "type":"refresh"
    }
    return jwt.encode(
        payload,
        SECRET_KEY,
        algorithm=ALGORITHM
    )
#Verify and decode token
def verify_token(token:str,expected_type: str):
    try:
        payload = jwt.decode(
            token,
            SECRET_KEY,
            algorithms= [ALGORITHM]
        )
        if payload.get("type") != expected_type:
            return None
        return payload
    except jwt.InvalidTokenError:
        return None
def create_pending_token(user_id):
    expired = datetime.now(timezone.utc) + timedelta(minutes=ACCESS_TOKEN_EXPIRE_MINS)
    payload = {
        "sub": str(user_id),
        "exp": expired,
        "type":"pending"
    }
    return jwt.encode(payload, SECRET_KEY,algorithm=ALGORITHM)