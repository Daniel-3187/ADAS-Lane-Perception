import cv2
import numpy as np
from pathlib import Path

# Input and output directories
INPUT_PATH = Path("dataset/frames")
OUTPUT_PATH = Path("dataset/gaussian_output")

OUTPUT_PATH.mkdir(parents=True, exist_ok=True)

# 3x3 Gaussian kernel
KERNEL = np.array([
    [1, 2, 1],
    [2, 4, 2],
    [1, 2, 1]
], dtype=np.float32) / 16.0

# Process all grayscale frames
for image_path in sorted(INPUT_PATH.glob("*.png")):

    # Read grayscale image
    image = cv2.imread(str(image_path), cv2.IMREAD_GRAYSCALE)

    # Apply Gaussian filtering
    filtered = cv2.filter2D(
        image,
        -1,
        KERNEL,
        borderType=cv2.BORDER_REPLICATE
    )

    # Save filtered image
    output_file = OUTPUT_PATH / image_path.name

    cv2.imwrite(str(output_file), filtered)

    print("Gaussian filtering completed:", image_path.name)

print("\nAll Gaussian reference outputs generated!")