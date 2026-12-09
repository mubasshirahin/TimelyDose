# 4. UML Diagrams

[← Back to index](README.md)

## 4.1 Class diagram: domain and services

```mermaid
classDiagram
    class Medication {
        +String id
        +String name
        +String quantity
        +int duration
        +int originalDuration
        +String time
        +bool taken
        +DateTime createdAt
        +toMap() Map
        +fromDoc(id, map)$ Medication
    }

    class MedicineService {
        -FirebaseFirestore _firestore
        +String uid
        -NotificationService _notificationService
        +markAsTaken(id, quantity, duration, name, time) Future
        +deleteMedication(id) Future
        +getMedications() Stream
        +isTakenToday(data) bool
        +scheduleMedicineNotification(id, name, time) Future
    }

    class NotificationService {
        +scheduleDailyNotification(id, title, body, time) Future
        +cancelMedicineNotification(id) Future
    }

    class FirebaseFirestore {
        <<external>>
    }
    class FirebaseAuth {
        <<external>>
    }
    class AwesomeNotifications {
        <<external>>
    }

    MedicineService --> FirebaseFirestore : reads and writes
    MedicineService --> FirebaseAuth : current uid
    MedicineService *-- NotificationService
    NotificationService --> AwesomeNotifications : schedules
    MedicineService ..> Medication : same document shape
```

> `Medication` describes the shape of a medicine document. The screens currently read the Firestore maps directly, so the model is used by the tests rather than by the UI (see [known issues](08-testing-and-project-plan.md#85-known-issues)).

## 4.2 Class diagram: UI layer

```mermaid
classDiagram
    class MedicineApp {
        +build(context) Widget
    }
    class IntroPage {
        -AnimationController _controller
        -bool _hasTapped
        -_startAnimation()
    }
    class Login {
        -bool _rememberMe
        -_login() Future
        -_resetPassword() Future
        -_loadRememberedInfo() Future
        -_saveInfo() Future
    }
    class SignUpPage {
        -_signUp() Future
    }
    class Homepage {
        -String userName
        -_loadUsername() Future
        -_showAddMedicineForm()
    }
    class AddMedicineForm {
        -TimeOfDay selectedTime
        -_pickTime()
        -_submit() Future
    }
    class ProgressPage {
        -DateTime _focusedDay
        -DateTime _selectedDay
        +getTakenDates() Stream
        +getMedicationsForDay(day) Stream
        -_showMedicationsDialog(day)
    }
    class SymptomsPage {
        -_showAddSymptomForm()
    }
    class AddSymptomForm {
        -_saveSymptom() Future
    }
    class ProfilePage {
        -bool _isEditing
        -_getUsername() Future
        -_updateUsername() Future
    }
    class CustomBottomNav {
        +int currentIndex
    }
    class CustomDrawer {
        +String userName
    }

    MedicineApp --> IntroPage : route /
    MedicineApp --> Login : route /login
    MedicineApp --> SignUpPage : route /signup
    MedicineApp --> Homepage : route /homepage
    Homepage --> AddMedicineForm : bottom sheet
    Homepage --> CustomDrawer
    Homepage --> CustomBottomNav
    ProgressPage --> CustomBottomNav
    SymptomsPage --> CustomBottomNav
    SymptomsPage --> AddSymptomForm : bottom sheet
    CustomDrawer --> ProfilePage
    Homepage --> MedicineService
```

## 4.3 Sequence diagram: sign up

```mermaid
sequenceDiagram
    autonumber
    actor G as Guest
    participant UI as SignUpPage
    participant A as Firebase Auth
    participant DB as Cloud Firestore
    G->>UI: Fill in username, email, passwords
    G->>UI: Tap Sign Up
    UI->>UI: Fields filled? Email format? Passwords match?
    alt validation fails
        UI-->>G: SnackBar with the reason
    else valid
        UI->>A: createUserWithEmailAndPassword
        alt Firebase error
            A-->>UI: FirebaseAuthException
            UI-->>G: "Signup failed: ..."
        else created
            A-->>UI: credential with uid
            UI->>DB: set users/{uid} (username, email, createdAt)
            UI-->>G: "Signup Successful. Please login."
            UI->>UI: Navigator.pop to Login
        end
    end
```

## 4.4 Sequence diagram: sign in with remember me

```mermaid
sequenceDiagram
    autonumber
    actor G as Guest
    participant UI as Login
    participant SP as SharedPreferences
    participant A as Firebase Auth
    UI->>SP: read email, password, rememberMe
    SP-->>UI: saved values, if any
    G->>UI: Enter credentials, tick Remember me
    G->>UI: Tap Sign In
    UI->>A: signInWithEmailAndPassword
    alt wrong credentials
        A-->>UI: FirebaseAuthException
        UI-->>G: "Login failed: ..."
    else success
        A-->>UI: UserCredential
        alt Remember me ticked
            UI->>SP: save email, password, rememberMe = true
        else not ticked
            UI->>SP: remove email and password
        end
        UI->>UI: pushReplacementNamed /homepage
    end
```

## 4.5 Sequence diagram: add a medicine and schedule its reminder

```mermaid
sequenceDiagram
    autonumber
    actor U as User
    participant H as Homepage
    participant F as AddMedicineForm
    participant DB as Cloud Firestore
    participant N as NotificationService
    participant AN as Awesome Notifications
    U->>H: Tap + button
    H->>F: showModalBottomSheet
    U->>F: Name, quantity, duration, pick time
    U->>F: Tap Add Medicine
    F->>F: All fields and time set?
    F->>DB: add users/{uid}/medications
    DB-->>F: docRef
    F->>N: scheduleDailyNotification(id = docRef.id.hashCode)
    N->>N: time passed today? then start tomorrow
    N->>AN: createNotification(NotificationCalendar repeats)
    F->>H: close sheet
    DB-->>H: snapshot stream, new row at top
```

## 4.6 Sequence diagram: mark a dose as taken

```mermaid
sequenceDiagram
    autonumber
    actor U as User
    participant H as Homepage
    participant S as MedicineService
    participant DB as Cloud Firestore
    participant N as NotificationService
    U->>H: Tick checkbox
    H->>S: isTakenToday(data)?
    alt already taken today
        H-->>U: tap ignored
    else not taken yet
        H->>S: markAsTaken(id, quantity, duration, name, time)
        S->>DB: update lastTakenDate = "Y-M-D"
        S->>DB: add medications_taken (medicationId, name, takenAt)
        alt quantity - 1 == 0
            S->>DB: delete medication
            S->>N: cancelMedicineNotification
        else
            S->>DB: update quantity
        end
        alt duration - 1 == 0
            S->>DB: delete medication
            S->>N: cancelMedicineNotification
        else
            S->>DB: update duration
        end
        DB-->>H: stream update, row crossed out
    end
```

## 4.7 Sequence diagram: view a day's history

```mermaid
sequenceDiagram
    autonumber
    actor U as User
    participant P as ProgressPage
    participant DB as Cloud Firestore
    P->>DB: snapshots of medications_taken
    DB-->>P: all logs, reduced to a set of dates
    P-->>U: Calendar with green dots
    U->>P: Tap a day
    alt the day has a dot
        P->>DB: where takenAt >= start of day and < next day
        DB-->>P: logs for that day
        P-->>U: Dialog "Medications Taken" with names and times
    else no dot
        P-->>U: Day selected, no dialog
    end
```

## 4.8 Activity diagram: daily dose routine

```mermaid
flowchart TD
    S((Start)) --> R["Reminder fires at the dose time"]
    R --> O["User opens TimelyDose"]
    O --> L["Home lists medicines"]
    L --> Q{"Taken today?"}
    Q -- yes --> X["Row is crossed out, nothing to do"]
    Q -- no --> T["User takes the medicine and ticks it"]
    T --> W["Save lastTakenDate and add a dose log"]
    W --> D["Quantity − 1, duration − 1"]
    D --> Z{"Quantity or duration at 0?"}
    Z -- yes --> DEL["Delete medicine, cancel reminder"]
    Z -- no --> K["Keep medicine for tomorrow"]
    DEL --> E((End))
    K --> E
    X --> E
```

## 4.9 Activity diagram: app launch and authentication

```mermaid
flowchart TD
    S((Launch)) --> I["Initialize Firebase"]
    I --> C["Create medicine_channel"]
    C --> P{"Notifications allowed?"}
    P -- no --> RQ["Ask for permission"]
    P -- yes --> IN
    RQ --> IN["Intro screen"]
    IN --> TAP["User taps the logo, zoom animation"]
    TAP --> LG["Login screen"]
    LG --> HAS{"Has an account?"}
    HAS -- no --> SU["Sign up"] --> LG
    HAS -- yes --> FG{"Remembers password?"}
    FG -- no --> RS["Send reset email"] --> LG
    FG -- yes --> SI["Sign in"]
    SI --> OK{"Success?"}
    OK -- no --> LG
    OK -- yes --> HM["Home screen"]
    HM --> E((Use the app))
```

## 4.10 State machine: medication

```mermaid
stateDiagram-v2
    [*] --> Active: added with quantity, duration, time
    Active --> TakenToday: user ticks the checkbox
    TakenToday --> Active: the date changes
    TakenToday --> Finished: quantity or duration reaches 0
    Active --> Deleted: user taps delete
    TakenToday --> Deleted: user taps delete
    Finished --> [*]
    Deleted --> [*]
```

In both end states, the Firestore document is deleted and the reminder is cancelled.

## 4.11 State machine: daily dose (one medicine, one day)

```mermaid
stateDiagram-v2
    [*] --> Pending: start of day
    Pending --> Reminded: reminder fires at the dose time
    Pending --> Taken: ticked before the reminder
    Reminded --> Taken: user ticks it
    Reminded --> Missed: day ends without a tick
    Taken --> [*]
    Missed --> [*]
```

A taken dose leaves a log in `medications_taken`. A missed dose leaves nothing, so the calendar shows no dot for that day.

## 4.12 State machine: reminder

```mermaid
stateDiagram-v2
    [*] --> Scheduled: medicine added
    Scheduled --> Shown: the clock reaches the dose time
    Shown --> Scheduled: repeats the next day
    Scheduled --> Cancelled: medicine deleted or course finished
    Shown --> Cancelled: medicine deleted or course finished
    Cancelled --> [*]
```
