from fastapi import APIRouter, Depends
from sqlalchemy.orm import Session

from ..database import get_db
from ..dependencies import get_current_customer
from ..models.user import User
from ..schemas.chatbot_schema import (
    ChatMessageCreate,
    ChatResponse,
    ConversationResponse,
    ConversationDetailResponse
)
from ..controllers.chatbot_controller import(
    chat_with_ai, get_chat_conversations, get_chat_history
)
router = APIRouter(prefix="/chatbot", tags=["AI Chatbot"])
#send a message to TraelMate AI
@router.post("/chat", response_model=ChatResponse)
async def send_message(
    data: ChatMessageCreate,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_customer)
):
    return await chat_with_ai(data,db,current_user)

#get all conversation of the logged-in customer
@router.get("/conversations", response_model=list[ConversationResponse])
def get_conversations(
    db: Session = Depends(get_db),
    current_user: User= Depends(get_current_customer)
): return get_chat_conversations(db, current_user)
#get message from a particular conversation
@router.get(
    "/coversations/{conversation_id}",
    response_model=ConversationDetailResponse
)
def get_conversation(
    conversation_id: int,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_customer)
):
    return get_chat_history(
        conversation_id,
        db,
        current_user
    )