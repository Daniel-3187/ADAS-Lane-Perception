import cv2
import numpy as np
from pathlib import Path

INPUT_FILE = Path("gaussian_rtl_output.hex")
OUTPUT_FILE = Path("dataset/gaussian_output/gaussian_rtl_frame.png")

WIDTH = 318
HEIGHT = 238

pixels = np.loadtxt(INPUT_FILE, dtype=np.uint8, delimiter=None, converters={0: lambda x: int(x, 16)})

if len(pixels) != WIDTH * HEIGHT:
    raise ValueError(f"Expected {WIDTH * HEIGHT} pixels, got {len(pixels)}")

image = pixels.reshape((HEIGHT, WIDTH))

OUTPUT_FILE.parent.mkdir(parents=True, exist_ok=True)
cv2.imwrite(str(OUTPUT_FILE), image)

print("RTL Gaussian image created:", OUTPUT_FILE)
print("Image dimensions:", image.shape)
