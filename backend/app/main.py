
from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware

from .database import Base, engine
from . import models

from .routes.auth_routes import router as auth_router
from .routes.trip_preference_route import router as trip_preference_router
from .routes.itinerary import router as itinerary_router
from .routes import destination_routes
from .routes.booking_routes import router as booking_router
from dotenv import load_dotenv
from .routes.weather_routes import router as weather_router
from .routes.chatbot_routes import router as chatbot_routes
load_dotenv()

# Create database tables
Base.metadata.create_all(bind=engine)

app = FastAPI(
    title="TravelMate API",
    description="TravelMate AI Nepal Backend",
    version="1.0.0"
)


# Flutter development connection
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=False,
    allow_methods=["*"],
    allow_headers=["*"],
)


# Register API routes
app.include_router(auth_router)
app.include_router(trip_preference_router)
app.include_router(itinerary_router)
app.include_router(destination_routes.router)
app.include_router(booking_router)
app.include_router(weather_router)
app.include_router(chatbot_routes)


@app.get("/")
def home():
    return {
        "message": "Welcome to TravelMate API!"
    }
