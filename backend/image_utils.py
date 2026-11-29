
from io import BytesIO

from PIL import Image, ImageOps


SUPPORTED_FORMATS = {
    "JPEG",
    "PNG",
    "WEBP",
    "AVIF",
    "BMP",
    "TIFF",
    "GIF",
}

MAX_PIXELS = 25_000_000
MAX_DIMENSION = 1600


def normalize_image(image_bytes):

    with Image.open(
        BytesIO(image_bytes),
        formats=list(SUPPORTED_FORMATS),
    ) as image:

        original_format = image.format

        if image.width * image.height > MAX_PIXELS:
            raise ValueError(
                "Image resolution is too large."
            )

        if original_format not in SUPPORTED_FORMATS:
            raise ValueError(
                "Unsupported image format."
            )

        # Correct image orientation.
        image = ImageOps.exif_transpose(image)

        # Resize while preserving aspect ratio.
        image.thumbnail(
            (MAX_DIMENSION, MAX_DIMENSION),
            Image.Resampling.LANCZOS,
        )

        # Convert transparency to white background.
        rgba = image.convert("RGBA")

        background = Image.new(
            "RGB",
            rgba.size,
            "white",
        )

        background.paste(
            rgba,
            mask=rgba.getchannel("A"),
        )

        # Convert the image to JPEG in memory.
        output = BytesIO()

        background.save(
            output,
            format="JPEG",
            quality=90,
            optimize=True,
        )

        print(
            f"Image converted: "
            f"{original_format} -> JPEG"
        )

        return output.getvalue(), "image/jpeg"
