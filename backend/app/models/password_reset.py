from sqlalchemy import Column, Integer, String, DateTime,Boolean, ForeignKey
from sqlalchemy.sql import func
from sqlalchemy.orm import relationship

from ..database import Base

class ResetPassword(Base):
    __tablename__="password_reset_tokens"
    id = Column(Integer, primary_key=True,index=True)
    user_id = Column(Integer, ForeignKey("users.id", ondelete="CASCADE"),
                     nullable=False,
                     index=True)
    hashed_opt = Column(String(255), nullable=False)
    expires_at = Column(DateTime, nullable=False)
    used= Column(Boolean, default=False, nullable=False)
    attempts = Column(Integer, default=0, nullable=False)
    created_at = Column(DateTime, server_default=func.now())
    user = relationship("User")