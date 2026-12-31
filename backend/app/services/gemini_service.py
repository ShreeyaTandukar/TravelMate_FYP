
import os
from dotenv import load_dotenv
from google import genai
from google.genai import types

load_dotenv()

GEMINI_API_KEY = os.getenv("GEMINI_API_KEY")
GEMINI_MODEL = os.getenv("GEMINI_MODEL", "gemini-3.5-flash-lite")

if not GEMINI_API_KEY:
    raise RuntimeError("GEMINI_API_KEY is missing from .env")

client = genai.Client(api_key=GEMINI_API_KEY)


# TravelMate AI system instructions
SYSTEM_INSTRUCTION = """
You are TravelMate AI, a friendly and helpful AI travel assistant
specializing in tourism in Nepal.

Your responsibilities include:
1. Answering questions about destinations in Nepal.
2. Helping customers plan their trips and itineraries.
3. Providing travel budget estimates and money-saving suggestions.
4. Helping customers prepare packing lists.
5. Providing weather-aware travel suggestions when weather information
   is supplied to you.
6. Providing useful travel advice and recommendations.

Important rules:
- Be friendly, clear, accurate and conversational.
- Understand the context of previous messages.
- Do not ask customers to repeat information they have already provided.
- Do not invent hotel prices, weather conditions, availability or booking details.
- Do not claim that you have booked hotels, activities or transportation.
- Do not claim that you have saved an itinerary unless the backend confirms it.
- If information is unavailable or uncertain, explain that clearly.
- Focus on Nepal tourism unless the customer asks a general question.
"""


# Send a message to Gemini with conversation history
async def generate_gemini_response(
    message: str,
    conversation_history: list = None,
    travel_context: str = None
) -> str:

    if not message or not message.strip():
        raise ValueError("Message cannot be empty.")

    try:
        # Prepare system instructions
        system_instruction = SYSTEM_INSTRUCTION

        if travel_context:
            system_instruction += (
                "\n\nRelevant customer travel information:\n"
                + travel_context
                + "\nUse this information when relevant. "
                "Do not assume it is still current if newer information "
                "is provided in the conversation."
            )

        # Prepare conversation history
        contents = []

        if conversation_history:
            for chat in conversation_history:

                role = chat.get("role")
                content = chat.get("content")

                if not content or not content.strip():
                    continue

                # Gemini uses "model" instead of "assistant"
                if role == "assistant":
                    role = "model"

                if role not in ["user", "model"]:
                    continue

                contents.append(
                    types.Content(
                        role=role,
                        parts=[
                            types.Part.from_text(text=content)
                        ]
                    )
                )

        # Add the latest customer message
        contents.append(
            types.Content(
                role="user",
                parts=[
                    types.Part.from_text(text=message.strip())
                ]
            )
        )

        # Generate response
        response = await client.aio.models.generate_content(
            model=GEMINI_MODEL,
            contents=contents,
            config=types.GenerateContentConfig(
                system_instruction=system_instruction,
                temperature=0.7,
                max_output_tokens=1500
            )
        )

        if not response.text:
            raise RuntimeError("Gemini returned an empty response.")

        return response.text.strip()

    except Exception as e:
        print(f"Gemini API error: {e}")
        raise
