# Models

## What this folder does
The models folder contains the app-facing data structures used by providers and UI widgets, such as recognition results, history entries, and captured-frame snapshots.

## Main files
- captured_frame.dart: model for a saved capture with the letter, confidence, image bytes, and timestamp.
- history_entry.dart: model for a history record created from a recognized gesture.
- settings_models.dart: models for sensitivity and other settings state used by the settings UI.

## Key classes/functions
- CapturedFrame and HistoryEntry are lightweight data containers used by providers and screen widgets.
- Settings models define the threshold and preference payloads the settings screen reads and writes.

## Connections to other folders
These models are consumed by the providers layer and surfaced by screens; they are not the inference engine themselves.
