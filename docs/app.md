# App overview

## What this folder does
The Flutter app is the product surface for SignaLink: it hosts the camera-based recognition flow, navigation, theme/state management, and the user-facing screens that present results and history.

## Main files
- main.dart: app entrypoint that boots the Riverpod provider scope.
- app.dart: root Material app setup, theming, routing, and global scroll behavior.
- core/routes/app_routes.dart: central route definitions and transition helpers.

## Key classes/functions
- SignaLinkApp: sets the app theme and initial route, acting as the top-level shell.
- AppRoutes: provides a single routing authority so screens and navigation stay consistent.

## Connections to other folders
The app shell connects to the screens, providers, and services folders; screen navigation ultimately reaches the recognition pipeline in the services layer.
