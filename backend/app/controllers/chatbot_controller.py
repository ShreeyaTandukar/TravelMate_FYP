
from sqlalchemy.orm import Session

from ..models.user import User
from ..schemas.chatbot_schema import ChatMessageCreate
from ..services.chatbot_service import (
    send_chat_message,
    get_customer_conversations,
    get_conversation_history
)


# Send a message and receive an AI response
async def chat_with_ai(
    data: ChatMessageCreate,
    db: Session,
    current_user: User
):
    return await send_chat_message(data, db, current_user)


# Get all conversations belonging to the logged-in customer
def get_chat_conversations(
    db: Session,
    current_user: User
):
    return get_customer_conversations(db, current_user)


# Get one conversation with its message history
def get_chat_history(
    conversation_id: int,
    db: Session,
    current_user: User
):
    return get_conversation_history(
        db,
        conversation_id,
        current_user
    )
