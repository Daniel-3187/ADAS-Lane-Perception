
import cv2
import numpy as np
from pathlib import Path

INPUT_PATH = Path("dataset/gaussian_output")
OUTPUT_PATH = Path("dataset/sobel_output")

OUTPUT_PATH.mkdir(parents=True, exist_ok=True)

# Sobel X kernel
Gx = np.array([
    [-1, 0, 1],
    [-2, 0, 2],
    [-1, 0, 1]
], dtype=np.float32)

# Sobel Y kernel
Gy = np.array([
    [-1, -2, -1],
    [ 0,  0,  0],
    [ 1,  2,  1]
], dtype=np.float32)

for image_path in sorted(INPUT_PATH.glob("*.png")):

    image = cv2.imread(str(image_path), cv2.IMREAD_GRAYSCALE)

    if image is None:
        print("Error reading:", image_path)
        continue

    # Calculate horizontal gradient
    grad_x = cv2.filter2D(
        image,
        cv2.CV_32F,
        Gx,
        borderType=cv2.BORDER_REPLICATE
    )

    # Calculate vertical gradient
    grad_y = cv2.filter2D(
        image,
        cv2.CV_32F,
        Gy,
        borderType=cv2.BORDER_REPLICATE
    )

    # Calculate gradient magnitude
    magnitude = np.abs(grad_x) + np.abs(grad_y)

    # Convert to 8-bit image
    magnitude = np.clip(magnitude, 0, 255).astype(np.uint8)

    # Save output
    output_file = OUTPUT_PATH / image_path.name
    cv2.imwrite(str(output_file), magnitude)

    print("Sobel completed:", image_path.name)

print("\nSobel Golden Model completed!")
