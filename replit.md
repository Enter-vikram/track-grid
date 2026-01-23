# Track Grid

A Flutter web application for tracking daily activities, screen time, and fitness.

## Overview

Track Grid is a dashboard application that displays:
- Today's summary with fitness and screen time stats
- Year overview grid showing daily activity
- App usage breakdown
- Spotify integration placeholder

## Project Architecture

```
lib/
├── main.dart          # Main app entry point and dashboard
├── core/              # Core utilities
├── data/              # Fake data generators
├── models/            # Data models (DaySummary)
├── onboarding/        # Onboarding screens
├── pages/             # Page components
├── permissions/       # Permission handling
├── services/          # App services
└── widgets/           # Reusable widgets
```

## Tech Stack

- **Framework**: Flutter 3.32.0
- **Platform**: Web
- **Dart SDK**: ^3.8.0

## Running the Project

Development workflow serves pre-built static files:
```
simple-http-server -p 5000 -i build/web
```

To rebuild after code changes:
```
flutter build web --release --base-href=/
```

## Dependencies

- flutter SDK
- cupertino_icons: ^1.0.8
- permission_handler: ^11.3.1
- shared_preferences: ^2.2.3

## Deployment

Configured for static deployment serving `build/web` directory.

## Recent Changes

- 2026-01-23: Initial setup for Replit environment
  - Updated SDK constraint to ^3.8.0 for compatibility
  - Fixed dart:io usage for web compatibility in usage_access_permission.dart
  - Built release web version
  - Configured static file server workflow on port 5000
  - Configured static deployment
