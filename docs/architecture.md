# ADAS Real-Time Lane Perception Pipeline

## 1. Project Overview

The ADAS Real-Time Lane Perception Pipeline is an FPGA-based image-processing system designed to detect road lane markings from prerecorded highway video.

The system uses the AMD Zynq-7000 ZedBoard (XC7Z020) to implement a real-time image-processing pipeline. Computationally intensive image-processing operations are implemented in Programmable Logic (PL), while the Processing System (PS) handles system configuration, video management and control.

The final demonstration will display:
- Original highway video.
- Canny edge detection output.
- Detected lane markings overlaid on the original video.

## 2. System Specifications

| Parameter | Requirement |
|---|---|
| FPGA Board | ZedBoard |
| FPGA Device | XC7Z020 |
| Clock Frequency | 100 MHz |
| Input Resolution | 320 × 240 |
| Input Format | 8-bit Grayscale |
| Target Frame Rate | Minimum 60 FPS |
| Processing | Real-time hardware acceleration |
| Implementation | Verilog RTL |
| Development Tool | AMD Vivado |
| Video Source | Prerecorded highway video |

## 3. Overall System Architecture

The system is divided into two major processing domains.

### Processing System (PS)
- Video input and frame management.
- AXI DMA/VDMA configuration.
- System initialization.
- Processing pipeline control.
- Output video management.

### Programmable Logic (PL)

All five image-processing modules are implemented in hardware.

The PL pipeline consists of:

1. Gaussian Filter
2. Sobel Edge Detector
3. Canny Edge Detector
4. Region of Interest and Hough Transform
5. Lane Overlay

## 4. Hardware Processing Pipeline

### Module 1: Gaussian Filter

Purpose:
Reduce image noise before edge detection.

Operations:
- Apply a 3 × 3 Gaussian convolution kernel.
- Use line buffers to store previous image rows.
- Generate a smoothed grayscale image.

Hardware components:
- BRAM line buffers.
- Convolution multipliers.
- Adders.
- Control logic.

Output: Noise-reduced grayscale image.

### Module 2: Sobel Edge Detector

Purpose:
Identify image intensity gradients.

Operations:
- Apply horizontal Sobel kernel (Gx).
- Apply vertical Sobel kernel (Gy).
- Calculate gradient magnitude.
- Estimate gradient orientation.

Hardware components:
- 3 × 3 pixel window.
- Sobel convolution units.
- Gradient calculation logic.

Output: Edge magnitude and gradient orientation.

### Module 3: Canny Edge Detector

Purpose:
Generate thin and well-defined edges.

Operations:
- Non-Maximum Suppression (NMS).
- Double thresholding.
- Single-pass 3 × 3 hysteresis processing.

Hardware components:
- Gradient processing logic.
- Comparators.
- Line buffers.
- Edge classification logic.

Output: Binary edge image.

### Module 4: ROI and Hough Transform

Purpose:
Identify road lane lines while ignoring irrelevant image regions.

Operations:
- Apply a Region of Interest mask.
- Accumulate edge points in Hough parameter space.
- Identify prominent lane candidates.
- Extract lane-line coordinates.

Hardware components:
- ROI masking logic.
- BRAM-based rho-theta accumulator.
- Voting logic.
- Peak detection logic.

Output: Detected lane-line coordinates.

### Module 5: Lane Overlay

Purpose:
Display detected lane markings on the original video.

Operations:
- Receive original image pixels.
- Receive detected lane coordinates.
- Generate lane markings.
- Overlay detected lanes onto the original frame.

Output: Final annotated video frame.

## 5. Data Flow

The complete processing sequence is:

Highway Video
      |
      v
Frame Management (PS)
      |
      v
AXI DMA / VDMA
      |
      v
Gaussian Filter
      |
      v
Sobel Edge Detector
      |
      v
Canny Edge Detector
      |
      v
ROI + Hough Transform
      |
      v
Lane Overlay
      |
      v
AXI DMA / VDMA
      |
      v
Processed Video Output

The original frame is also retained for the final lane overlay.

## 6. PS-PL Partitioning

### Processing System Responsibilities

- Initialize the processing system.
- Configure DMA/VDMA transfers.
- Manage input and output video frames.
- Configure hardware modules.
- Handle system-level control.

### Programmable Logic Responsibilities

- Gaussian filtering.
- Sobel edge detection.
- Canny edge detection.
- ROI masking.
- Hough Transform.
- Lane overlay.

The AXI interface will provide communication between the Processing System and Programmable Logic.

## 7. Verification Strategy

Each hardware module will be verified independently.

| Module | Verification Method |
|---|---|
| Gaussian Filter | Compare output with Python reference |
| Sobel | Compare gradient output |
| Canny | Compare binary edge maps |
| ROI + Hough | Compare detected lane coordinates |
| Overlay | Verify lane placement on original frame |

A Python golden reference model will be used to generate expected outputs.

Self-checking Verilog testbenches will be developed for individual modules.

## 8. Performance Requirements

The design must target:

- 100 MHz operating frequency.
- 320 × 240 image resolution.
- At least 60 FPS.
- No frame drops.
- No unintended latches.
- Timing closure with WNS ≥ 0 ns.

The architecture will target a streaming implementation with a throughput of approximately one pixel per clock after pipeline latency.

## 9. Development Workflow

Phase 1: Architecture and design specification.

Phase 2: Python golden model and dataset preparation.

Phase 3: Individual Verilog module development.

Phase 4: Module-level simulation and verification.

Phase 5: Vivado synthesis and timing analysis.

Phase 6: PS-PL integration using AXI interfaces and DMA.

Phase 7: FPGA implementation and hardware validation.

Phase 8: Final video demonstration and performance evaluation.

## 10. Expected Final Demonstration

The completed system will demonstrate:

1. Original prerecorded highway video.
2. Canny edge detection output.
3. Real-time lane detection.
4. Lane markings overlaid on the original video.
5. FPGA hardware implementation and performance results.

The objective is to demonstrate a functional hardware-accelerated ADAS lane perception system using the ZedBoard.
