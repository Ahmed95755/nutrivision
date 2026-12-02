
import json
import mimetypes

from pathlib import Path
from getpass import getpass

from google import genai
from google.genai import types
from pydantic import BaseModel, Field


MODEL_NAME = "gemini-3.1-flash-lite"


# Individual food item
class FoodItem(BaseModel):
    name: str
    weight_grams: float = Field(gt=0)
    calories: float = Field(ge=0)
    protein: float = Field(ge=0)
    carbs: float = Field(ge=0)
    fat: float = Field(ge=0)


# Complete meal analysis
class MealAnalysis(BaseModel):
    is_food: bool
    meal_name: str
    ingredients: list[FoodItem]
    insights: str
    uncertainty_notes: str


PROMPT = """
You are NutriVision, an AI food analysis assistant.

Analyze the provided meal image.

Requirements:

1. Determine whether the image contains identifiable food.
2. Identify the meal name.
3. Identify each individual food item.
4. Estimate the weight of each item in grams.
5. Estimate calories for each item.
6. Estimate protein, carbohydrates and fat in grams.
7. Provide a short nutritional insight.
8. Explain uncertainty about quantities, oils and sauces.

Rules:

- Use realistic nutritional estimates.
- Do not invent unsupported ingredients.
- Avoid counting the same ingredient twice.
- Nutrition values must represent the entire
  estimated portion, not 100 grams.
- All calories must be in kcal.
- All weights and macronutrients must be in grams.
- Do not claim exact measurements.
- If no food is identified, return is_food as false
  and an empty ingredients list.
- Return all text in English.
"""


def analyze_meal(client, image_bytes, mime_type):

    image = types.Part.from_bytes(
        data=image_bytes,
        mime_type=mime_type,
    )

    response = client.models.generate_content(
        model=MODEL_NAME,
        contents=[PROMPT, image],
        config={
            "response_mime_type": "application/json",
            "response_json_schema":
                MealAnalysis.model_json_schema(),
        },
    )

    if not response.text:
        raise ValueError("AI returned an empty response.")

    analysis = MealAnalysis.model_validate_json(
        response.text
    )

    if not analysis.is_food or not analysis.ingredients:
        raise ValueError("No identifiable food detected.")

    return calculate_totals(analysis)


def calculate_totals(analysis):

    ingredients = analysis.ingredients

    return {
        "meal_name": analysis.meal_name,

        "total_weight_grams": round(
            sum(item.weight_grams for item in ingredients), 1
        ),

        "calories": round(
            sum(item.calories for item in ingredients), 1
        ),

        "protein": round(
            sum(item.protein for item in ingredients), 1
        ),

        "carbs": round(
            sum(item.carbs for item in ingredients), 1
        ),

        "fat": round(
            sum(item.fat for item in ingredients), 1
        ),

        "ingredients": [
            item.model_dump()
            for item in ingredients
        ],

        "insights": analysis.insights,

        "uncertainty_notes": analysis.uncertainty_notes,

        "is_estimated": True
    }


def main():

    print("=" * 45)
    print("       NutriVision AI Meal Analysis")
    print("=" * 45)

    api_key = getpass(
        "\nEnter your Gemini API key: "
    ).strip()

    if not api_key:
        print("API key is required.")
        return

    image_path = Path(
        input("Enter meal image path: ").strip().strip('"')
    )

    if not image_path.is_file():
        print("Error: Image not found.")
        return

    mime_type = mimetypes.guess_type(
        image_path.name
    )[0]

    supported_types = [
        "image/jpeg",
        "image/png",
        "image/webp",
    ]

    if mime_type not in supported_types:
        print("Error: Use JPG, PNG or WEBP images.")
        return

    if image_path.stat().st_size > 10 * 1024 * 1024:
        print("Error: Image must be smaller than 10 MB.")
        return

    try:
        client = genai.Client(api_key=api_key)

        print("\nAnalyzing your meal using AI...\n")

        result = analyze_meal(
            client,
            image_path.read_bytes(),
            mime_type,
        )

        print("=" * 45)
        print("          ANALYSIS COMPLETE")
        print("=" * 45)

        print(
            json.dumps(
                result,
                indent=4,
                ensure_ascii=False,
            )
        )

        output_file = Path("analysis_result.json")

        output_file.write_text(
            json.dumps(
                result,
                indent=4,
                ensure_ascii=False,
            ),
            encoding="utf-8",
        )

        print("\nResults saved to analysis_result.json")

    except Exception as error:
        print("\nAnalysis failed.")
        print("Error type:", type(error).__name__)
        print("Error:", str(error).replace(api_key, "[REDACTED]"))


if __name__ == "__main__":
    main()
