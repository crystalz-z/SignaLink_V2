# Providers

## What this folder does
This folder holds Riverpod state for recognition results, history, saved frames, settings, and theme. It keeps the UI reactive while separating runtime state from screen widgets.

## Main files
- recognition_provider.dart: current live prediction state, pause state, and error handling for the recognition flow.
- history_provider.dart: stores recognition history and derived daily stats.
- captured_frames_provider.dart: stores the thumbnails captured during live recognition.
- settings_provider.dart: application settings such as sensitivity and user preferences.
- theme_provider.dart: theme mode state.

## Key classes/functions
- RecognitionNotifier: updates the active prediction and error state as inference results arrive.
- HistoryNotifier and CapturedFramesNotifier: append new entries and expose them to the UI in a consistent order.
- Derived providers such as todayCountProvider and todayAverageAccuracyProvider compute simple summary views from history.

## Connections to other folders
Providers are consumed by screens and updated by the recognition service layer, especially during live recognition and capture events.
