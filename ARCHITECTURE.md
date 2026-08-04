
# SignaLink Architecture

This document describes the software architecture, folder organization, development rules, coding standards, and UI workflow used throughout the SignaLink project.

---

# Architecture Overview

SignaLink follows a modular architecture to separate user interface, business logic, machine learning, and utility services.

```
Camera
   │
   ▼
Flutter UI
   │
   ▼
Recognition Service
   │
   ▼
TensorFlow Lite
   │
   ▼
Prediction Result
   │
   ▼
UI Update
```

---

# Project Structure

```
SignaLink/
│
├── ai_model/
│   ├── dataset/
│   ├── notebooks/
│   ├── training/
│   ├── models/
│   └── tflite/
│
├── dataset/
│
├── documentation/
│
├── figma/
│
├── flutter_app/
│
├── poster/
│
├── report/
│
├── screenshots/
│
├── testing/
│
└── README.md
```

---

# Flutter Folder Structure

```
flutter_app/
│
├── lib/
│
├── core/
│   ├── constants/
│   ├── theme/
│   └── utils/
│
├── models/
│
├── services/
│   ├── camera_service.dart
│   ├── recognition_service.dart
│   └── tflite_service.dart
│
├── screens/
│   ├── splash/
│   ├── home/
│   ├── recognition/
│   ├── history/
│   └── settings/
│
├── widgets/
│
├── assets/
│
└── main.dart
```

---

# UI Navigation

```
Splash Screen
      │
      ▼
Home Screen
      │
      ▼
Recognition Screen
      │
      ▼
Prediction Result
      │
      ▼
History Screen
      │
      ▼
Settings
```

---

# Screen Responsibilities

## Splash Screen

- Load application
- Initialize TensorFlow Lite
- Check required permissions
- Navigate to Home Screen

---

## Home Screen

Displays:

- Project title
- Start Recognition button
- History button
- Settings button

---

## Recognition Screen

Responsibilities:

- Open camera
- Capture frames
- Preprocess image
- Send image to TensorFlow Lite
- Receive prediction
- Display recognized alphabet
- Display confidence score (optional)

---

## History Screen

Displays previously recognized letters or words.

Optional feature.

---

## Settings Screen

Contains:

- Theme selection
- Camera settings
- About application
- Model information

---

# AI Pipeline

```
Camera Frame
      │
      ▼
Resize Image
      │
      ▼
Normalize Pixels
      │
      ▼
TensorFlow Lite
      │
      ▼
Prediction
      │
      ▼
Display Letter
```

---

# Coding Rules

## General

- Use clean architecture principles.
- Keep UI separate from business logic.
- Avoid duplicate code.
- Use descriptive variable and method names.
- Comment complex logic where appropriate.

---

## Flutter

- One widget per file where practical.
- Separate reusable widgets into the `widgets/` folder.
- Keep screens focused on presentation.
- Move business logic into services.

---

## AI

- TensorFlow Lite model should remain independent of UI.
- Perform preprocessing before inference.
- Avoid blocking the UI thread during inference.

---

# Git Workflow

Feature branches are recommended.

Example:

```
main

feature/home-ui

feature/tflite

feature/history

feature/settings
```

Commit frequently with clear messages.

Examples:

```
Initial Flutter project setup

Implement camera preview

Integrate TensorFlow Lite model

Add recognition screen

Improve prediction accuracy
```

---

# Development Workflow

1. Design UI in Figma.
2. Implement Flutter screens.
3. Train AI model.
4. Convert model to TensorFlow Lite.
5. Integrate model into Flutter.
6. Test recognition accuracy.
7. Optimize performance.
8. Document findings.
9. Prepare dissertation and poster.

---

# Future Architecture

Future versions may include:

- Sentence recognition
- Dynamic gesture recognition
- Speech-to-sign translation
- Multiple language models
- Cloud synchronization
- User authentication
- Analytics dashboard

---

# Coding Philosophy

The project prioritizes:

- Simplicity
- Maintainability
- Scalability
- Readability
- Modular design
- Cross-platform compatibility
- Offline-first AI
