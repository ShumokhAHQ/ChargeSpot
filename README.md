# ChargeSpot

[![Flutter Web](https://img.shields.io/badge/Flutter-Web-02569B?logo=flutter&logoColor=white)](https://flutter.dev/multi-platform/web)
[![Dart 3.10+](https://img.shields.io/badge/Dart-3.10%2B-0175C2?logo=dart&logoColor=white)](https://dart.dev/)
[![Firebase Hosting](https://img.shields.io/badge/Firebase-Hosting-FFCA28?logo=firebase&logoColor=black)](https://firebase.google.com/docs/hosting)
[![Live Demo](https://img.shields.io/badge/Live-Demo-16A36A)](https://chargespot-85611.web.app/)

ChargeSpot is a responsive Flutter web application for locating EV charging stations, booking charging time slots, and managing charging-network data through separate Driver and Administrator experiences.      

## Features

### Driver

- Role-based navigation and demo authentication.
- Station search, connector filtering, availability filtering, and station details.
- Charger, date, and time selection for reservations.
- Reservation viewing, modification, cancellation, and simulated payment.
- Simulated check-in, charging-session completion, and session history.
- Editable demo driver and vehicle information.

### Administrator

- Dashboard with station, charger, reservation, revenue, utilization, and session metrics.
- Add, edit, search, and delete sample stations and chargers.
- User, reservation, charger-monitoring, and report-management views.
- Editable administrator profile and sign-out.

## Technologies

- Flutter Web
- Dart 3.10+
- Material 3
- `cupertino_icons`
- `flutter_test`
- `flutter_lints`

The app uses in-memory sample data. Supabase SQL schema files and Firebase Hosting configuration are present, but Supabase is not connected to the Flutter application.

## Architecture

The source is organized into presentation, application, core, and data layers:

```text
Presentation -> Application Services -> In-Memory Data
     |                  |
  Flutter UI        AppStore
```

- `lib/presentation/` contains role selection, authentication, driver, and administrator UI.
- `lib/application/services/app_store.dart` manages demo state and workflows.
- `lib/data/models/models.dart` defines stations, chargers, reservations, and charging sessions.
- `lib/core/theme/app_theme.dart` contains the shared theme.
- `supabase/schema.sql` provides a starter database schema and row-level-security policies without a Flutter integration.

## Project Structure

```text
ChargeSpot/
├── lib/
│   ├── application/services/app_store.dart
│   ├── core/theme/app_theme.dart
│   ├── data/models/models.dart
│   ├── presentation/
│   │   ├── admin/admin_shell.dart
│   │   ├── auth/auth_pages.dart
│   │   ├── driver/driver_shell.dart
│   │   └── role_selection_page.dart
│   └── main.dart
├── .github/workflows/
│   ├── firebase-hosting-merge.yml
│   └── firebase-hosting-pull-request.yml
├── supabase/schema.sql
├── test/widget_test.dart
├── web/
├── firebase.json
├── pubspec.yaml
├── pubspec.lock
└── README.md
```

## Getting Started

### Prerequisites

- Flutter SDK
- Dart 3.10.7 or later within the project constraint
- Google Chrome

### Run locally

```powershell
flutter pub get
flutter run -d chrome
```

### Test and build

```powershell
flutter analyze
flutter test
flutter build web
```

## Demo Accounts

### Administrator

```text
Email:    admin@chargespot.com
Password: admin123
```

The credentials are fixed client-side demo credentials and are not production authentication.

### Driver

Choose **I'm a Driver**, then use the demo sign-in or registration form. Sign-in requires an email containing `@` and a password of at least six characters. Demo accounts are not persisted.

## Project Status

This repository is a university software engineering project release and is a live demo.

**Live Demo:** [https://chargespot-85611.web.app/](https://chargespot-85611.web.app/)

- Stations, chargers, reservations, and profiles use in-memory demo data.
- Authentication and password reset are demo flows only.
- Payments and charging sessions are simulated.
- No real charger hardware or IoT integration is connected.
- External maps, database authentication, and payment services are not connected.
- Firebase Hosting serves the `build/web` output.
- `.github/workflows/` contains Firebase Hosting deployment workflows for pull requests and live merges to `main`.
- `firebase.json` uses `build/web` as the public directory and rewrites routes to `index.html`.

## Team Members

- Dema Alkhalifah
- Shumokh Alowaisheq
- Alanoud Alotaibi
- Ola Alahmar
- Sofanah Al-Amri
- Tasnim Alburini
