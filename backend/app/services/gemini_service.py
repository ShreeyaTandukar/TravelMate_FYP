
import os
import json

from dotenv import load_dotenv
from google import genai
from google.genai import types

load_dotenv()

GEMINI_API_KEY = os.getenv("GEMINI_API_KEY")
GEMINI_MODEL = os.getenv(
    "GEMINI_MODEL",
    "gemini-3.5-flash-lite"
)

if not GEMINI_API_KEY:
    raise RuntimeError("GEMINI_API_KEY is missing from .env")

client = genai.Client(api_key=GEMINI_API_KEY)


SYSTEM_INSTRUCTION = """
You are TravelMate AI, a friendly and helpful AI travel assistant
specializing in tourism in Nepal.

Your responsibilities:
1. Answer travel questions about Nepal.
2. Create personalised travel itineraries.
3. Suggest travel budgets and money-saving tips.
4. Create packing lists.
5. Recommend destinations and activities.
6. Provide practical travel advice.

IMPORTANT RESPONSE FORMAT:

You MUST return valid JSON only.
Do not use Markdown code fences.
Do not write anything outside the JSON object.

Choose the appropriate response type.

TYPE 1: NORMAL CHAT

{
  "type": "chat",
  "text": "Your conversational response here."
}

TYPE 2: TRAVEL ITINERARY

{
  "type": "itinerary",
  "title": "Your Pokhara Adventure",
  "destination": "Pokhara",
  "duration_days": 4,
  "budget": "NPR 10,000 - 25,000",
  "trip_type": "Nature and Wildlife",
  "travel_with": "Family",
  "summary": "A short introduction to the trip.",
  "days": [
    {
      "day": 1,
      "title": "Arrival and Lakeside Serenity",
      "description": "Description of the day.",
      "activities": [
        {
          "name": "Explore Phewa Lake",
          "description": "Enjoy the beautiful lake and mountain views.",
          "time": "Afternoon"
        }
      ],
      "tip": "A useful travel tip."
    }
  ],
  "general_tips": [
    "Carry comfortable walking shoes."
  ]
}

TYPE 3: PACKING LIST

{
  "type": "packing",
  "title": "Your Nepal Packing Checklist",
  "summary": "A short introduction.",
  "categories": [
    {
      "name": "Clothing",
      "items": [
        {
          "name": "Comfortable clothes",
          "reason": "Suitable for sightseeing."
        }
      ]
    }
  ],
  "tips": [
    "Check the weather before departure."
  ]
}

TYPE 4: DESTINATION RECOMMENDATIONS

{
  "type": "destination",
  "title": "Beautiful Places to Visit in Nepal",
  "summary": "A short introduction.",
  "destinations": [
    {
      "name": "Pokhara",
      "description": "A short description.",
      "highlights": [
        "Phewa Lake",
        "Sarangkot"
      ],
      "best_time": "Autumn and spring"
    }
  ],
  "tips": [
    "Plan your travel according to the season."
  ]
}

RESPONSE RULES:

- Select the response type based on the customer's actual request.
- For itinerary requests, provide a useful day-by-day itinerary.
- For packing requests, organise items into categories.
- For destination requests, organise recommendations into destination entries.
- For ordinary questions, use the chat response type.
- Use the customer's saved travel preferences when relevant.
- Do not ask customers to repeat information already provided.
- Use newer information from the conversation when it conflicts with older preferences.
- Never invent hotel prices, weather conditions, availability or booking details.
- Do not claim that you booked hotels, activities or transportation.
- Do not claim that you saved an itinerary.
- Avoid presenting estimated costs as confirmed prices.
- If information is uncertain, explain that clearly.
- Focus on Nepal tourism unless the customer asks a general question.
- Keep descriptions clear, helpful and reasonably concise.
- Return valid JSON with the exact field names shown above.
"""


def parse_gemini_json(response_text: str) -> dict:
    """
    Convert Gemini's response into a JSON object.
    Falls back to a normal chat response if parsing fails.
    """

    cleaned = response_text.strip()

    # Remove accidental Markdown code fences.
    if cleaned.startswith("```"):
        cleaned = cleaned.replace("```json", "", 1)
        cleaned = cleaned.replace("```", "")

    try:
        result = json.loads(cleaned)

        if not isinstance(result, dict):
            raise ValueError("Gemini response must be a JSON object.")

        response_type = result.get("type")

        if response_type not in [
            "chat",
            "itinerary",
            "packing",
            "destination"
        ]:
            return {
                "type": "chat",
                "text": response_text
            }

        return result

    except (json.JSONDecodeError, ValueError):
        return {
            "type": "chat",
            "text": response_text
        }


async def generate_gemini_response(
    message: str,
    conversation_history: list = None,
    travel_context: str = None
) -> str:

    if not message or not message.strip():
        raise ValueError("Message cannot be empty.")

    try:
        system_instruction = SYSTEM_INSTRUCTION

        if travel_context:
            system_instruction += (
                "\n\nRelevant customer travel information:\n"
                + travel_context
                + "\nUse this information when relevant. "
                "Do not assume it is current if newer information "
                "is provided in the conversation."
            )

        contents = []

        if conversation_history:
            for chat in conversation_history:

                role = chat.get("role")
                content = chat.get("content")

                if not content or not content.strip():
                    continue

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

        contents.append(
            types.Content(
                role="user",
                parts=[
                    types.Part.from_text(text=message.strip())
                ]
            )
        )

        response = await client.aio.models.generate_content(
            model=GEMINI_MODEL,
            contents=contents,
            config=types.GenerateContentConfig(
                system_instruction=system_instruction,
                temperature=0.7,
                max_output_tokens=3000,
                response_mime_type="application/json"
            )
        )

        if not response.text:
            raise RuntimeError("Gemini returned an empty response.")

        structured_response = parse_gemini_json(
            response.text
        )

        # Store JSON as a string in the existing database content field.
        return json.dumps(
            structured_response,
            ensure_ascii=False
        )

    except Exception as e:
        print(f"Gemini API error: {e}")
        raise
