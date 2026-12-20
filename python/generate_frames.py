import cv2
from pathlib import Path

# Dataset location
DATASET_PATH = Path(
    r"C:\Users\thani\Downloads\dataset\TUSimple\train_set\clips"
)

# Output directory
OUTPUT_PATH = Path("dataset/frames")

# Target FPGA image resolution
WIDTH = 320
HEIGHT = 240

# Create output directory
OUTPUT_PATH.mkdir(parents=True, exist_ok=True)

# Select one sample clip
sample_clip = DATASET_PATH / "0313-1" / "10000"

# Find all images
image_files = sorted(
    sample_clip.glob("*.jpg"),
    key=lambda p: int(p.stem)
)

print("Images found:", len(image_files))

# Process images
for index, image_path in enumerate(image_files):

    # Read original image
    image = cv2.imread(str(image_path))

    if image is None:
        print("Could not read:", image_path)
        continue

    # Resize image
    resized = cv2.resize(
        image,
        (WIDTH, HEIGHT)
    )

    # Convert to grayscale
    grayscale = cv2.cvtColor(
        resized,
        cv2.COLOR_BGR2GRAY
    )

    # Save processed image
    output_file = OUTPUT_PATH / f"frame_{index:02d}.png"

    cv2.imwrite(str(output_file), grayscale)

    print("Processed:", image_path.name, "->", output_file)

print("\nDataset preprocessing completed!")