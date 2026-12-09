# 2. Use Case Model

[← Back to index](README.md)

## 2.1 Use case diagram

```mermaid
flowchart LR
    Guest(["👤 Guest"])
    User(["👤 User"])
    Auth(["🔐 Firebase Auth"])
    Clock(["⏰ Clock"])

    subgraph TimelyDose["TimelyDose app"]
        UC1(["UC-01 Sign up"])
        UC2(["UC-02 Sign in"])
        UC3(["UC-03 Reset password"])
        UC4(["UC-04 Add medicine"])
        UC5(["UC-05 Receive reminder"])
        UC6(["UC-06 Mark dose as taken"])
        UC7(["UC-07 Delete medicine"])
        UC8(["UC-08 View progress"])
        UC9(["UC-09 Manage symptom notes"])
        UC10(["UC-10 Edit profile"])
        UC11(["UC-11 Log out"])
    end

    Guest --- UC1
    Guest --- UC2
    Guest --- UC3
    User --- UC4
    User --- UC6
    User --- UC7
    User --- UC8
    User --- UC9
    User --- UC10
    User --- UC11
    UC1 --- Auth
    UC2 --- Auth
    UC3 --- Auth
    Clock --- UC5
    UC5 -.->|"«extend»"| UC6
    UC4 -.->|"«include» schedule reminder"| UC5
```

## 2.2 Actor matrix

| Use case | Guest | User | Firebase Auth | Clock |
| --- | :---: | :---: | :---: | :---: |
| UC-01 Sign up | ✅ | | ✅ | |
| UC-02 Sign in | ✅ | | ✅ | |
| UC-03 Reset password | ✅ | | ✅ | |
| UC-04 Add medicine | | ✅ | | |
| UC-05 Receive reminder | | ✅ | | ✅ |
| UC-06 Mark dose as taken | | ✅ | | |
| UC-07 Delete medicine | | ✅ | | |
| UC-08 View progress | | ✅ | | |
| UC-09 Manage symptom notes | | ✅ | | |
| UC-10 Edit profile | | ✅ | | |
| UC-11 Log out | | ✅ | | |

## 2.3 Detailed use case specifications

### UC-01 Sign up

| Field | Value |
| --- | --- |
| **Actor** | Guest |
| **Precondition** | The app is on the login screen |
| **Trigger** | The guest taps **Create an account** |
| **Main flow** | 1. The guest enters a username, email, password and confirmation. 2. The app checks that no field is empty. 3. It checks the email format. 4. It checks that the passwords match. 5. It creates the account in Firebase Auth. 6. It writes `users/{uid}` with the username, email and `createdAt`. 7. It shows "Signup Successful" and returns to the login screen |
| **Alternative flows** | 2a. A field is empty: "Please fill in all fields". 3a. Invalid email: "Invalid email format". 4a. Mismatch: "Passwords do not match". 5a. Firebase rejects it (email in use, weak password): "Signup failed: …" |
| **Postcondition** | An account and profile exist. The guest still has to sign in |

### UC-02 Sign in

| Field | Value |
| --- | --- |
| **Actor** | Guest |
| **Precondition** | The guest has an account |
| **Main flow** | 1. The guest enters email and password, and optionally ticks **Remember me**. 2. The app signs in with Firebase Auth. 3. It saves or clears the remembered details. 4. It opens the home screen |
| **Alternative flows** | 1a. Empty fields: "Please enter email and password". 2a. Wrong credentials: "Login failed: …" |
| **Postcondition** | The user is signed in and sees their medicines |

### UC-04 Add medicine

| Field | Value |
| --- | --- |
| **Actor** | User |
| **Precondition** | The user is on the home screen |
| **Main flow** | 1. The user taps the round **+** button. 2. A bottom sheet opens. 3. The user enters name, quantity and duration in days, and picks a time. 4. The user taps **Add Medicine**. 5. The app adds a document to `users/{uid}/medications` with `originalDuration = duration`. 6. It schedules a daily reminder with ID `docId.hashCode`. 7. The sheet closes and the medicine appears at the top of the list |
| **Alternative flows** | 4a. Any field is empty or no time was picked: nothing happens |
| **Postcondition** | The medicine is stored and its reminder is scheduled |

### UC-06 Mark dose as taken

| Field | Value |
| --- | --- |
| **Actor** | User |
| **Precondition** | The medicine has not been marked as taken today |
| **Main flow** | 1. The user ticks the checkbox. 2. The app sets `lastTakenDate` to today. 3. It adds a log to `medications_taken`. 4. It counts quantity down by one. 5. It counts duration down by one. 6. The row shows crossed out |
| **Alternative flows** | 1a. Already taken today: the tap is ignored. 4a / 5a. The value reaches zero: the medicine is deleted and its reminder cancelled |
| **Postcondition** | The dose is in the history and the course has moved forward |

### UC-08 View progress

| Field | Value |
| --- | --- |
| **Actor** | User |
| **Main flow** | 1. The user opens **Progress**. 2. The calendar shows a green dot on each day with a dose log. 3. Below it, each medicine shows a progress bar and a percentage. 4. The user taps a day with a dot. 5. A dialog lists the medicines taken that day, with times |
| **Alternative flows** | 4a. The day has no dot: the day is selected but no dialog opens |

### UC-09 Manage symptom notes

| Field | Value |
| --- | --- |
| **Actor** | User |
| **Main flow** | 1. The user opens **Symptoms** and taps **+**. 2. The user enters a title and details and taps **Save**. 3. The note is stored with the time, for example `8:05 PM`. 4. To delete, the user long-presses a note and confirms |
| **Alternative flows** | 2a. Title or details empty: the note is not saved. 4a. The user taps **Cancel**: nothing is deleted |

## 2.4 User stories

| ID | As a… | I want to… | So that… | Use case |
| --- | --- | --- | --- | --- |
| US-01 | new user | create an account with my email | my medicines are saved to my account | UC-01 |
| US-02 | returning user | have my login remembered | I can sign in quickly | UC-02 |
| US-03 | user who forgot my password | get a reset email | I can get back into my account | UC-03 |
| US-04 | patient | add a medicine with its time | I get reminded every day | UC-04, UC-05 |
| US-05 | patient | tick off a dose | I don't take it twice | UC-06 |
| US-06 | patient on a course | see how far through it I am | I know when it ends | UC-08 |
| US-07 | patient | look back at a past day | I can check whether I took my medicine | UC-08 |
| US-08 | patient | write down how I feel | I can tell my doctor at the next visit | UC-09 |
| US-09 | user | remove a medicine I stopped | I stop getting its reminder | UC-07 |
