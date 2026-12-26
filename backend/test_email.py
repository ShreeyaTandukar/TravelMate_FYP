
from dotenv import load_dotenv
from app.services.emailService import send_email

load_dotenv()

send_email(
    to_email="tandukar.shreeya56@gmail.com",
    subject="TravelMate Email Test",
    body="Hello! TravelMate email service is working successfully."
)

print("Email sent successfully!")
