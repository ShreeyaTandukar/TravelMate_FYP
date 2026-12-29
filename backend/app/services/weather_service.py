import os
from datetime import datetime, timedelta

import httpx
from fastapi import HTTPException
from sqlalchemy.orm import Session

from ..models.destination import Destination
from ..models.weather_cache import WeatherCache

WEATHER_API_BASE_URL= os.getenv(
    "WEATHER_API_BASE_URL",
    "https://api.weatherapi.com/v1"
)
CAHE_DURATION_HOURS = 24

async def get_destination_weather(
    db: Session,
    destination_id: int
):
    #finding destination
    destination = db.query(Destination).filter(
        Destination.id == destination_id,
        Destination.is_active == True
    ).first()
    if not destination:
        raise HTTPException(
            status_code = 404,
            detail="Destination not found or inactive."
        )
    #check existing weather cache
    cached_weather = db.query(WeatherCache).filter(
        WeatherCache.destination_id == destination_id
    ).first()

    current_time = datetime.utcnow()
    if cached_weather and cached_weather.expires_at > current_time:
        return{
            "destination_id": destination.id,
            "destination_name": destination.name,
            "weather": cached_weather.weather_data,
            "cached": True,
            "fetched_at": cached_weather.fetched_at,
            "expires_at": cached_weather.expires_at
        }
    WEATHER_API_KEY = os.getenv("WEATHER_API_KEY")
    #checking api key
    if not WEATHER_API_KEY:
        if cached_weather:
            return {
                "destination_id": destination.id,
                "destination_name":destination.name,
                "weather": cached_weather.weather_data,
                "cached": True,
                "stale": True,
                "fetched_at": cached_weather.fetched_at,
                "expires_at": cached_weather.expires_at
            }
        raise HTTPException(
            status_code=500,
            detail="WeatherAPI key is not configured."
        )
    #fetching weather from WeatherAPI
    try:
        async with httpx.AsyncClient(timeout=15.0) as client:
            response = await client.get(
                f"{WEATHER_API_BASE_URL}/forecast.json",
                params= {
                    "key": WEATHER_API_KEY,
                    "q": f"{destination.location},Nepal",
                    "days":3,
                    "aqi":"no",
                    "alerts":"no"
                }
            )
            weather_data = response.json()
            if response.status_code !=200:
                error_message = weather_data.get(
                    "error",{}
                ).get(
                    "message","Unable to retrive weather information."
                )
                raise HTTPException(
                    status_code = 502,
                    detail = error_message
                )
    except HTTPException:
        raise
    except(httpx.HTTPError,ValueError):
        if cached_weather:
            return{
                "destination_id": destination.id,
                "destination_name": destination.name,
                "weather": cached_weather.weather_data,
                "cached": True,
                "stale": True,
                "fetched_at": cached_weather.fetched_at,
                "expires_at": cached_weather.expires_at
            }
        raise HTTPException(
            status_code=503,
            detail="Weather service is temporarily unavailable."
        )
    #calculate cache expiry
    fetched_time = datetime.utcnow()
    expiry_time = fetched_time + timedelta(
        hours=CAHE_DURATION_HOURS
    )
    #Save or update weather cache
    if cached_weather:
        cached_weather.weather_data = weather_data
        cached_weather.fetched_at = fetched_time
        cached_weather.expires_at = expiry_time
    else:
        cached_weather = WeatherCache(
            destination_id = destination_id,
            weather_data = weather_data,
            fetched_at = fetched_time,
            expires_at = expiry_time
        )
        db.add(cached_weather)
    try:
        db.commit()
        db.refresh(cached_weather)
    except Exception:
        db.rollback()
        raise HTTPException(
            status_code=500,
            detail="Unable to save weather information."
        )
    #return weather infromation
    return {
        "destination_id": destination.id,
        "destination_name": destination.name,
        "weather": cached_weather.weather_data,
        "cached": False,
        "fetched_at": cached_weather.fetched_at,
        "expires_at": cached_weather.expires_at
    }