# Deepfake Detection App

## Overview

This Flutter application allows users to select a video from their device and analyze it to detect whether it is a deepfake. The app provides a confidence score, a risk level, and a verdict on the authenticity of the video.

## Features

*   **On-Device Deepfake Detection:** The app uses a sophisticated, on-device inference pipeline to analyze videos for signs of deepfakes, ensuring user privacy by processing all data locally.

*   **Real-time Analysis:** The analysis is performed in real-time, providing immediate feedback on the authenticity of the video.

*   **Detailed Results:** The app presents a comprehensive breakdown of the analysis, including:

    *   **Confidence Score:** A percentage indicating the likelihood that the video is a deepfake.
    *   **Risk Level:** A color-coded assessment of the risk associated with the video (Low, Medium, or High).
    *   **Verdict:** A clear declaration of whether the video is classified as "FAKE" or "REAL."

*   **User-Friendly Interface:** The app features a clean, intuitive interface that makes it easy for users to select a video and view the analysis results.

## Technical Details

*   **On-Device Inference:** The app leverages the `google_mlkit_face_detection` package for efficient, on-device face detection and the `tflite_flutter` package to run a MobileNetV2 model for deepfake classification.

*   **Video Processing:** The `ffmpeg_kit_flutter` package is used for high-performance video processing, enabling the extraction of frames for analysis.

*   **State Management:** The app utilizes the `flutter_riverpod` package for robust and scalable state management, ensuring a smooth and responsive user experience.

*   **Dependency Injection:** The `get_it` package is used for dependency injection, promoting a clean and maintainable codebase.

*   **Asynchronous Processing:** The analysis is performed in a separate Isolate to prevent UI lag and ensure a responsive user experience.
