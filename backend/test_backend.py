
import unittest
import json

from io import BytesIO
from types import SimpleNamespace
from unittest.mock import patch, Mock

from PIL import Image

from app import app
from image_utils import normalize_image


def create_image(image_format="PNG"):
    output = BytesIO()

    image = Image.new(
        "RGB",
        (300, 300),
        "white"
    )

    image.save(output, format=image_format)

    return output.getvalue()


def fake_analysis():
    return {
        "is_food": True,
        "meal_name": "Chicken and Rice",
        "ingredients": [
            {
                "name": "Chicken",
                "weight_grams": 200,
                "calories": 330,
                "protein": 62,
                "carbs": 0,
                "fat": 7
            },
            {
                "name": "Rice",
                "weight_grams": 150,
                "calories": 195,
                "protein": 4,
                "carbs": 42,
                "fat": 0.5
            }
        ],
        "insights": "High protein meal.",
        "uncertainty_notes": "Estimated portions."
    }


class QuotaError(Exception):
    code = 429


class BackendTests(unittest.TestCase):

    def setUp(self):
        app.config["TESTING"] = True

        self.client = app.test_client()

        self.mock_ai = Mock()

        self.mock_ai.models.generate_content.return_value = (
            SimpleNamespace(
                text=json.dumps(fake_analysis())
            )
        )

        self.patcher = patch(
            "app.client",
            self.mock_ai
        )

        self.patcher.start()
        self.addCleanup(self.patcher.stop)

    # 1. Health endpoint
    def test_health(self):

        response = self.client.get(
            "/api/health"
        )

        self.assertEqual(response.status_code, 200)
        self.assertEqual(
            response.json["status"],
            "online"
        )

        self.mock_ai.models.generate_content.assert_not_called()

    # 2. Text analysis
    def test_text_analysis(self):

        response = self.client.post(
            "/api/analyze-meal",
            data={
                "description": "Chicken and rice"
            }
        )

        self.assertEqual(response.status_code, 200)
        self.assertTrue(response.json["success"])

        data = response.json["data"]

        self.assertEqual(data["calories"], 525)
        self.assertEqual(data["protein"], 66)
        self.assertEqual(data["carbs"], 42)
        self.assertEqual(data["fat"], 7.5)
        self.assertEqual(data["total_weight_grams"], 350)
        self.assertEqual(data["input_type"], "text")

        self.mock_ai.models.generate_content.assert_called_once()

    # 3. Image analysis
    def test_image_analysis(self):

        response = self.client.post(
            "/api/analyze-meal",
            data={
                "image": (
                    BytesIO(create_image()),
                    "meal.png"
                )
            },
            content_type="multipart/form-data"
        )

        self.assertEqual(response.status_code, 200)

        self.assertEqual(
            response.json["data"]["input_type"],
            "image"
        )

        self.mock_ai.models.generate_content.assert_called_once()

    # 4. Image and text
    def test_image_and_text(self):

        response = self.client.post(
            "/api/analyze-meal",
            data={
                "description": "Chicken and rice",
                "image": (
                    BytesIO(create_image()),
                    "meal.png"
                )
            },
            content_type="multipart/form-data"
        )

        self.assertEqual(response.status_code, 200)

        self.assertEqual(
            response.json["data"]["input_type"],
            "image_and_text"
        )

    # 5. Reject empty input
    def test_empty_input(self):

        response = self.client.post(
            "/api/analyze-meal",
            data={}
        )

        self.assertEqual(response.status_code, 400)

        self.mock_ai.models.generate_content.assert_not_called()

    # 6. Reject invalid images
    def test_invalid_image(self):

        response = self.client.post(
            "/api/analyze-meal",
            data={
                "image": (
                    BytesIO(b"Not a real image"),
                    "fake.jpg"
                )
            },
            content_type="multipart/form-data"
        )

        self.assertEqual(response.status_code, 400)

        self.mock_ai.models.generate_content.assert_not_called()

    # 7. Reject long descriptions
    def test_long_description(self):

        response = self.client.post(
            "/api/analyze-meal",
            data={
                "description": "a" * 501
            }
        )

        self.assertEqual(response.status_code, 400)

        self.mock_ai.models.generate_content.assert_not_called()

    # 8. Reject non-food results
    def test_non_food(self):

        self.mock_ai.models.generate_content.return_value = (
            SimpleNamespace(
                text=json.dumps({
                    "is_food": False,
                    "meal_name": "Unknown",
                    "ingredients": [],
                    "insights": "",
                    "uncertainty_notes": ""
                })
            )
        )

        response = self.client.post(
            "/api/analyze-meal",
            data={
                "description": "A laptop"
            }
        )

        self.assertEqual(response.status_code, 422)

    # 9. Handle AI quota limit
    def test_quota_limit(self):

        self.mock_ai.models.generate_content.side_effect = (
            QuotaError("Quota exceeded")
        )

        response = self.client.post(
            "/api/analyze-meal",
            data={
                "description": "Chicken"
            }
        )

        self.assertEqual(response.status_code, 429)
        self.assertFalse(response.json["success"])

    # 10. Handle AI service failure
    def test_ai_failure(self):

        self.mock_ai.models.generate_content.side_effect = (
            RuntimeError("Service unavailable")
        )

        response = self.client.post(
            "/api/analyze-meal",
            data={
                "description": "Chicken"
            }
        )

        self.assertEqual(response.status_code, 502)

    # 11. Automatic AVIF conversion
    def test_avif_conversion(self):

        avif_bytes = create_image("AVIF")

        data, mime = normalize_image(avif_bytes)

        self.assertEqual(mime, "image/jpeg")

        with Image.open(BytesIO(data)) as image:
            self.assertEqual(image.format, "JPEG")

    # 12. Image resizing
    def test_image_resize(self):

        output = BytesIO()

        image = Image.new(
            "RGB",
            (3200, 2400),
            "white"
        )

        image.save(output, format="PNG")

        data, mime = normalize_image(
            output.getvalue()
        )

        with Image.open(BytesIO(data)) as result:

            self.assertEqual(
                result.size,
                (1600, 1200)
            )

            self.assertEqual(result.format, "JPEG")


if __name__ == "__main__":
    unittest.main(verbosity=2)
