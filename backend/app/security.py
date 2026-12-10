import os
import jwt
from datetime import datetime, timedelta,timezone
from dotenv import load_dotenv
from pwdlib import PasswordHash

load_dotenv()

password_hash = PasswordHash.recommended()
SECRET_KEY = os.getenv("SECRET_KEY")
ALGORITHM = os.getenv("ALGORITHM", "HS256")

token_expire = int (os.getenv("ACCESS_TOKEN_EXPIRE_MINUTES",60))

#Hash password
def hash_password(password:str):
    return password_hash.hash(password)

#verify password
def verifypassword(password:str, hashed_password:str):
    return password_hash.verify(password, hashed_password)

#Generate JWT token
def create_token(user_id: int):
    expired = datetime.now(timezone.utc) + timedelta(
        minutes = token_expire
    )
    PAYLOAD = {
        "sub":str(user_id),
        "exp": expired
    }
    return jwt.encode(PAYLOAD,SECRET_KEY,algorithm=ALGORITHM)