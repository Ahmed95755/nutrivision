
# NutriVision AI Backend

## Overview

NutriVision AI Backend is a Flask REST API that
analyzes meals using Google Gemini AI.

## Features

- Image-based meal analysis.
- Text-based meal analysis.
- Combined image and text analysis.
- Food ingredient recognition.
- Estimated ingredient weights.
- Calories and macronutrient estimation.
- AI nutrition insights.
- Automatic image format conversion.
- Image resizing and orientation correction.
- Input validation and error handling.
- Flutter integration.

## Technologies

- Python 3.13
- Flask
- Flask-CORS
- Google Gemini 3.1 Flash-Lite
- Pillow
- Pydantic
- Flutter

## Project Structure

    NutriVision_AI_Test/
    ├── app.py
    ├── analyze_meal.py
    ├── image_utils.py
    ├── test_backend.py
    ├── requirements.txt
    └── README.md

## Installation

Create a virtual environment:

    python -m venv .venv

Install dependencies on Windows:

    .\.venv\Scripts\python.exe -m pip install -r requirements.txt

## Running the Backend

Create a Gemini API key using Google AI Studio:

https://aistudio.google.com/apikey

Run the server:

    .\.venv\Scripts\python.exe app.py

Enter your Gemini API key when prompted.

The server runs at:

    http://127.0.0.1:5000

## API Endpoints

### Health Check

GET /api/health

Checks whether the backend is running.

This endpoint does not consume Gemini API quota.

### Analyze Meal

POST /api/analyze-meal

Content-Type: multipart/form-data

Parameters:

| Parameter | Type | Required |
|-----------|------|----------|
| image | File | Optional |
| description | String | Optional |

At least one parameter must be provided.

Maximum image size: 10 MB.

Maximum description length: 500 characters.

Maximum original image resolution: 25 megapixels.

Supported backend image formats:

- JPEG
- PNG
- WEBP
- AVIF
- BMP
- TIFF
- GIF

Image format support in the Flutter picker
may vary by platform.

### Example Request

Text analysis:

    curl.exe -X POST -F "description=200g grilled chicken" http://127.0.0.1:5000/api/analyze-meal

Image analysis:

    curl.exe -X POST -F "image=@meal.png" http://127.0.0.1:5000/api/analyze-meal

### Example Response

Illustrative nutrition values:

    {
      "success": true,
      "data": {
        "meal_name": "Grilled Chicken",
        "total_weight_grams": 200,
        "calories": 330,
        "protein": 62,
        "carbs": 0,
        "fat": 7,
        "ingredients": [
          {
            "name": "Grilled Chicken",
            "weight_grams": 200,
            "calories": 330,
            "protein": 62,
            "carbs": 0,
            "fat": 7
          }
        ],
        "insights": "High protein meal.",
        "uncertainty_notes": "Estimated portion size.",
        "is_estimated": true,
        "input_type": "text"
      }
    }

## Error Status Codes

| Code | Meaning |
|------|---------|
| 200 | Successful request |
| 400 | Invalid input |
| 413 | File too large |
| 422 | No identifiable food |
| 429 | AI quota exceeded |
| 502 | AI service or response error |
| 503 | AI service not initialized |

## Flutter Integration

The Flutter application communicates with
the backend using HTTP multipart requests.

Default backend URL:

    http://127.0.0.1:5000

Flutter Web development port:

    8080

Android devices may require a different
backend address and network configuration.

Ingredient editing and nutrition recalculation
are performed locally in Flutter without
additional Gemini API requests.

## Testing

Run backend automated tests:

    .\.venv\Scripts\python.exe -m unittest test_backend.py -v

Current test results:

- Python backend: 12/12 passed.
- Flutter automated tests: 20/20 passed.
- Manual feature tests: 8/8 passed.

Automated tests use mocked AI responses
and do not consume Gemini API quota.

## Security and Privacy

- Never commit API keys to GitHub.
- API keys are entered at runtime.
- Never expose API keys in Flutter.
- Do not upload the virtual environment.
- Do not upload personal meal images.
- Meal data is sent to Google Gemini for analysis.

## Limitations

- Nutrition values are AI estimates.
- Food weights are not exact measurements.
- Gemini free-tier usage limits apply.
- The Flask server is for local development.
- Production deployment and authentication
  are not configured yet.
- Firebase and Meal History integration
  are pending team coordination.

## Developer Responsibility

Member 2 - Meal Analysis Feature

NutriVision Graduation Project
