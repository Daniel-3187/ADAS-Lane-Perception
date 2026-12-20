import cv2
from pathlib import Path

INPUT_PATH = Path("dataset/sobel_output")
OUTPUT_PATH = Path("dataset/canny_output")

OUTPUT_PATH.mkdir(parents=True, exist_ok=True)

for image_path in sorted(INPUT_PATH.glob("*.png")):

    image = cv2.imread(str(image_path), cv2.IMREAD_GRAYSCALE)

    if image is None:
        print("Error reading:", image_path)
        continue

    edges = cv2.Canny(
        image,
        threshold1=50,
        threshold2=150
    )

    output_file = OUTPUT_PATH / image_path.name

    cv2.imwrite(str(output_file), edges)

    print("Canny completed:", image_path.name)

print("\nCanny Golden Model completed!")
