import cv2
from pathlib import Path

INPUT_IMAGE = Path("dataset/frames/frame_00.png")
OUTPUT_FILE = Path("frame_00.hex")

image = cv2.imread(str(INPUT_IMAGE), cv2.IMREAD_GRAYSCALE)

if image is None:
    raise FileNotFoundError("Input image not found!")

height, width = image.shape

with open(OUTPUT_FILE, "w") as f:
    for pixel in image.flatten():
        f.write(f"{pixel:02X}\n")

print("Gaussian input generated!")
print("Image width:", width)
print("Image height:", height)
print("Total pixels:", width * height)
print("Output file:", OUTPUT_FILE)