# SignaLink_V2

Real-Time Cross-Platform Sign Language Recognition System Using Edge AI and Computer Vision

> Final Year Project (Bachelor of Computer Science)

---

# Overview

SignaLink is a cross-platform application that recognizes American Sign Language (ASL) alphabet gestures in real time using Computer Vision and Artificial Intelligence.

The application captures live camera input, processes hand gestures using an on-device TensorFlow Lite model, and converts recognized gestures into readable text.

Unlike cloud-based recognition systems, SignaLink performs inference entirely on-device, allowing offline usage while improving privacy and reducing latency.

---

# Problem Statement

Communication between deaf and hard-of-hearing individuals and people who do not understand sign language remains a challenge.

Many existing solutions require internet connectivity, expensive hardware, or external services.

SignaLink aims to provide an affordable, lightweight, offline solution that works using only a standard device camera.

---

# Objectives

- Develop an AI model capable of recognizing ASL alphabet gestures.
- Develop a cross-platform Flutter application.
- Integrate TensorFlow Lite for real-time offline inference.
- Display recognized gestures as readable text.
- Evaluate system accuracy, latency, and usability.

---

# Features

## Core Features

- Real-time camera capture
- ASL alphabet recognition
- TensorFlow Lite inference
- Offline recognition
- Text prediction display
- Windows Desktop support
- Cross-platform Flutter architecture

## Optional Features

- Prediction confidence score
- Recognition history
- Continuous recognition
- Word formation
- Text-to-Speech
- Dark mode
- Image upload recognition

## Future Enhancements

- Sentence recognition
- Dynamic gesture recognition
- Multiple sign languages
- Speech-to-sign translation
- Cloud synchronization

---

# Technology Stack

## Frontend

- Flutter
- Dart

## Artificial Intelligence

- Python
- TensorFlow
- TensorFlow Lite

## Computer Vision

- OpenCV

## Machine Learning

- MobileNetV2

## Dataset

- ASL Alphabet Dataset (Kaggle)

## Development Tools

- Visual Studio Code
- Android Studio
- Git
- GitHub
- Figma

---

# Project Structure

```
SignaLink/
│
├── ai_model/
├── dataset/
├── documentation/
├── figma/
├── flutter_app/
├── poster/
├── report/
├── screenshots/
├── testing/
└── README.md
```

---

# System Architecture

```
User
  │
  ▼
Camera
  │
  ▼
Flutter Application
  │
  ▼
TensorFlow Lite Model
  │
  ▼
Gesture Classification
  │
  ▼
Predicted Letter
  │
  ▼
Text Output
```

---

# Development Methodology

This project follows an Agile development approach.

Development is divided into several sprints:

- Sprint 1 — Project Setup
- Sprint 2 — Flutter UI
- Sprint 3 — AI Model Training
- Sprint 4 — Flutter + AI Integration
- Sprint 5 — Testing
- Sprint 6 — Evaluation
- Sprint 7 — Documentation

---

# Installation

## Prerequisites

- Flutter SDK
- Android Studio
- Visual Studio Code
- Python 3.x
- Git

---

## Clone Repository

```bash
git clone <repository-url>
```

---

## Flutter

```bash
cd flutter_app
flutter pub get
flutter run
```

---

## AI Model

Install Python dependencies inside the `ai_model` directory.

---

# Testing

The project will be evaluated based on:

- Recognition Accuracy
- Precision
- Recall
- Latency
- Offline Performance
- User Experience

Testing documentation will be stored inside the `testing` folder.

---

# Documentation

Project documentation can be found in:

- documentation/
- report/
- poster/

---

# License

This project is developed as part of a Final Year Bachelor's Degree Project at the University of Sunderland.

For academic purposes only.

---

# Author

**Khwa Nyo Thwe**

Bachelor of Computer Science

University of Sunderland
