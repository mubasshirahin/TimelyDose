# 8. Testing and Project Plan

[← Back to index](README.md)

## 8.1 Automated tests

The tests are in [`test/`](../test) and run in CI on Flutter 3.32 and 3.35.

| ID | File | What it checks |
| --- | --- | --- |
| AT-01 | `medication_model_test.dart` | `Medication.fromDoc` reads every field and converts the Firestore `Timestamp` |
| AT-02 | `medication_model_test.dart` | `originalDuration` falls back to `duration` when it is missing |
| AT-03 | `medication_model_test.dart` | An empty document gives safe defaults |
| AT-04 | `medication_model_test.dart` | `toMap` → `fromDoc` keeps every value |
| AT-05 | `intro_page_test.dart` | The intro screen shows the logo on the brand colour `#53161D` |

Screens that use Firebase need a Firebase emulator or mocks before they can be widget-tested. That is listed under [future work](#86-future-work).

## 8.2 Manual test cases

| ID | Scenario | Steps | Expected result | Req. |
| --- | --- | --- | --- | --- |
| TC-01 | Sign up with valid data | Fill in all four fields correctly, tap Sign Up | "Signup Successful", back on login, `users/{uid}` exists | FR-01, FR-03 |
| TC-02 | Sign up with mismatched passwords | Different password and confirmation | "Passwords do not match", no account created | FR-02 |
| TC-03 | Sign up with a bad email | `name@domain` | "Invalid email format" | FR-02 |
| TC-04 | Sign in | Correct credentials | Home screen with "Welcome, {username}!" | FR-04 |
| TC-05 | Wrong password | Wrong password | "Login failed: …" | FR-04 |
| TC-06 | Forgot password | Enter email, tap Forgot password? | "Password reset email sent ✅", email arrives | FR-05 |
| TC-07 | Remember me | Tick, sign in, restart the app | Login form is filled in | FR-06 |
| TC-08 | Add medicine | Fill in all fields, pick a time, tap Add Medicine | Medicine at the top of the list | FR-09, FR-11 |
| TC-09 | Add medicine with a missing field | Leave duration empty | Nothing happens, sheet stays open | FR-09 |
| TC-10 | Reminder | Add a medicine 2 minutes from now, wait | Notification "Medicine Reminder" appears | FR-10 |
| TC-11 | Mark as taken | Tick the checkbox | Row crossed out, quantity and days go down by one | FR-12, FR-14 |
| TC-12 | Tick twice | Tick an already crossed-out medicine | Nothing changes | FR-12, BR-01 |
| TC-13 | Course ends | Medicine with duration 1, tick it | Medicine removed, no more reminders | FR-14, BR-08 |
| TC-14 | Delete medicine | Tap the bin icon | Medicine removed, no more reminders | FR-15 |
| TC-15 | Calendar markers | Take a dose, open Progress | Green dot on today | FR-16 |
| TC-16 | Day details | Tap today | Dialog lists the dose with its time | FR-17 |
| TC-17 | Course progress | 10-day course, 3 doses taken | Progress bar at 30% | FR-18 |
| TC-18 | Add symptom | Title and details, tap Save | Note at the top with the current time | FR-19 |
| TC-19 | Delete symptom | Long-press, confirm | Note removed | FR-20 |
| TC-20 | Edit username | Profile, edit, tick | "Username updated successfully!" and the new name on Home | FR-07 |

## 8.3 Requirements traceability matrix

| Requirement | Design | Implementation | Test |
| --- | --- | --- | --- |
| FR-01 – FR-03 | UC-01, [4.3](04-uml-diagrams.md#43-sequence-diagram-sign-up) | `signUp.dart` | TC-01 – TC-03 |
| FR-04 – FR-06 | UC-02, UC-03, [4.4](04-uml-diagrams.md#44-sequence-diagram-sign-in-with-remember-me) | `login.dart` | TC-04 – TC-07 |
| FR-07 | UC-10 | `profile_page.dart` | TC-20 |
| FR-08 | UC-11 | `custom_drawer.dart` | – |
| FR-09 – FR-11 | UC-04, [4.5](04-uml-diagrams.md#45-sequence-diagram-add-a-medicine-and-schedule-its-reminder) | `add_medicine.dart`, `notification_service.dart`, `homepage.dart` | TC-08 – TC-10, AT-01 – AT-04 |
| FR-12 – FR-14 | UC-06, [4.6](04-uml-diagrams.md#46-sequence-diagram-mark-a-dose-as-taken), [4.10](04-uml-diagrams.md#410-state-machine-medication) | `medicine_service.dart` | TC-11 – TC-13 |
| FR-15 | UC-07 | `medicine_service.dart` | TC-14 |
| FR-16 – FR-18 | UC-08, [4.7](04-uml-diagrams.md#47-sequence-diagram-view-a-days-history) | `progress_page.dart` | TC-15 – TC-17 |
| FR-19 – FR-20 | UC-09 | `add_symptoms.dart`, `symptoms_page.dart` | TC-18, TC-19 |
| NFR-08 | [6.4](06-architecture.md#64-cicd-pipeline) | `.github/workflows/ci-cd.yml` | AT-01 – AT-05 |

## 8.4 Project timeline

The original app was committed as one snapshot on 22 September 2025, so the git history does not show the earlier development phases. The chart shows the dates that the history does record.

```mermaid
gantt
    title TimelyDose timeline (from git history)
    dateFormat YYYY-MM-DD
    axisFormat %d %b %Y

    section Application
    App committed to GitHub (Sadman-Wolfie/TimelyDose) :milestone, m1, 2025-09-22, 0d
    Forked to mubasshirahin/TimelyDose               :milestone, m2, 2025-09-22, 0d

    section Engineering
    Tests and CI/CD workflow                         :done, ci, 2026-12-09, 1d
    README and design documentation                  :done, doc, 2026-12-09, 2d
```

## 8.5 Known issues

These were found while writing the documentation from the code. They are recorded here so they can be fixed in separate pull requests.

| ID | Issue | Effect | Where |
| --- | --- | --- | --- |
| KI-01 | When `quantity` reaches 0, the medicine is deleted, and then `duration` is updated on the deleted document | The second write fails with `not-found` | `MedicineService.markAsTaken` |
| KI-02 | "Remember me" saves the password in plain text | Anyone with access to the device storage can read it | `login.dart` |
| KI-03 | Log out only navigates to the login screen and doesn't call `signOut()` | The Firebase session stays active | `custom_drawer.dart` |
| KI-04 | `Medication.quantity` is a `String`, but the app stores `quantity` as an `int` | `Medication.fromDoc` would fail on real documents, which is why the screens read raw maps | `medication.dart` |
| KI-05 | Every tick lowers both `quantity` and `duration` | A medicine taken twice a day can't be modelled | `MedicineService.markAsTaken` |
| KI-06 | No `GoogleService-Info.plist` for iOS, and `Firebase.initializeApp()` is called without `DefaultFirebaseOptions` | Firebase can't start on iOS or web | `main.dart`, `ios/Runner` |
| KI-07 | Firestore security rules are not in the repository | Rules can't be reviewed or tested with the code | – |

## 8.6 Future work

- Fix KI-01 to KI-04, starting with signing out properly and dropping the stored password
- Add `firestore.rules` and test it with the Firebase emulator
- Several dose times per medicine, and a separate "doses per day" setting
- Mark missed doses and show an adherence percentage
- Widget tests for the Firebase screens using `fake_cloud_firestore` and `firebase_auth_mocks`
- iOS support: add `GoogleService-Info.plist` and pass `DefaultFirebaseOptions.currentPlatform`
- Release signing with a real keystore, then enable the CD stage for testers
