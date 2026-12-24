import jwt
from datetime import datetime, timedelta, timezone
from app.security import SECRET_KEY, ALGORITHM

payload = {
    "sub": "10",
    "exp": datetime.now(timezone.utc) - timedelta(minutes=5),
    "type": "refresh"
}

token = jwt.encode(payload, SECRET_KEY, algorithm=ALGORITHM)

print(token)