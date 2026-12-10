from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware

from .database import Base, engine
from . import models
from .routes.auth_routes import router as auth_router

#Create database tables
Base.metadata.create_all(bind=engine)
app = FastAPI(
    title = "TravelMate API",
    description="TravelMate AI Nepal Backend",
    version= "1.0.0"
)

#flutter development connection
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials = False,
    allow_methods=["*"],
    allow_headers=["*"],
)

#Register authetication routes
app.include_router(auth_router)

@app.get("/")
def home():
    return{
        "message": "Welcome to TravelMate API!"
    }