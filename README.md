# ChargeSpot

![Flutter](https://img.shields.io/badge/Flutter-Web-02569B?logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-3.10%2B-0175C2?logo=dart&logoColor=white)
![Mode](https://img.shields.io/badge/Mode-Local%20Demo-16A36A)

**A Smart EV Charging Station Locator and Booking System**

ChargeSpot is a responsive Flutter web application for exploring electric-vehicle charging stations, booking charging time slots, and managing station and charger information through separate Driver and Administrator experiences.

> **Project status:** University software engineering project release. The current app runs with in-memory demo data. External authentication, database, maps, payments, and charger hardware are not connected.

## Table of Contents

- [Project Overview](#project-overview)
- [Key Features](#key-features)
- [Technologies Used](#technologies-used)
- [System Architecture](#system-architecture)
- [Project Structure](#project-structure)
- [Team Members](#team-members)
- [Getting Started](#getting-started)
- [Demo Accounts](#demo-accounts)
- [Configuration](#configuration)
- [Important Notes and Limitations](#important-notes-and-limitations)
- [Future Improvements](#future-improvements)

## Project Overview

ChargeSpot demonstrates how drivers and charging-network administrators can use one application for common EV charging workflows.

| User | Purpose |
| --- | --- |
| **Driver** | Browse nearby demo stations, inspect chargers, reserve a slot, try a simulated payment and charging session, and manage a demo driver profile. |
| **Administrator** | Review demo platform metrics and manage sample stations, chargers, reservations, charger statuses, and administrator profile information. |

The application opens at a role-selection screen. Choosing a role opens its authentication experience; administrator access is checked against the documented demo credentials.

## Key Features

### Driver experience

- Driver login, local demo registration form, and demo password-reset confirmation.
- Responsive dashboard with sample stations, reservation summary, and session statistics.
- Station search by station name or address, connector-type filtering, and an availability-only filter.
- Station details with sample charger ports, connector types, charging types, prices, and statuses.
- Booking flow with charger, date, and time selection.
- In-memory duplicate-slot validation for the same charger, date, and time.
- Reservation list with upcoming, completed, and cancelled categories; upcoming demo reservations can be modified or cancelled.
- Clearly labeled simulated payment confirmation; no card information is requested or stored.
- Simulated check-in and session completion, with demo energy and cost entries in the session history.
- Editable demo driver name and vehicle/plate details.

### Administrator experience

- Responsive administrator navigation and dashboard with sample station, charger, session, revenue, utilization, and reservation figures.
- Station management with sample-data add, edit, search, and delete actions.
- Charger management with sample-data add/edit and status, connector, station, and charging-type selection.
- User management screen showing the sample driver profile and a demo account-status toggle.
- Reservation list with search by booking reference or charger and demo payment/reservation statuses.
- Charger monitoring with manually changeable **simulated** status values.
- Reports page with illustrative charts and summary cards.
- Administrator profile editing and sign-out.

### Implemented vs. simulated

| Area | Current implementation |
| --- | --- |
| UI, navigation, and responsive layouts | Implemented in Flutter. |
| Sample stations, chargers, reservations, and sessions | In-memory demo data; changes are not persisted between app launches. |
| Administrator user management | One sample driver profile and a UI-only account-status toggle; not connected to stored user accounts. |
| Driver authentication and password reset | Form-based demo flow only; no real user accounts or password reset service. |
| Administrator role check | Checks the fixed demo email and password in the client. This is for demonstration, not production security. |
| Booking conflict check | In-memory exact charger/date/time check; not a distributed or persistent booking guarantee. |
| Payments and charger/IoT status | Simulated only. |
| Map | Placeholder message; Google Maps is not integrated. |
| Supabase | A starter SQL schema and RLS policies are provided, but the Flutter application does not connect to Supabase. |
| Report export | Demo notification only; no report file is generated. |

## Technologies Used

| Technology / tool | Use in this project |
| --- | --- |
| [Flutter](https://flutter.dev/) | UI framework; the project is configured for the web platform. |
| [Dart](https://dart.dev/) | Application language; `pubspec.yaml` requires Dart `^3.10.7`. |
| Material 3 | Flutter design system and built-in UI components. |
| `cupertino_icons` | Icon package declared in `pubspec.yaml`. |
| `flutter_test` | Widget test dependency. |
| `flutter_lints` | Dart/Flutter lint rules. |
| SQL (PostgreSQL/Supabase-oriented) | Supplemental schema and row-level-security policies in `supabase/schema.sql`; not currently connected to the app. |

The project does **not** currently use React, TypeScript, Vite, Tailwind CSS, a Supabase Flutter SDK, or a Google Maps package.

## System Architecture

The source is organized around a three-tier separation. The current demo keeps its business state in memory; a production data repository and external service integrations remain future work.

```mermaid
flowchart TD
    P[Presentation Layer<br/>Flutter screens and widgets]
    A[Application Layer<br/>AppStore and demo workflows]
    D[Data Layer<br/>Domain models and in-memory sample data]
    SQL[Supabase SQL schema<br/>Prepared separately; not connected]
    P --> A --> D
    SQL -. future integration .-> D
```

### Presentation Layer

`lib/presentation/` contains role selection, authentication screens, the driver and administrator application shells, dashboards, forms, and other UI components. It calls application-layer state and workflow methods rather than issuing database requests.

### Application Layer

`lib/application/services/app_store.dart` contains the `AppStore`, which holds demo state and operations used by the UI. Examples include role selection, local authentication flow state, station and charger updates, reservation validation, and session/reservation updates.

### Data Layer

`lib/data/models/models.dart` defines the station, charger, reservation, charging-session, role, and status types. Sample records are currently stored in lists in `AppStore`; there are no repository implementations or database client in the current Flutter source.

The `supabase/schema.sql` file is a separate database-design artifact with tables, constraints, and RLS policies. It does not by itself connect the Flutter app to Supabase.

## Project Structure

```text
ChargeSpot/
├── lib/
│   ├── application/
│   │   └── services/
│   │       └── app_store.dart       # In-memory app state and demo workflows
│   ├── core/
│   │   └── theme/
│   │       └── app_theme.dart       # Shared colors and Material theme
│   ├── data/
│   │   └── models/
│   │       └── models.dart          # Station, charger, booking, and session types
│   ├── presentation/
│   │   ├── admin/
│   │   │   └── admin_shell.dart     # Admin navigation and screens
│   │   ├── auth/
│   │   │   └── auth_pages.dart      # Driver/admin authentication UI
│   │   ├── driver/
│   │   │   └── driver_shell.dart    # Driver navigation and screens
│   │   └── role_selection_page.dart # Initial role-selection screen
├── supabase/
│   └── schema.sql                   # Optional database schema and RLS policies
├── test/
│   └── widget_test.dart             # Role-selection startup test
├── web/                             # Flutter web entry point and icons
├── analysis_options.yaml            # Dart analyzer/lint configuration
├── pubspec.yaml                     # Dart package and dependency manifest
├── pubspec.lock                     # Resolved dependency versions
└── README.md
```

Generated build output and dependency caches such as `build/` and `.dart_tool/` are not source folders and are excluded from this overview.

## Team Members

- Dema Alkhalifah
- Shumokh Alowaisheq
- Ola Alahmar
- Tasnim Alburini
- Sofanah Al-Amri
- Alanoud Alotaibi

## Getting Started

### Prerequisites

- Flutter SDK with Dart **3.10.7 or later within the `^3.10.7` constraint**.
- Google Chrome installed for `flutter run -d chrome`.
- Git, if cloning the project from a repository.

Check your local Flutter and Dart installations:

```powershell
flutter --version
dart --version
```

### Install dependencies

From the project root:

```powershell
flutter pub get
```

### Run the web application

```powershell
flutter run -d chrome
```

For static analysis, tests, and a production web build:

```powershell
flutter analyze
flutter test
flutter build web
```

The production web output is generated under `build/web/`.

## Demo Accounts

### Administrator

```text
Email:    admin@chargespot.com
Password: admin123
```

These fixed client-side credentials are **for testing and demonstration only**. Do not use them for a deployed or production system.

### Driver

Select **I'm a Driver**. For the demo sign-in, enter an email containing `@` and a password of at least six characters. To try the registration form, choose **Create an account**, provide a name, email, password, and matching confirmation, then submit. The demo does not create or persist a real account; the entered email and name are used for the current app session.

## Configuration

### Current demo mode

The app starts with sample records held in memory. It does not require configuration or secrets to run. Changes made to sample stations, chargers, reservations, and profiles are not persisted across browser reloads or launches.

### Supabase (not connected yet)

`supabase/schema.sql` contains a starter relational schema, constraints, and row-level-security policies. To use it as the foundation for a future integration:

1. Create a Supabase project.
2. Review and apply `supabase/schema.sql` in the project’s SQL editor.
3. Add a Supabase client dependency and implement data repositories and authentication integration in the Flutter project.
4. Configure project URL and publishable/anon key through an appropriate deployment-time mechanism; never place a service-role key or other private secret in client code.
5. Replace the local demo authentication and in-memory state with authenticated, repository-backed operations, and verify authorization on the server.

Applying the SQL file alone does not enable Supabase connectivity in this application.

### Google Maps (not integrated)

The station discovery page currently shows a placeholder message for map view. There is no Google Maps dependency or map API-key configuration in the current source.

## Important Notes and Limitations

- This is a local demo, not a production-ready booking or account system.
- Demo users, stations, chargers, bookings, and sessions are not persisted.
- Administrator credentials are checked in client-side code and must not be treated as secure authorization.
- The booking availability check is local and only checks an exact charger/date/time match; it cannot prevent conflicts across multiple clients or overlapping time ranges.
- Payments are simulated. No real payment provider is connected and no card details are collected.
- Charger statuses and charging-session check-in/completion are simulated; no physical chargers or IoT sensors are connected.
- Map markers are not displayed because there is no map integration.
- Dashboard charts, some statistics, and report values are illustrative demo data. The report export control currently shows a demo notification rather than downloading a report.
- `supabase/schema.sql` is a database design artifact and has not been wired into Flutter.

## Future Improvements

The following are potential next steps and are **not implemented in the current release**:

- Connect Supabase authentication and repositories, then persist application data with server-enforced role authorization and RLS.
- Add robust transactional booking and overlapping-slot conflict prevention.
- Integrate a production payment provider using tokenized payment methods and server-side verification.
- Integrate Google Maps with configured keys and real geocoded station data.
- Connect charger hardware/IoT status feeds and distinguish live telemetry from cached or simulated status.
- Implement real report generation/export and populate analytics from persisted data.
- Add broader automated tests for authentication, booking conflicts, CRUD flows, and responsive layouts.
