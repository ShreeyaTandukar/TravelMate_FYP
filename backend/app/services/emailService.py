import os
import smtplib
from email.message import EmailMessage

def send_email(to_email: str,subject:str, body:str):
    message = EmailMessage()
    message["Subject"] = subject
    message["From"] = ( f'{os.getenv("MAIL_FORM_NAME")}'
                       f'<{os.getenv("MAIL_FROM")}>'
                      )
    message["To"] = to_email
    message.set_content(body)
    host = os.getenv("MAIL_HOST")
    port = int(os.getenv("MAIL_PORT", 587))
    username = os.getenv("MAIL_USERNAME")
    password= os.getenv("MAIL_PASSWORD")
    with smtplib.SMTP(host,port) as server:
        server.ehlo()
        server.starttls()
        server.ehlo()

        server.login(username,password)
        server.send_message(message)
    