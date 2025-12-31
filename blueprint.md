# Deepfake Detection App

## 1. Overview

This document outlines the architecture and implementation of an industrial-grade, offline-first Flutter application for detecting deepfakes in images and videos. The application is designed for high performance on low-end devices, complete privacy, and a polished user experience.

**Core Principles:**
- **100% Offline:** All processing, including AI inference and face detection, happens on the device.
- **Privacy-First:** No user data, images, or videos are stored or transmitted.
- **High Performance:** Optimized for speed and low battery consumption using quantized models and background processing.
- **Clean Architecture:** A modular, scalable, and maintainable codebase.

---

## 2. Features

*   **On-Device Deepfake Detection:** The app uses a sophisticated, on-device inference pipeline to analyze videos for signs of deepfakes, ensuring user privacy by processing all data locally.

*   **Real-time Analysis:** The analysis is performed in real-time, providing immediate feedback on the authenticity of the video.

*   **Detailed Results:** The app presents a comprehensive breakdown of the analysis, including:

    *   **Confidence Score:** A percentage indicating the likelihood that the video is a deepfake.
    *   **Risk Level:** A color-coded assessment of the risk associated with the video (Low, Medium, or High).
    *   **Verdict:** A clear declaration of whether the video is classified as "FAKE" or "REAL."

*   **User-Friendly Interface:** The app features a clean, intuitive interface that makes it easy for users to select a video and view the analysis results.

---

## 3. UI/UX Flow

The user experience is designed to be simple and intuitive.

1.  **Home Screen:** A modern, clean dashboard with a single call-to-action: "Scan Media".
2.  **Media Selection:** The user selects a video or image from their local gallery.
3.  **Processing:** A non-blocking progress indicator is displayed while the analysis runs in the background. The UI remains responsive.
4.  **Results Display:** A detailed results card appears with the following information:
    *   **Verdict:** REAL or FAKE.
    *   **Confidence Score:** A percentage (e.g., 98.2%).
    *   **Risk Level:** A color-coded tag (LOW, MEDIUM, HIGH).
    *   **Analysis Timestamp:** When the scan was completed.
5.  **Privacy Notice:** A clear statement that all processing is done on-device and no data is saved or uploaded.

---

## 4. Flutter App Architecture

The app follows a standard Clean Architecture pattern, separating concerns into three distinct layers: Presentation, Domain, and Data.

```
lib/
|-- app/
|   |-- di/
|   |   |-- service_locator.dart
|
|-- features/
|   |-- detection/
|   |   |-- domain/
|   |   |   |-- entities/
|   |   |   |   |-- deepfake_result.dart
|   |   |   |-- repositories/
|   |   |   |   |-- deepfake_repository.dart
|   |   |   |-- usecases/
|   |   |       |-- detect_deepfake.dart
|   |   |
|   |   |-- data/
|   |   |   |-- datasources/
|   |   |   |   |-- deepfake_local_data_source.dart
|   |   |   |   |-- on_device_inference_service.dart
|   |   |   |-- repositories/
|   |   |       |-- deepfake_repository_impl.dart
|   |   |
|   |   |-- presentation/
|   |       |-- providers/
|   |       |   |-- deepfake_detection_provider.dart
|   |       |   |-- deepfake_detection_state.dart
|   |       |-- widgets/
|   |       |   |-- result_card.dart
|   |       |-- pages/
|   |           |-- deepfake_detection_page.dart
|
|-- main.dart
```

---

## 5. On-Device Inference Pipeline

The core of the application is a sophisticated, multi-stage offline inference pipeline that runs entirely in a background isolate to prevent UI jank.

1.  **Input:** The user provides a video file path.
2.  **Isolate Spawning:** A new Isolate is created to handle the entire processing load.
3.  **Frame Extraction (Temporal Analysis):**
    *   `ffmpeg_kit_flutter` is used to quickly extract a predefined number of frames (e.g., 15) from the video into a secure, temporary directory. This provides temporal data for more accurate detection.
4.  **Per-Frame Analysis (Loop):**
    *   **Face Detection:** For each frame, `google_mlkit_face_detection` is used to locate the primary face. If no face is found, the frame is skipped.
    *   **Face Cropping & Preprocessing:** The detected face is cropped from the frame. The cropped image is then resized to the deepfake model's required input size (e.g., 224x224).
    *   **Inference:** The preprocessed face image is fed into the `TFLite` interpreter running the quantized `MobileNetV2` model.
    *   **Score Collection:** The model's output (a confidence score for 'FAKE') is stored.
5.  **Aggregation & Calculation:**
    *   After processing all frames, the confidence scores are averaged to produce a final, more stable prediction.
    *   A `Risk Level` is determined based on the final confidence score (e.g., <50% = Low, 50-75% = Medium, >75% = High).
6.  **Result & Cleanup:**
    *   A `DeepfakeResult` object is created with the final verdict, confidence, and risk level.
    *   All temporary files (extracted frames) are securely deleted.
    *   The final result is sent back to the main isolate.
    *   The background isolate is terminated.

---

## 6. Offline Security & Privacy

-   **No Data Storage:** The app is explicitly designed not to save any user media. The `image_picker` provides a temporary file path, which is used for analysis and then forgotten.
-   **Secure Temporary Cache:** Frames extracted by FFmpeg are stored in the app's private cache directory, which is inaccessible to other apps. This cache is cleared after every analysis session.
-   **No Network Permissions:** The Android manifest will not request internet permissions, providing a guarantee to the user that no data can leave their device.
-   **Code Transparency:** The open architecture allows for easy auditing of the privacy and security measures.
