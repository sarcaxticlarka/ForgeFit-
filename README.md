# ForgeFit ⚡️

ForgeFit is a modern, ultra-premium, dark-themed workout tracking and fitness planning application built with Flutter. It features high-fidelity visual cards, custom half-gauge progress dials, and seamless cloud synchronization powered by **Neon PostgreSQL**.

---
## 📱 UI Screenshots

### Home Dashboard
 ![alt text](<assets/Screenshot 2026-07-05 at 12.42.11 PM.png>)

### Workouts & Routines
 ![alt text](<assets/Screenshot 2026-07-05 at 12.43.08 PM.png>)
![alt text](<assets/Screenshot 2026-07-05 at 12.43.20 PM.png>)
### Progress & Analytics
![alt text](<assets/Screenshot 2026-07-05 at 12.43.41 PM.png>)


![alt text](<assets/Screenshot 2026-07-05 at 12.43.50 PM.png>)
### ForgeAI Coach Chat
![alt text](<assets/Screenshot 2026-07-05 at 12.45.55 PM.png>)
---
## ✨ Features

- **🚀 Cloud Sync (Neon PostgreSQL)**: Seamlessly persists and loads routines, logs, and body metrics directly from a cloud PostgreSQL database on native platforms.
- **📱 Web Offline-First Fallback**: Supports local storage persistence (`SharedPreferences`) on Web platforms (Chrome) to work around web socket constraints, ensuring your data is saved and loaded instantly.
- **🤖 ForgeAI Coach (Groq Integration)**:
  - Powered by the ultra-fast **Llama-3 model** (`llama3-8b-8192`) on Groq.
  - Ingests active routines and Navy-formula weight/body fat telemetry to provide personalized coaching.
  - Locked down with system prompt safety guards to strictly discuss health, workouts, and nutrition (declines coding, math, and unrelated questions).
- **👤 Dynamic Profile Name**: Custom user name settings (loaded and persisted via `SharedPreferences`), editable directly by tapping the dashboard welcome greeting.
- **📅 Custom Routine Planner**: Design custom workout routines (e.g., Push/Pull/Legs) and schedule them for specific days.
- **📊 Analytics & Progress Tracking**:
  - Semicircular progress half-gauge dial tracking today's session goals.
  - Grid metrics cards detailing daily steps, calories, heart rate, and hydration volume.
  - Body transformation tracker with automated body fat estimations.
- **⚖️ Smart U.S. Navy Body Fat Calculator**: Automatically calculates your body fat percentage using neck, waist, height, and gender metrics.
- **🔔 Smart Reminders**: Configurable daily local notifications to keep you consistent.
- **💾 Automated Data Backup & Recovery**:
  - **Comprehensive Scope**: Packages the SQLite database, app settings (`SharedPreferences`), and custom uploaded images into a single `.bak` archive.
  - **Rolling Backups**: Keeps only the two most recent backup files, clean-deleting older logs to conserve storage.
  - **Atomic Recovery**: Restores data using a Copy-then-Swap rollback safety net, ensuring database integrity.
  - **Background Automation**: Schedules automated backups every 14 days using background tasks that only trigger when the device is charging and battery is healthy.

---

## 🛠️ Tech Stack & Packages

- **Framework**: [Flutter](https://flutter.dev)
- **Database**: [PostgreSQL](https://postgresql.org) via [Neon Serverless](https://neon.tech)
- **State Management**: [Provider](https://pub.dev/packages/provider)
- **Charts**: [FL Chart](https://pub.dev/packages/fl_chart)
- **Fonts**: [Google Fonts (Poppins & Inter)](https://fonts.google.com)
- **Storage Fallback**: [Shared Preferences](https://pub.dev/packages/shared_preferences)
- **Notifications**: [Flutter Local Notifications](https://pub.dev/packages/flutter_local_notifications)
- **API Client**: [Http](https://pub.dev/packages/http)

---

## 🚀 Getting Started

### Prerequisites

- Flutter SDK Installed (Ensure it's configured in your PATH)
- A Target Device (iOS Simulator/Device, Android Emulator/Device, macOS Desktop, or Chrome for Web)

### Setup & Installation

1. **Install Dependencies**:
   Run the following command to download the packages:
   ```bash
   flutter pub get
   ```

2. **Run the Project**:
   To launch the application in development mode:
   ```bash
   # Run on Chrome (using local web storage fallback)
   flutter run -d chrome

   # Run on a native device/emulator (connecting directly to Neon Postgres)
   flutter run
   ```

---

## 📂 Database Schema

ForgeFit initializes the following PostgreSQL tables automatically on native app startup:

- `routines`: Stores routine names, schedules, and creation dates.
- `user_exercises`: Stores custom exercises created by the user.
- `routine_exercises`: Junction table connecting routines to exercises with ordering.
- `sessions`: Logs workout session start and end times.
- `sets`: Logs weight, repetitions, timestamps, and completion state for each set.
- `body_measurements`: Tracks weight, neck, waist, hips, height, body fat, and override statuses.