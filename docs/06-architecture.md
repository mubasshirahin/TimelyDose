# 6. System Architecture

[← Back to index](README.md)

## 6.1 Architectural style

TimelyDose is a **client-heavy mobile app on a Backend-as-a-Service**. There is no custom server: the Flutter app talks to Firebase directly through the FlutterFire SDKs, and reminders run on the device.

```mermaid
flowchart TB
    subgraph L1["Presentation layer · lib/pages"]
        direction LR
        A1[IntroPage]
        A2[Login / SignUpPage]
        A3[Homepage + AddMedicineForm]
        A4[ProgressPage]
        A5[SymptomsPage + AddSymptomForm]
        A6[ProfilePage]
        A7[CustomBottomNav / CustomDrawer]
    end
    subgraph L2["Service layer · lib/models"]
        direction LR
        B1[MedicineService]
        B2[NotificationService]
    end
    subgraph L3["Model · lib/models"]
        C1[Medication]
    end
    subgraph L4["Platform and cloud"]
        direction LR
        D1[(Cloud Firestore)]
        D2[Firebase Auth]
        D3[Awesome Notifications]
        D4[(SharedPreferences)]
    end
    L1 --> L2
    L2 --> L3
    L1 --> L4
    L2 --> L4
```

| Layer | Responsibility | Notes |
| --- | --- | --- |
| **Presentation** | Screens, forms, navigation, Firestore stream builders | Some screens also query Firestore directly (Progress, Symptoms, Add medicine) |
| **Service** | Dose logic (`markAsTaken`), deleting, the medicine stream, scheduling reminders | `MedicineService` reads the current `uid` when it is created |
| **Model** | `Medication` document shape | `toMap` / `fromDoc` |
| **Platform and cloud** | Auth, storage, notifications, local preferences | All accessed through FlutterFire and pub.dev plugins |

## 6.2 Component diagram

```mermaid
flowchart LR
    subgraph App["TimelyDose (Flutter)"]
        direction TB
        Main["main.dart<br/>bootstraps Firebase + channel"]
        Router["MaterialApp routes<br/>/ · /login · /signup · /homepage"]
        AuthUI["Auth screens"]
        MedUI["Medicine screens"]
        ProgUI["Progress screen"]
        SymUI["Symptom screens"]
        MS["MedicineService"]
        NS["NotificationService"]
        Main --> Router
        Router --> AuthUI
        Router --> MedUI
        MedUI --> MS
        MedUI --> NS
        MS --> NS
    end

    AuthUI -- "firebase_auth" --> FA[["Firebase Auth"]]
    AuthUI -- "shared_preferences" --> SP[["SharedPreferences"]]
    MS -- "cloud_firestore" --> FS[["Cloud Firestore"]]
    ProgUI -- "cloud_firestore<br/>table_calendar" --> FS
    SymUI -- "cloud_firestore" --> FS
    NS -- "awesome_notifications" --> AN[["Android AlarmManager<br/>+ notification tray"]]
```

## 6.3 Deployment diagram

```mermaid
flowchart LR
    subgraph Phone["«device» Android phone · API 23+"]
        APK["«artifact» app-release.apk<br/>com.example.medical_app"]
        Cache[("Firestore offline cache")]
        Alarms["Scheduled notifications<br/>(survive reboot: RECEIVE_BOOT_COMPLETED)"]
        APK --- Cache
        APK --- Alarms
    end
    subgraph GCP["«cloud» Firebase project timelydose-ec6d7"]
        Auth["Firebase Authentication"]
        Store[("Cloud Firestore")]
    end
    subgraph GH["«CI» GitHub Actions"]
        CI["Analyze · Test · Build"]
        AD["Firebase App Distribution<br/>(when enabled)"]
    end
    APK -- "HTTPS / gRPC" --> Auth
    APK -- "HTTPS / gRPC" --> Store
    CI --> AD
    AD -. "tester install" .-> Phone
```

The Android manifest asks for `POST_NOTIFICATIONS`, `SCHEDULE_EXACT_ALARM` and `RECEIVE_BOOT_COMPLETED`, so reminders can be shown on Android 13+ and kept after a restart.

## 6.4 CI/CD pipeline

The workflow is in [`.github/workflows/ci-cd.yml`](../.github/workflows/ci-cd.yml).

```mermaid
flowchart LR
    P([push to main<br/>pull request<br/>manual run]) --> A["analyze<br/>flutter analyze"]
    P --> T["test<br/>matrix: Flutter 3.32 · 3.35"]
    P --> B["build-android<br/>Java 17 · release APK"]
    B --> ART[("artifact<br/>timelydose-apk")]
    A --> G{"push to main<br/>and DEPLOY_ENABLED?"}
    T --> G
    B --> G
    G -- yes --> D["distribute<br/>environment: production"]
    ART --> D
    D --> FAD["Firebase App Distribution<br/>TESTER_GROUPS"]
    G -- no --> SK["skipped"]
```

| Design choice | Why |
| --- | --- |
| `concurrency` with `cancel-in-progress` | A new push cancels the older run on the same branch, so minutes aren't wasted |
| `permissions: contents: read` | The token can't write to the repository |
| Flutter version matrix | Checks both the oldest supported release (3.32, the first with Dart 3.8) and a newer one |
| `--no-fatal-infos --no-fatal-warnings` | Analyzer errors fail the build. The existing lint backlog is reported without blocking, until it is cleaned up |
| Build once, distribute the same APK | The CD job downloads the CI artifact, so testers get exactly what CI built |
| `environment: production` | Lets the repository add required reviewers or a wait timer before a release |
| `DEPLOY_ENABLED` variable gate | Releasing can be turned on or off in settings, without changing code |
| Key file removed in an `always()` step | The service account key never stays on the runner, even if the upload fails |

## 6.5 Security design

| Area | Current design | Notes |
| --- | --- | --- |
| **Authentication** | Firebase email and password, password reset by email | Firebase stores password hashes. The app never sees them |
| **Data isolation** | Every path is `users/{uid}/…`, with `uid` from `FirebaseAuth.currentUser` | The client never queries another user's path |
| **Server-side rules** | Firestore security rules are set in the Firebase console | They are not stored in this repository. The recommended rule is below |
| **Remember me** | Saves the email **and password** in `SharedPreferences` | Plain text on the device. See [known issues](08-testing-and-project-plan.md#85-known-issues) |
| **Log out** | Navigates to the login screen | Does not call `FirebaseAuth.signOut()`. See known issues |
| **Firebase config** | `google-services.json` and `firebase_options.dart` are committed | These identify the project and are not secrets. Access is controlled by Auth and the security rules |
| **CI secrets** | `FIREBASE_SERVICE_ACCOUNT` is a repository secret, written to `$RUNNER_TEMP` and deleted afterwards | Only the gated CD job can read it |

Recommended Firestore rules that match the app's data model:

```text
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /users/{uid}/{document=**} {
      allow read, write: if request.auth != null && request.auth.uid == uid;
    }
  }
}
```

## 6.6 Access matrix

TimelyDose has one role. Every signed-in user has full rights over their own data and none over anyone else's.

| Resource | Guest | User (own data) | User (another user's data) |
| --- | :---: | :---: | :---: |
| Create account, sign in, reset password | ✅ | – | – |
| `users/{uid}` profile | ❌ | Read, update username | ❌ |
| `medications` | ❌ | Create, read, update, delete | ❌ |
| `medications_taken` | ❌ | Create, read | ❌ |
| `symptoms` | ❌ | Create, read, delete | ❌ |
| Local reminders | ❌ | Schedule, cancel | – |
