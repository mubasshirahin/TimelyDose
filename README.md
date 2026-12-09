<div align="center">

<img src="assets/mainIconRed.svg" alt="TimelyDose logo" width="120" />

# TimelyDose

**Daily medicine reminders, dose tracking and symptom notes in one Flutter app.**

TimelyDose is for anyone who takes medicine every day and wants help remembering it.
Add a medicine with its dose time and course length, get a reminder at that time every day,
tick it off when you take it, and follow your progress on a calendar.

<p>
  <img src="https://img.shields.io/badge/Flutter-3.32+-53161D?style=for-the-badge&logo=flutter&logoColor=FFFBF0" alt="Flutter 3.32+" />
  <img src="https://img.shields.io/badge/Dart-3.8-53161D?style=for-the-badge&logo=dart&logoColor=FFFBF0" alt="Dart 3.8" />
  <img src="https://img.shields.io/badge/Android-API_23+-53161D?style=for-the-badge&logo=android&logoColor=FFFBF0" alt="Android API 23+" />
  <img src="https://img.shields.io/badge/Material-Design-53161D?style=for-the-badge&logo=materialdesign&logoColor=FFFBF0" alt="Material Design" />
  <br />
  <img src="https://img.shields.io/badge/Firebase_Auth-Email-8A3B44?style=for-the-badge&logo=firebase&logoColor=FFFBF0" alt="Firebase Auth" />
  <img src="https://img.shields.io/badge/Cloud_Firestore-NoSQL-8A3B44?style=for-the-badge&logo=firebase&logoColor=FFFBF0" alt="Cloud Firestore" />
  <img src="https://img.shields.io/badge/Awesome_Notifications-Reminders-8A3B44?style=for-the-badge&logo=googlemessages&logoColor=FFFBF0" alt="Awesome Notifications" />
  <img src="https://img.shields.io/badge/GitHub_Actions-CI%2FCD-8A3B44?style=for-the-badge&logo=githubactions&logoColor=FFFBF0" alt="GitHub Actions" />
</p>

<p>
  <a href="https://github.com/mubasshirahin/TimelyDose/actions/workflows/ci-cd.yml"><img src="https://img.shields.io/github/actions/workflow/status/mubasshirahin/TimelyDose/ci-cd.yml?branch=main&label=CI%2FCD&style=flat-square" alt="CI/CD status" /></a>
  <img src="https://img.shields.io/github/last-commit/mubasshirahin/TimelyDose?style=flat-square" alt="Last commit" />
  <img src="https://img.shields.io/github/repo-size/mubasshirahin/TimelyDose?style=flat-square" alt="Repo size" />
</p>

[About](#about) · [Features](#features) · [Design docs](#design-documentation) · [Tech stack](#tech-stack) · [Architecture](#architecture) · [Getting started](#getting-started) · [Data model](#data-access-overview) · [CI/CD](#cicd)

</div>

---

## About

Missing a dose, or taking the same dose twice, is one of the most common problems for people on daily medication. This is especially true for anyone juggling several medicines at different times of the day. Paper charts get lost, and generic alarm apps don't know when a course of treatment ends.

**TimelyDose** keeps the whole routine in one place. You add each medicine with its quantity, the number of days to take it and the time of day. The app schedules a repeating daily reminder for that time. When you tick a medicine as taken, it is crossed out for the day, recorded in your history, and its remaining quantity and days go down by one. When the course is finished the medicine is removed and its reminder is cancelled.

### Who it's for

| | Person on daily medication |
| --- | --- |
| **Who** | Anyone managing their own medicines: long-term treatment, a short antibiotic course or daily vitamins |
| **Sign-up** | Username, any valid email address and a password |
| **Can do** | Add and remove medicines, get daily reminders, mark doses as taken, see progress and history, keep symptom notes, edit the profile |

> [!IMPORTANT]
> **Every account only sees its own data.** All medicines, dose history and symptom notes are stored under `users/{uid}` in Cloud Firestore, and the app always reads and writes through the signed-in user's ID. Reminders are scheduled **on the device**, so they also work offline once they are set.

> [!NOTE]
> TimelyDose is a reminder and tracking tool. It does not give medical advice, and doses should always follow a doctor's or pharmacist's instructions.

## Features

<table>
<tr>
<td width="50%" valign="top">

### Medicines and reminders
- **Add a medicine** from a bottom sheet with its name, quantity, duration in days and a time picker
- **Daily reminders** at the chosen time on a high-importance notification channel, repeated every day
- **Mark as taken** with one tap: the medicine is crossed out until midnight
- **Automatic course end**: when the quantity or the days run out, the medicine is deleted and its reminder is cancelled
- **Delete** a medicine at any time, which also cancels its reminder

</td>
<td width="50%" valign="top">

### Progress and symptoms
- **Progress calendar** with a green dot on every day you took a medicine
- **Day details**: tap a marked day to see which medicines you took and when
- **Course progress bars** for each medicine, based on days completed out of the original duration
- **Symptom notes** with a title, details and the time they were written
- **Delete with confirmation**: long-press a symptom to remove it

</td>
</tr>
<tr>
<td width="50%" valign="top">

### Account
- **Email and password sign-up and sign-in** with Firebase Authentication
- **Sign-up checks**: all fields required, email format, matching passwords
- **Forgot password** sends a Firebase reset email
- **Remember me** fills in the login form next time
- **Profile page** to view the email and edit the username

</td>
<td width="50%" valign="top">

### Experience
- **Animated intro**: tap the logo and it zooms in, then fades into the login screen
- **Consistent maroon and cream theme** (`#53161D` / `#FFFBF0`) with custom SVG icons
- **Bottom navigation** for Home, Progress and Symptoms, plus a side drawer for Profile and Log out
- **Live updates**: every list is a Firestore stream, so changes appear immediately
- **Custom launcher icon and splash screen** generated with `flutter_launcher_icons` and `flutter_native_splash`

</td>
</tr>
</table>

## Design documentation

The [`docs/`](docs/README.md) folder contains the full software engineering documentation. Every diagram is written in Mermaid, so GitHub renders it inline, and each one is based on the real code.

| | Document | Highlights |
| --- | --- | --- |
| 📋 | [Requirements (SRS)](docs/01-requirements.md) | 20 functional and 8 non-functional requirements, 10 business rules |
| 🎭 | [Use cases](docs/02-use-cases.md) | Use case diagram, detailed specifications, user stories |
| 🗄️ | [Database design](docs/03-database-design.md) | **ERD** of the Firestore collections, data dictionary, normalization, indexes |
| 🧩 | [UML diagrams](docs/04-uml-diagrams.md) | **Class**, **sequence** (×5), **activity** (×2), **state machine** (×3) |
| 🔀 | [Data flow diagrams](docs/05-data-flow-diagrams.md) | DFD Level 0, 1 and 2 |
| 🏗️ | [Architecture](docs/06-architecture.md) | Layered architecture, **component** and **deployment** diagrams, CI/CD, security, access matrix |
| 🔌 | [Data access reference](docs/07-api-reference.md) | Every Firebase Auth call and Firestore query, by screen |
| 🧪 | [Testing and plan](docs/08-testing-and-project-plan.md) | Test cases, traceability matrix, **Gantt chart**, known issues, future work |

<details>
<summary><b>Preview: Firestore data model</b></summary>

```mermaid
erDiagram
    USER ||--o{ MEDICATION : "schedules"
    USER ||--o{ DOSE_LOG : "records"
    USER ||--o{ SYMPTOM : "writes"
    MEDICATION ||--o{ DOSE_LOG : "logged as"
    USER {
        string uid PK
        string username
        string email
        timestamp createdAt
    }
    MEDICATION {
        string id PK
        string name
        int quantity
        int duration
        int originalDuration
        string time
        string lastTakenDate
        timestamp createdAt
    }
    DOSE_LOG {
        string id PK
        string medicationId FK
        string name
        timestamp takenAt
    }
    SYMPTOM {
        string id PK
        string title
        string note
        string time
        timestamp createdAt
    }
```

See the [full data dictionary →](docs/03-database-design.md)

</details>

<details>
<summary><b>Preview: marking a dose as taken</b></summary>

```mermaid
sequenceDiagram
    autonumber
    actor U as User
    participant H as Homepage
    participant S as MedicineService
    participant DB as Cloud Firestore
    participant N as NotificationService
    U->>H: Tick the checkbox
    H->>S: markAsTaken(id, quantity, duration)
    S->>DB: update lastTakenDate = today
    S->>DB: add medications_taken log
    alt quantity or duration reaches 0
        S->>DB: delete medication
        S->>N: cancel reminder
    else still in course
        S->>DB: update quantity / duration
    end
    DB-->>H: stream update, row crossed out
```

</details>

## Tech stack

| Layer | Technology |
| --- | --- |
| **App framework** | Flutter (Dart SDK `^3.8.1`), Material widgets, `flutter_svg` for icons |
| **Authentication** | Firebase Authentication (`firebase_auth`): email and password, password reset |
| **Database** | Cloud Firestore (`cloud_firestore`), with per-user sub-collections and real-time streams |
| **Reminders** | `awesome_notifications`: a `medicine_channel` channel and daily repeating `NotificationCalendar` schedules |
| **Calendar** | `table_calendar` for the progress view |
| **Local storage** | `shared_preferences` for the "Remember me" option |
| **Branding** | `flutter_launcher_icons`, `flutter_native_splash` |
| **Android build** | Gradle 8.12, Android Gradle Plugin 8.7.3, Kotlin 2.1, Java 11 target, core library desugaring, `minSdk 23` |
| **CI/CD** | GitHub Actions: analyze, test matrix, APK build, Firebase App Distribution |

## Architecture

```mermaid
flowchart TB
    subgraph Device["📱 Android device"]
        direction TB
        UI["Pages<br/>Intro · Login · Sign up · Home<br/>Progress · Symptoms · Profile"]
        SVC["Services<br/>MedicineService · NotificationService"]
        MOD["Model<br/>Medication"]
        LN["Awesome Notifications<br/>daily schedules"]
        SP[("SharedPreferences<br/>remember me")]
        UI --> SVC
        SVC --> MOD
        SVC --> LN
        UI --> SP
    end
    subgraph Firebase["☁️ Firebase project"]
        AUTH["Firebase Authentication"]
        FS[("Cloud Firestore<br/>users/{uid}/…")]
    end
    UI -- "sign in · sign up · reset" --> AUTH
    UI -- "streams · writes" --> FS
    SVC -- "dose updates" --> FS
```

The app talks to Firebase directly through the FlutterFire SDKs, so there is no custom backend. The screens read data with Firestore streams, and `MedicineService` holds the dose logic. Reminders are scheduled locally by `NotificationService`, so they fire even when the phone is offline.

## Getting started

### Prerequisites

- [Flutter](https://docs.flutter.dev/get-started/install) **3.32 or later** (Dart 3.8 or later)
- Android Studio with the Android SDK, and an emulator or a phone with API 23 or later
- Java 17 for Gradle
- Optional: your own [Firebase](https://console.firebase.google.com/) project, with the [FlutterFire CLI](https://firebase.google.com/docs/flutter/setup)

### 1. Clone the repository

```bash
git clone https://github.com/mubasshirahin/TimelyDose.git
cd TimelyDose
flutter pub get
```

### 2. Connect Firebase

The repository already contains `android/app/google-services.json` and `lib/firebase_options.dart` for the original TimelyDose Firebase project, so the Android app runs as it is.

To use your own Firebase project instead, enable **Email/Password** sign-in and **Cloud Firestore**, then run:

```bash
dart pub global activate flutterfire_cli
flutterfire configure
```

### 3. Run the app

```bash
flutter run            # on a connected Android device or emulator
```

On first launch, Android asks for notification permission. Allow it, or the reminders won't appear.

### Accounts

There are no shared demo accounts, because each user's data is private in Firebase. Tap **Create an account** on the login screen, then sign in with that email and password.

### Useful commands

| Task | Command |
| --- | --- |
| Static analysis | `flutter analyze` |
| Run tests | `flutter test` |
| Build a release APK | `flutter build apk --release` |
| Regenerate launcher icons | `dart run flutter_launcher_icons` |
| Regenerate the splash screen | `dart run flutter_native_splash:create` |

## Project structure

```text
TimelyDose/
├── lib/
│   ├── main.dart                     # Firebase + notification channel setup, routes
│   ├── firebase_options.dart         # FlutterFire configuration
│   ├── models/
│   │   ├── medication.dart           # Medication model (toMap / fromDoc)
│   │   ├── medicine_service.dart     # Mark as taken, delete, stream, schedule
│   │   └── notification_service.dart # Daily reminders with Awesome Notifications
│   └── pages/
│       ├── intro_page.dart           # Animated logo intro
│       ├── login.dart                # Sign in, remember me, forgot password
│       ├── signUp.dart               # Create an account
│       ├── homepage.dart             # Today's medicines, add button
│       ├── add_medicine.dart         # Add-medicine bottom sheet
│       ├── progress_page.dart        # Calendar + course progress bars
│       ├── symptoms_page.dart        # Symptom notes list
│       ├── add_symptoms.dart         # Add-symptom bottom sheet
│       ├── profile_page.dart         # Username and email
│       ├── bottom_navigation.dart    # Home · Progress · Symptoms
│       └── custom_drawer.dart        # Profile · Progress · Symptoms · Log out
├── assets/                           # SVG icons and the app logo
├── test/                             # Model and widget tests
├── android/ ios/ web/ macos/ windows/ # Platform runners
├── docs/                             # Design documentation (Mermaid)
└── .github/                          # CI/CD workflow, issue and PR templates
```

## Data access overview

TimelyDose has no REST API. The app calls Firebase directly, and every path is scoped to the signed-in user.

| Operation | Firebase call | Path | Used by |
| --- | --- | --- | --- |
| Sign up | `createUserWithEmailAndPassword` + `set` | `users/{uid}` | Sign up |
| Sign in | `signInWithEmailAndPassword` | Firebase Auth | Login |
| Reset password | `sendPasswordResetEmail` | Firebase Auth | Login |
| Load or edit username | `get` / `update` | `users/{uid}` | Home, Profile |
| Add medicine | `add` | `users/{uid}/medications` | Add medicine |
| List medicines | `orderBy(createdAt desc).snapshots()` | `users/{uid}/medications` | Home, Progress |
| Mark as taken | `update` / `delete` | `users/{uid}/medications/{id}` | Home |
| Log a dose | `add` | `users/{uid}/medications_taken` | Home |
| Dose history | `snapshots()`, `where(takenAt in day)` | `users/{uid}/medications_taken` | Progress |
| Symptom notes | `add` / `snapshots()` / `delete` | `users/{uid}/symptoms` | Symptoms |

The full reference is in [docs/07-api-reference.md](docs/07-api-reference.md).

## CI/CD

The [**CI/CD workflow**](.github/workflows/ci-cd.yml) runs on GitHub Actions:

```mermaid
flowchart LR
    P([push / pull request]) --> A[Analyze<br/>flutter analyze]
    P --> T[Test<br/>Flutter 3.32 / 3.35]
    P --> B[Build<br/>release APK]
    A --> G{main branch and<br/>DEPLOY_ENABLED?}
    T --> G
    B --> G
    G -- yes --> D[Firebase App Distribution<br/>to tester groups]
    G -- no --> S[Skip release]
```

| Stage | Runs on | What it does |
| --- | --- | --- |
| **CI: analyze** | Every push and pull request | Runs `flutter analyze` with the `flutter_lints` rule set. Errors fail the build |
| **CI: test** | Every push and pull request | Runs the model and widget tests on a Flutter 3.32 / 3.35 matrix |
| **CI: build** | Every push and pull request | Builds a release APK with Java 17 and uploads it as an artifact |
| **CD: distribute** | `main`, after all CI jobs pass | Reuses the CI APK and uploads it to Firebase App Distribution for the tester groups |

Releases are controlled by repository settings, not code. The CD job runs only when the repository variable `DEPLOY_ENABLED` is `true`, using the `FIREBASE_APP_ID` and `TESTER_GROUPS` variables and the `FIREBASE_SERVICE_ACCOUNT` secret. The key file is deleted at the end of the job, even if the upload fails.

> [!NOTE]
> No tester group is set up yet, so `DEPLOY_ENABLED` is off and the release stage is skipped. CI still runs on every change, and each run's APK can be downloaded from the workflow artifacts.

## Authors

<table>
<tr>
<td align="center" width="160">
<a href="https://github.com/Sadman-Wolfie">
<img src="https://github.com/Sadman-Wolfie.png" width="90" alt="Sadman Mahin" /><br />
<sub><b>Sadman Mahin</b></sub>
</a>
</td>
<td align="center" width="160">
<a href="https://github.com/mubasshirahin">
<img src="https://github.com/mubasshirahin.png" width="90" alt="Mubasshir Ahin" /><br />
<sub><b>Mubasshir Ahin</b></sub>
</a>
</td>
</tr>
</table>

<div align="center">

If you find this project useful, consider giving it a ⭐

</div>
