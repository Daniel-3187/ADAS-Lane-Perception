
import cv2
import numpy as np
from pathlib import Path

INPUT_PATH = Path("dataset/canny_output")
OUTPUT_PATH = Path("dataset/hough_output")

OUTPUT_PATH.mkdir(parents=True, exist_ok=True)

WIDTH = 320
HEIGHT = 240

for image_path in sorted(INPUT_PATH.glob("*.png")):

    image = cv2.imread(str(image_path), cv2.IMREAD_GRAYSCALE)

    if image is None:
        print("Error reading:", image_path)
        continue

    # Step 1: Create ROI mask
    mask = np.zeros_like(image)

    polygon = np.array([[
        (20, HEIGHT - 1),
        (130, 120),
        (190, 120),
        (WIDTH - 20, HEIGHT - 1)
    ]], dtype=np.int32)

    cv2.fillPoly(mask, polygon, 255)

    # Step 2: Apply ROI
    roi = cv2.bitwise_and(image, mask)

    # Step 3: Detect lines using Hough Transform
    lines = cv2.HoughLinesP(
        roi,
        rho=1,
        theta=np.pi / 180,
        threshold=20,
        minLineLength=20,
        maxLineGap=30
    )

    # Step 4: Convert image to colour
    output = cv2.cvtColor(image, cv2.COLOR_GRAY2BGR)

    # Step 5: Draw detected lines
    if lines is not None:

        lines = np.asarray(lines).reshape(-1, 4)

        for line in lines:

            x1, y1, x2, y2 = map(int, line)

            cv2.line(
                output,
                (x1, y1),
                (x2, y2),
                (0, 255, 0),
                2
            )

    # Step 6: Save output
    output_file = OUTPUT_PATH / image_path.name
    cv2.imwrite(str(output_file), output)

    print("ROI + Hough completed:", image_path.name)

print("\nROI + Hough Golden Model completed!")
