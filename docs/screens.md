# Screens

## What this folder does
The screens folder contains the app’s user-facing flow: onboarding, home, recognition, history, settings, and supporting information views.

## Main files
- home/home_screen.dart: landing screen with feature tiles and summary stats.
- recognition/recognition_screen.dart: live camera UI, throttled inference loop, and sustained-confidence capture gate.
- history/history_screen.dart: displays previously saved recognitions.
- settings/settings_screen.dart: exposes preferences and app configuration options.
- loading_ai/loading_ai_screen.dart: loading state shown while the model is initialized.

## Key classes/functions
- RecognitionScreen: owns the camera controller, manages inference timing, and decides when a stable prediction should be saved.
- HomeScreen: presents the main app entry points and dashboard stats drawn from the history providers.
- HistoryScreen and SettingsScreen: present persisted state and user preferences in a simple screen-based workflow.

## Connections to other folders
Screens use providers from the providers folder for state and services from the services folder for camera and model interaction; route definitions in the app shell connect this flow together.
