
# Import main first to register all SQLAlchemy models
import app.main

from sqlalchemy.orm import Session
from app.database import SessionLocal
from app.models.user import User
from app.security import hash_password, verifypassword

db: Session = SessionLocal()

try:
    receptionist = db.query(User).filter(
        User.id == 13
    ).first()

    if receptionist is None:
        print("Receptionist not found.")

    else:
        new_password = "TravelMate@2026"

        receptionist.password_hash = hash_password(new_password)
        receptionist.failed_login_attempts = 0
        receptionist.locked_until = None

        db.commit()
        db.refresh(receptionist)

        print("Password reset successfully.")

        print(
            "Password verification:",
            verifypassword(
                new_password,
                receptionist.password_hash
            )
        )

finally:
    db.close()
