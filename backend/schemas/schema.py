from datetime import datetime
from pydantic import BaseModel, EmailStr, Field, model_validator

#Data received when a user register
class Register(BaseModel):
    full_name: str = Field(min_length=2, max_length=100)
    email: EmailStr
    password: str = Field(min_length =8)
    confirm_password: str

    @model_validator(mode="after")
    def check_password(self):
        if self.password !=self.confirm_password:
            raise ValueError("Password do not match")
        return self

    #Data received when a user logs in
    class Login(BaseModel):
        email:EmailStr
        password:str
    #Data returned about a user
    class Response(BaseModel):
        id: int
        full_name:str
        email:EmailStr
        role: str
        created_at: datetime

        class Config:
            from_attributes=True