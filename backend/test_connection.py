from app.database import engine

try:
    with engine.connect() as connection:
        print("TravelMate database connected successfully!")
except Exception as e:
    print("Database connection failed:", e)