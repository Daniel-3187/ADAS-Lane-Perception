import cv2
import numpy as np

image_path = "dataset/canny_output/frame_00.png"
output_path = "roi_input.hex"

image = cv2.imread(image_path, cv2.IMREAD_GRAYSCALE)

if image is None:
    raise FileNotFoundError(image_path)

image = cv2.resize(image, (320, 240))

with open(output_path, "w") as f:
    for pixel in image.flatten():
        f.write(f"{pixel:02x}\n")

print("ROI input HEX generated")
print("Image dimensions:", image.shape)
print("Total pixels:", image.size)
