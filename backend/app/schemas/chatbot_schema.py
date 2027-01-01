from datetime import datetime
from typing import List, Literal, Optional

from pydantic import BaseModel, Field, ConfigDict

#Request: create a new conversation
class ConversationCreate(BaseModel):
    title: Optional[str] = Field(
        default="New conversation",
        max_length=200
    )
#Request: Send a message
class ChatMessageCreate(BaseModel):
    conversation_id: Optional[int] = None
    message: str = Field(
        ...,
        min_length=1,
        max_length=5000
    )

#Response: Individual chat message
class ChatMessageResponse(BaseModel):
    id: int
    conversation_id: int
    role: Literal["user","assistant"]
    content: str
    created_at: datetime
    model_config = ConfigDict(from_attributes=True)
#Response: Conversation details
class ConversationResponse(BaseModel):
    id: int
    user_id: int
    title: str
    created_at: datetime
    updated_at: datetime
    model_config = ConfigDict(from_attributes=True)

#Response: Conversation with messages
class ConversationDetailResponse(ConversationResponse):
    messages: List[ChatMessageResponse] = Field(
        default_factory=list
    )
#Response: Chatbot reply
class ChatResponse(BaseModel):
    conversation_id: int
    user_message: ChatMessageResponse
    assistant_message: ChatMessageResponse