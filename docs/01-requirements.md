# 1. Software Requirements Specification

[← Back to index](README.md)

## 1.1 Problem statement

People on daily medication often forget a dose, take a dose twice because they can't remember whether they already took it, or keep going after a course should have ended. Generic alarm apps remind them, but they don't know which medicine is due, how many doses are left or when the treatment ends, and they keep no history.

TimelyDose solves this with one app that schedules a reminder for each medicine, records every dose, counts down the course and shows the history on a calendar.

## 1.2 Scope

| In scope | Out of scope |
| --- | --- |
| Email and password accounts with Firebase Authentication | Social or phone sign-in |
| Adding medicines with name, quantity, duration and one daily time | Several dose times per medicine, or weekly schedules |
| Local daily reminders | Push notifications sent from a server |
| Marking doses as taken, with dose history | Caregiver or doctor accounts, sharing data with others |
| Calendar and per-course progress | Adherence reports, exports |
| Free-text symptom notes | Symptom analysis or medical advice |
| Android as the main target | iOS and web (no `GoogleService-Info.plist`, and web needs explicit Firebase options) |

## 1.3 Actors

| Actor | Type | Description |
| --- | --- | --- |
| **User** | Primary, human | A person who manages their own medicines. Every signed-in user has the same rights, over their own data only |
| **Guest** | Primary, human | Someone who has not signed in yet. Can only see the intro, login and sign-up screens |
| **Firebase Authentication** | Secondary, system | Creates accounts, checks passwords and sends password reset emails |
| **Cloud Firestore** | Secondary, system | Stores profiles, medicines, dose logs and symptoms |
| **Device notification system** | Secondary, system | Shows the scheduled reminders through Awesome Notifications |
| **Clock** | Secondary, time | Triggers reminders at the dose time, and moves "taken today" to "not taken" at midnight |

## 1.4 Functional requirements

### Accounts

| ID | Requirement | Source |
| --- | --- | --- |
| FR-01 | A guest can create an account with a username, email, password and password confirmation | `signUp.dart` |
| FR-02 | Sign-up rejects empty fields, an invalid email format and passwords that don't match | `signUp.dart` |
| FR-03 | On sign-up, a profile document with `username`, `email` and a server `createdAt` is created at `users/{uid}` | `signUp.dart` |
| FR-04 | A user can sign in with email and password | `login.dart` |
| FR-05 | A user can ask for a password reset email from the login screen | `login.dart` |
| FR-06 | A user can choose "Remember me" so the login form is filled in next time | `login.dart` |
| FR-07 | A user can view their email and edit their username on the profile page | `profile_page.dart` |
| FR-08 | A user can log out from the side drawer | `custom_drawer.dart` |

### Medicines and reminders

| ID | Requirement | Source |
| --- | --- | --- |
| FR-09 | A user can add a medicine with name, quantity, duration in days and a time of day. All four are required | `add_medicine.dart` |
| FR-10 | Adding a medicine schedules a daily repeating reminder at its time | `add_medicine.dart`, `notification_service.dart` |
| FR-11 | The home screen lists the user's medicines, newest first, with quantity, time and days left | `homepage.dart` |
| FR-12 | A user can mark a medicine as taken once per day. It is shown crossed out until the date changes | `medicine_service.dart` |
| FR-13 | Each time a dose is taken, a log entry with the medicine ID, name and time is stored | `medicine_service.dart` |
| FR-14 | Each time a dose is taken, the remaining quantity and days go down by one. When either reaches zero, the medicine is deleted and its reminder cancelled | `medicine_service.dart` |
| FR-15 | A user can delete a medicine, which also cancels its reminder | `medicine_service.dart` |

### Progress and symptoms

| ID | Requirement | Source |
| --- | --- | --- |
| FR-16 | The progress screen shows a calendar with a marker on every day that has at least one dose log | `progress_page.dart` |
| FR-17 | Tapping a marked day shows the medicines taken that day and when | `progress_page.dart` |
| FR-18 | The progress screen shows a progress bar for each medicine: `(originalDuration − duration) / originalDuration` | `progress_page.dart` |
| FR-19 | A user can add a symptom note with a title and details. The current time is stored with it | `add_symptoms.dart` |
| FR-20 | A user can see their symptom notes newest first, and delete one after confirming | `symptoms_page.dart` |

## 1.5 Non-functional requirements

| ID | Category | Requirement |
| --- | --- | --- |
| NFR-01 | Privacy | Every Firestore read and write goes through the signed-in user's `uid` path, so one user never queries another user's data |
| NFR-02 | Reliability | Reminders are scheduled on the device, so they fire without a network connection |
| NFR-03 | Responsiveness | Lists use Firestore `snapshots()` streams, so changes appear without a manual refresh |
| NFR-04 | Availability | Firestore's offline cache keeps the last data visible when the phone is offline |
| NFR-05 | Usability | Main actions are at most two taps away: bottom navigation, floating add button, one-tap checkbox |
| NFR-06 | Consistency | One colour palette across all screens: maroon `#53161D`, cream `#FFFBF0` |
| NFR-07 | Compatibility | Android API 23 (6.0) or later, with notification permission asked on first launch |
| NFR-08 | Maintainability | Static analysis with `flutter_lints`, automated tests and CI on every pull request |

## 1.6 Business rules

| ID | Rule | Enforced in |
| --- | --- | --- |
| BR-01 | A medicine can be marked as taken only once per calendar day | `homepage.dart` (checkbox ignores taps when `isTakenToday`) |
| BR-02 | "Today" is compared as the string `Y-M-D` without zero padding, for example `2025-9-22` | `MedicineService.isTakenToday` |
| BR-03 | One medicine has exactly one reminder time | `add_medicine.dart` |
| BR-04 | A reminder's ID is the hash code of the medicine's Firestore document ID, so it can be found again to cancel | `add_medicine.dart`, `medicine_service.dart` |
| BR-05 | If the chosen time has already passed today, the first reminder is tomorrow. After that it repeats daily | `NotificationService.scheduleDailyNotification` |
| BR-06 | Quantity is counted down by one per dose taken | `MedicineService.markAsTaken` |
| BR-07 | Duration is counted down by one per day on which a dose is taken | `MedicineService.markAsTaken` |
| BR-08 | A medicine is removed automatically when its quantity or its duration reaches zero | `MedicineService.markAsTaken` |
| BR-09 | `originalDuration` is set once, when the medicine is added, and is used as the base for the progress bar | `add_medicine.dart`, `progress_page.dart` |
| BR-10 | A symptom note needs both a title and details; empty notes are not saved | `add_symptoms.dart` |
