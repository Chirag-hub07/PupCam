# 🐶 AeroFleet PupCam — Flutter App

Smart Dashcam Companion · Frontend-only build

## Quick Start

```bash
# 1. Install dependencies
flutter pub get

# 2. Run on connected device / emulator
flutter run
```

## 📁 Project Structure

```
lib/
├── main.dart                  ← App entry point, Provider setup
├── theme.dart                 ← All colours (C.primary etc.) & AppTheme
├── models.dart                ← Data models + seed data
├── providers/
│   ├── auth_provider.dart     ← Login / logout state
│   ├── home_provider.dart     ← Pup mood cycling, quick actions
│   ├── recordings_provider.dart
│   ├── trips_provider.dart
│   ├── alerts_provider.dart
│   └── profile_provider.dart  ← All settings state
└── screens/
    ├── login_screen.dart      ← Animated road bg, pup face, form
    ├── main_shell.dart        ← Static bottom nav (5 tabs)
    ├── home_screen.dart       ← Live cam, pup mood, safety ring
    ├── recordings_screen.dart ← Tabs, search, clip cards, more-options sheet
    ├── trips_screen.dart      ← Tabs, trip cards, trip detail sheet
    ├── alerts_screen.dart     ← Tabs, swipe-to-dismiss, mark read
    └── profile_screen.dart    ← Full settings, pickers, password, logout
```

## 📹 Camera Preview (Sample Video)

Place your sample driving video at:

```
assets/video/sample_drive.mp4
```

The app automatically uses it as a looping video on the Home screen.
If the file is missing, an animated scan-line feed is shown as fallback.

## 🔌 Backend Integration Later

Each provider has clearly marked `// TODO: replace with real API call` comments.
Replace those with your HTTP calls (e.g. `http` or `dio` package) when your
backend is ready. No other code changes needed.

## Dependencies

| Package | Purpose |
|---|---|
| `provider ^6.1.2` | State management |
| `video_player ^2.8.6` | Camera feed looping video |
| `google_fonts ^6.2.1` | Poppins font |
| `intl ^0.19.0` | Date formatting |

## Colour Reference

| Name | Hex | Usage |
|---|---|---|
| `C.primary` | `#4CAF50` | Buttons, active states, accents |
| `C.priDark` | `#388E3C` | Gradient darken |
| `C.gold` | `#B9925A` | Secondary accent |
| `C.goldLight` | `#FFD700` | Stars, badges |
| `C.red` | `#EF5350` | Alerts, errors, logout |
| `C.blue` | `#29B6F6` | Info, distance stats |
| `C.amber` | `#FFC107` | Warnings, duration |
| `C.bg` | `#0D0F0D` | Page background |
| `C.surface` | `#161B16` | Cards |

## Screen Flow

```
LoginScreen
    │  (tap LOGIN or Continue with Google)
    ▼
MainShell  ←──────────────── static bottom nav ─────────────────►
  │           │              │              │              │
HomeScreen  RecordingsScreen TripsScreen AlertsScreen ProfileScreen
```
