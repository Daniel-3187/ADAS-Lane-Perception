from pathlib import Path
import numpy as np

RTL_FILE = Path("sobel_rtl_output.txt")
GOLDEN_FILE = Path("sobel_golden_reference.txt")

# Load RTL and Python reference outputs
rtl = np.loadtxt(RTL_FILE, dtype=int)
golden = np.loadtxt(GOLDEN_FILE, dtype=int)

print("\n===== SOBEL GOLDEN MODEL VERIFICATION =====")

# Check dimensions
print("RTL samples:", len(rtl))
print("Golden samples:", len(golden))

if rtl.shape != golden.shape:
    print("FAIL: Output dimensions do not match!")
    raise SystemExit

# Compare magnitude
magnitude_match = rtl[:, 0] == golden[:, 0]

# Compare direction
direction_match = rtl[:, 1] == golden[:, 1]

# Compare both
full_match = magnitude_match & direction_match

total = len(rtl)
matching = np.sum(full_match)
mismatching = total - matching

print("\nMagnitude matching:", np.sum(magnitude_match))
print("Direction matching:", np.sum(direction_match))
print("Fully matching:", matching)
print("Mismatching:", mismatching)

print("Overall accuracy: {:.4f}%".format(
    matching / total * 100
))

# Show first 20 mismatches
indices = np.where(~full_match)[0]

print("\nFirst 20 mismatches:")

for i in indices[:20]:
    print(
        f"Pixel {i}: "
        f"RTL=({rtl[i,0]}, {rtl[i,1]}) "
        f"Golden=({golden[i,0]}, {golden[i,1]})"
    )

if mismatching == 0:
    print("\nPASS: SOBEL RTL MATCHES PYTHON GOLDEN MODEL")
else:
    print("\nCHECK REQUIRED: SOBEL OUTPUTS DO NOT MATCH")
        