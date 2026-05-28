# TOGA — AIRMAN Aeronautics Flutter Assessment

AI-powered pilot learning and training app for cadets.

## Tech Stack
- Flutter + Dart
- Riverpod (StateNotifierProvider)
- GoRouter
- Hive (local storage)
- Dio (HTTP client, mock)
- flutter_secure_storage (JWT mock)

## State Management
Riverpod with StateNotifierProvider for async data, StateProvider 
for UI state, and derived Provider for filtered lists.

## Folder Structure
Feature-based: each feature has data/models, presentation/screens, 
and providers. Shared widgets and services live in lib/shared/.

## Setup & Run
```bash
git clone <your-repo-url>
cd airman_toga_assessment
flutter pub get
flutter run
```

## Run Tests
```bash
flutter test
```

## Mock Login
Email: arjun@airman.aero  
Password: mock1234  
Or tap the quick-select profile card.

## Screens
1. Login — mock profile selector + form
2. Dashboard — progress, upcoming flight, quick nav
3. Study Subjects — search, filter, progress cards
4. Subject Detail — chapters, toggle completion, quiz score
5. Offline Notes — create, sync simulation, retry
6. Logbook — flight hours, recent entries
7. Notifications — read/unread, filter, mark all read

## Local Storage
Hive boxes: study_notes, session, notifications.  
Notes persist after app restart. Sync status survives restart.

## API Readiness
All services use mock async calls structured for real FastAPI 
integration. See docs/api-readiness.md for endpoint mapping.

## Known Limitations
See docs/known-limitations.md