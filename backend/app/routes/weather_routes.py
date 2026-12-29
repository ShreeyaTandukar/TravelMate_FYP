from fastapi import APIRouter, Depends
from sqlalchemy.orm import Session

from ..database import get_db
from ..services.weather_service import get_destination_weather

router = APIRouter(prefix='/weather', tags=["Weather"])

@router.get("/destinations/{destination_id}")
async def get_weather_for_destination(
    destination_id: int,
    db: Session = Depends(get_db)
):
    return await get_destination_weather(
        db=db,
        destination_id = destination_id
    )
