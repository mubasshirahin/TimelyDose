# 7. Data Access Reference

[← Back to index](README.md)

TimelyDose has no REST API of its own. This page lists every call the app makes to **Firebase Authentication**, **Cloud Firestore** and **Awesome Notifications**, with where it is made and how errors are handled. All Firestore paths start with `users/{uid}`, where `uid` is `FirebaseAuth.instance.currentUser.uid`.

## 7.1 Authentication

| Operation | Call | Input | Success | Errors | Source |
| --- | --- | --- | --- | --- | --- |
| Sign up | `createUserWithEmailAndPassword` | email, password | `UserCredential`, then profile written | `FirebaseAuthException` → "Signup failed: {message}" (email in use, weak password, invalid email) | `signUp.dart` |
| Sign in | `signInWithEmailAndPassword` | email, password | Navigate to `/homepage` | `FirebaseAuthException` → "Login failed: {message}" | `login.dart` |
| Reset password | `sendPasswordResetEmail` | email | "Password reset email sent ✅" | `FirebaseAuthException` → "Error: {message}" | `login.dart` |
| Current user | `FirebaseAuth.instance.currentUser` | – | `User` or `null` | Screens show an empty state or return early when `null` | all screens |

Client-side checks before Firebase is called:

| Screen | Check | Message |
| --- | --- | --- |
| Sign up | Any field empty | "Please fill in all fields" |
| Sign up | Email doesn't match `^[^@]+@[^@]+\.[^@]+` | "Invalid email format" |
| Sign up | Password ≠ confirmation | "Passwords do not match" |
| Login | Email or password empty | "Please enter email and password" |
| Login (reset) | Email empty | "Enter your email first" |

## 7.2 Profile: `users/{uid}`

| Operation | Call | Fields | Source |
| --- | --- | --- | --- |
| Create profile | `doc(uid).set` | `username`, `email`, `createdAt: serverTimestamp()` | `signUp.dart` |
| Read username | `doc(uid).get` | `username`, falls back to `"User"` | `homepage.dart`, `profile_page.dart` |
| Update username | `doc(uid).update` | `username` (must not be empty) | `profile_page.dart` |

## 7.3 Medicines: `users/{uid}/medications`

| Operation | Call | Fields / query | Source |
| --- | --- | --- | --- |
| Add | `add` | `name`, `quantity`, `duration`, `originalDuration`, `time`, `taken: false`, `createdAt` | `add_medicine.dart` |
| List (stream) | `orderBy("createdAt", descending: true).snapshots()` | All fields | `MedicineService.getMedications`, `progress_page.dart` |
| Mark taken date | `doc(id).update` | `lastTakenDate: "Y-M-D"` | `MedicineService.markAsTaken` |
| Count down quantity | `doc(id).update` | `quantity: quantity - 1` | `MedicineService.markAsTaken` |
| Count down duration | `doc(id).update` | `duration: duration - 1` | `MedicineService.markAsTaken` |
| Delete | `doc(id).delete` | – | `MedicineService.deleteMedication`, `markAsTaken` at zero |

Errors: the Home stream shows "Error loading medications" when the stream fails. Writes from the checkbox and delete button are not awaited by the UI, so a failed write is not shown to the user.

## 7.4 Dose history: `users/{uid}/medications_taken`

| Operation | Call | Fields / query | Source |
| --- | --- | --- | --- |
| Log a dose | `add` | `medicationId`, `name`, `takenAt: DateTime.now()` | `MedicineService.markAsTaken` |
| Days with doses (stream) | `snapshots()` | `takenAt` → set of dates | `ProgressPage.getTakenDates` |
| Doses on one day (stream) | `where("takenAt", >= startOfDay).where("takenAt", < startOfDay + 1 day).snapshots()` | `name`, `takenAt` | `ProgressPage.getMedicationsForDay` |

## 7.5 Symptoms: `users/{uid}/symptoms`

| Operation | Call | Fields / query | Source |
| --- | --- | --- | --- |
| Add | `add` | `title`, `note`, `time: "h:mm AM/PM"`, `createdAt` | `add_symptoms.dart` |
| List (stream) | `orderBy("createdAt", descending: true).snapshots()` | All fields | `symptoms_page.dart` |
| Delete | `doc(id).delete` after a confirmation dialog | – | `symptoms_page.dart` |

## 7.6 Local notifications

| Operation | Call | Parameters | Source |
| --- | --- | --- | --- |
| Create channel | `AwesomeNotifications().initialize` | `channelKey: medicine_channel`, importance High, badge on | `main.dart` |
| Ask permission | `isNotificationAllowed` → `requestPermissionToSendNotifications` | – | `main.dart` |
| Schedule daily | `createNotification` with `NotificationCalendar(hour, minute, second: 0, repeats: true)` | `id: docId.hashCode`, title, body | `NotificationService.scheduleDailyNotification` |
| Cancel | `AwesomeNotifications().cancel(id)` | `id: docId.hashCode` | `NotificationService.cancelMedicineNotification` |

Errors during channel setup and the permission request are caught and printed, so the app still starts if notifications are unavailable.

## 7.7 Local preferences (`SharedPreferences`)

| Key | Type | Written when | Read when |
| --- | --- | --- | --- |
| `email` | string | Sign-in with Remember me | Login screen opens |
| `password` | string | Sign-in with Remember me | Login screen opens |
| `rememberMe` | bool | Every successful sign-in | Login screen opens |
