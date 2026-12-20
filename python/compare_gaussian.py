import cv2
import numpy as np

# Load Python golden model output
python_img = cv2.imread(
    "dataset/gaussian_output/frame_00.png",
    cv2.IMREAD_GRAYSCALE
)

# Load RTL output
rtl_img = cv2.imread(
    "dataset/gaussian_output/gaussian_rtl_frame.png",
    cv2.IMREAD_GRAYSCALE
)

if python_img is None or rtl_img is None:
    raise FileNotFoundError("Could not load Gaussian output images")

# Remove Python image border because RTL produces only interior pixels
python_interior = python_img[1:-1, 1:-1]

print("Python dimensions:", python_interior.shape)
print("RTL dimensions:", rtl_img.shape)

if python_interior.shape != rtl_img.shape:
    raise ValueError("Image dimensions do not match")

# Pixel-by-pixel comparison
difference = cv2.absdiff(python_interior, rtl_img)

ys, xs = np.where(difference != 0)

print("\nFirst 20 remaining mismatches:")

for y, x in zip(ys[:20], xs[:20]):
    print(
        f"Position ({x},{y}): "
        f"Python={python_interior[y,x]}, "
        f"RTL={rtl_img[y,x]}"
    )

# Check whether the Python weighted sum is exactly halfway
kernel = np.array([
    [1, 2, 1],
    [2, 4, 2],
    [1, 2, 1]
], dtype=np.int32)

src = cv2.imread(
    "dataset/frames/frame_00.png",
    cv2.IMREAD_GRAYSCALE
).astype(np.int32)

half_cases = 0

for y, x in zip(ys, xs):
    window = src[y:y+3, x:x+3]
    weighted_sum = np.sum(window * kernel)

    if weighted_sum % 16 == 8:
        half_cases += 1

print("\nHalf-value rounding cases:", half_cases)

# Check error distribution
unique, counts = np.unique(difference, return_counts=True)

print("\nError distribution:")
for value, count in zip(unique, counts):
    print(f"Difference {value}: {count} pixels")

# Show first 10 mismatched pixels
ys, xs = np.where(difference != 0)

print("\nFirst 10 mismatches:")
for y, x in zip(ys[:10], xs[:10]):
    print(
        f"Position ({x},{y}): "
        f"Python={python_interior[y,x]}, "
        f"RTL={rtl_img[y,x]}, "
        f"Difference={difference[y,x]}"
    )

total_pixels = difference.size
mismatches = np.count_nonzero(difference)
matches = total_pixels - mismatches

accuracy = (matches / total_pixels) * 100
mae = np.mean(difference)
max_error = np.max(difference)

print("\n===== GAUSSIAN GOLDEN MODEL VERIFICATION =====")
print("Total pixels       :", total_pixels)
print("Matching pixels    :", matches)
print("Mismatched pixels  :", mismatches)
print("Pixel accuracy     :", round(accuracy, 4), "%")
print("Mean absolute error:", round(float(mae), 4))
print("Maximum error      :", int(max_error))

if mismatches == 0:
    print("\nPASS: RTL matches Python golden model")
else:
    print("\nMISMATCH: RTL differs from Python golden model")

cv2.imwrite(
    "dataset/gaussian_output/gaussian_difference.png",
    difference
)
