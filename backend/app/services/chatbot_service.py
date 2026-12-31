from fastapi import HTTPException
from sqlalchemy.orm import Session
from sqlalchemy import desc, func

from ..models.converstion import Conversation
from ..models.chat_message import ChatMessage
from ..models.trip_preference import TripPreference
from ..models.user import User

from ..schemas.chatbot_schema import(
    ChatMessageResponse,
    ChatResponse,
    ConversationResponse,
    ConversationDetailResponse
)
from .gemini_service import generate_gemini_response

# get the customer's latest trip preferences
def get_latest_trip_preferences(
        db:Session,
        current_user: User
):
    return(
        db.query(TripPreference)
        .filter(TripPreference.user_id == current_user.id)
        .order_by(
            desc(TripPreference.created_at),
            desc(TripPreference.id)
        )
        .first()
    )
# Prepare travel preferences for gemini
def prepare_travel_context(preferences: TripPreference):
    if not preferences:
        return None
    return f"""
Customer's latest saved travel preferences:
Trip type: {preferences.trip_type}
Budget: {preferences.budget}
Duration: {preferences.duration}
Travel companions: {preferences.travel_with}
Preferred season: {preferences.season}
Preferred destination: {preferences.preferred_destination or 'Not specified'}
Start date: {preferences.start_date or 'Not specified'}
Duration in days: {preferences.duration_days or 'Not specified'}
Preferred activities: {preferences.preferred_activities or 'Not specified'}
Travel interests: {preferences.travel_interests or 'Not specified'}

Use these preferences when relevant.
Do not ask the customer to repeat information already provided.
If the customer provides newer preferences in the conversation,
use the newer information instead.
"""
# check conversation ownership
def get_customer_conversation(
        db: Session,
        conversation_id: int,
        current_user: User
):
    conversation = (
        db.query(Conversation)
        .filter(
            Conversation.id == conversation_id,
            Conversation.user_id == current_user.id
        )
        .first()
    )
    if not conversation:
        raise HTTPException(
            status_code=404,
            detail="Conversation not found."
        )
    return conversation
#send a message and generate a gemini response
async def send_chat_message(
        data,
        db:Session,
        current_user:User
):
    message = data.message.strip()
    if not message:
        raise HTTPException(
            status_code=400,
            detail= "Message cannot be empty."
        )
    try:
        #create a new conversation if no ID is proided
        if data.conversation_id is None:
            conversation = Conversation(
                user_id=current_user.id,
                title=message[:60]
            )
            db.add(conversation)
            db.commit()
            db.refresh(conversation)
        else:
            #check that the conversation belongs to this customer
            conversation = get_customer_conversation(
                db,
                data.conversation_id,
                current_user
            )
            #retrieve previous message, excluding the current message
            previous_message = (
                db.query(ChatMessage)
                .filter(
                    ChatMessage.conversation_id == conversation.id
                )
                .order_by(desc(ChatMessage.created_at), desc(ChatMessage.id))
                .limit(20)
                .all()
            )
            #Gemini expects the message in chronological arder.
            conversation_history = [
                {
                    "role": chat.role,
                    "content": chat.content
                }
                for chat in reversed(previous_message)
            ]
            #retrive the customer's latest saved preferences
            latest_preference = get_latest_trip_preferences(
                db,
                current_user
            )
            travel_context = prepare_travel_context(
                latest_preference
            )
            #generate gemini response
            assistant_response = await generate_gemini_response(
                message=message,
                conversation_history=conversation_history,
                travel_context=travel_context
            )
            #save the customer's message
            user_message = ChatMessage(
                conversation_id = conversation.id,
                role="user",
                content= message
            )
            #save Gemini's response
            assistant_message = ChatMessage(
                conversation_id = conversation.id,
                role="assistant",
                content = assistant_response
            )
            db.add_all([
                user_message,
                assistant_message
            ])
            #update conversation activity
            conversation.updated_at = func.now()            
            db.commit()
            db.refresh(user_message)
            db.refresh(assistant_message)
            db.refresh(conversation)

            return ChatResponse(
                conversation_id = conversation.id,
                user_message=ChatMessageResponse.model_validate(
                    user_message
                ),
                assistant_message=ChatMessageResponse.model_validate(
                    assistant_message
                )
            )
    except HTTPException:
        db.rollback()
        raise
    except Exception as e:
        db.rollback()
        print(f"Chatbot service error: {e}")
        raise HTTPException(
            status_code=502,
            detail="TravelMate AI is temporarily unable to respond. Please try again."
        )
# get all conversation for a customer
def get_customer_conversations(
    db: Session,
    current_user: User
):
    conversations = (
    db.query(Conversation)
    .filter(
        Conversation.user_id == current_user.id
    )
    .order_by(
        desc(Conversation.updated_at),
        desc(Conversation.id)
    )
    .all()
    )
    return [
        ConversationResponse.model_validate(conversation)
        for conversation in conversations
    ]
# get one conversation with its message
def get_conversation_history(
    db:Session,
    conversation_id: int,
    current_user: User
):
    conversation = get_customer_conversation(
        db,
        conversation_id,
        current_user
    )
    return ConversationDetailResponse.model_validate(
         conversation
    )