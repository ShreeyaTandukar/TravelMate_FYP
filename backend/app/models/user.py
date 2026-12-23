from sqlalchemy import Column, Integer, String, DateTime,ForeignKey
from sqlalchemy.sql import func
from sqlalchemy.orm import relationship

from ..database import Base

class User(Base):
    __tablename__ = "users"

    id = Column(Integer, primary_key=True, index=True)
    full_name = Column(String(100), nullable=False)
    email = Column(String(150), unique=True,index=True,nullable=False)
    password_hash = Column(String(255), nullable=False)
    account_status = Column(String(20),default="active", nullable=False)

    role= Column(String(50), default="customer", nullable=False)
    #foreign key connecting users to roles
    role_id = Column(
        Integer, ForeignKey("roles.role_id"), nullable=True
    )
    failed_login_attempts = Column(Integer, default=0, nullable=False)    
    locked_until =Column(DateTime,nullable=True)
    created_at = Column(
        DateTime(timezone=True),
        server_default=func.now()
    )
    #Relationship
    role_details = relationship("Role", back_populates="users")
    trip_preferences = relationship("TripPreference", back_populates="user", cascade = "all, delete-orphan")




