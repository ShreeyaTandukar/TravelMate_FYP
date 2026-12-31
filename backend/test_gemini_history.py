
import asyncio

from app.services.gemini_service import generate_gemini_response


async def test_conversation_history():

    history = [
        {
            "role": "user",
            "content": "I want to visit Pokhara."
        },
        {
            "role": "assistant",
            "content": "That sounds wonderful! How many days?"
        }
    ]

    response = await generate_gemini_response(
        message="Five days.",
        conversation_history=history
    )

    print("\nTravelMate AI Response:")
    print(response)


if __name__ == "__main__":
    asyncio.run(test_conversation_history())
