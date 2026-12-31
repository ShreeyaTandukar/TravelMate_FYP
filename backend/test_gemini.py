import asyncio

from app.services.gemini_service import generate_gemini_response


async def test_gemini():

    response = await generate_gemini_response(
        "Hello! Introduce yourself as TravelMate AI."
    )

    print("\nGemini Response:")
    print(response)


if __name__ == "__main__":
    asyncio.run(test_gemini())