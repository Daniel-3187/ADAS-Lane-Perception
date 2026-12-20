import cv2
import numpy as np
from pathlib import Path

# --------------------------------------------------
# CONFIGURATION
# --------------------------------------------------

INPUT_FILE = Path("dataset/gaussian_output/gaussian_rtl_frame.png")
OUTPUT_FILE = Path("sobel_golden_reference.txt")

# --------------------------------------------------
# LOAD GAUSSIAN RTL OUTPUT
# --------------------------------------------------

image = cv2.imread(str(INPUT_FILE), cv2.IMREAD_GRAYSCALE)

if image is None:
    raise FileNotFoundError(f"Cannot read input image: {INPUT_FILE}")

height, width = image.shape

output_height = height - 2
output_width = width - 2

# --------------------------------------------------
# SOBEL KERNELS
# --------------------------------------------------

Gx = np.array([
    [-1,  0,  1],
    [-2,  0,  2],
    [-1,  0,  1]
], dtype=np.int32)

Gy = np.array([
    [ 1,  2,  1],
    [ 0,  0,  0],
    [-1, -2, -1]
], dtype=np.int32)

# --------------------------------------------------
# GENERATE GOLDEN REFERENCE
# --------------------------------------------------

with open(OUTPUT_FILE, "w") as file:

    for y in range(output_height):
        for x in range(output_width):

            # Extract 3x3 pixel window
            window = image[y:y+3, x:x+3].astype(np.int32)

            # Calculate gradients
            gx = int(np.sum(window * Gx))
            gy = int(np.sum(window * Gy))

            # Absolute gradients
            abs_gx = abs(gx)
            abs_gy = abs(gy)

            # Gradient magnitude
            magnitude = abs_gx + abs_gy

            # --------------------------------------------------
            # DIRECTION LOGIC MATCHING VERILOG RTL
            # --------------------------------------------------

            if abs_gx == 0 and abs_gy == 0:
                direction = 0

            elif abs_gy * 1000 < abs_gx * 414:
                direction = 0

            elif abs_gy * 414 > abs_gx * 1000:
                direction = 2

            elif (gx < 0) == (gy < 0):
                direction = 1

            else:
                direction = 3

            # Save magnitude and direction
            file.write(f"{magnitude} {direction}\n")

# --------------------------------------------------
# SUMMARY
# --------------------------------------------------

print("\n===== SOBEL NUMERICAL REFERENCE GENERATED =====")
print("Input dimensions:", image.shape)
print("Output dimensions:", output_height, "x", output_width)
print("Total samples:", output_height * output_width)
print("Saved:", OUTPUT_FILE)