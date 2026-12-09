# 3. Database Design

[← Back to index](README.md)

TimelyDose stores its data in **Cloud Firestore**, a document database. There are no tables or migrations. Instead, each user has one profile document with three sub-collections. This page models the collections as entities, so the usual relational tools (ERD, data dictionary, normalization) can be used to reason about them.

## 3.1 Entity Relationship Diagram (ERD)

```mermaid
erDiagram
    USER ||--o{ MEDICATION : "schedules"
    USER ||--o{ DOSE_LOG : "records"
    USER ||--o{ SYMPTOM : "writes"
    MEDICATION ||--o{ DOSE_LOG : "logged as"

    USER {
        string uid PK "Firebase Auth UID, also the document ID"
        string username
        string email
        timestamp createdAt "server timestamp"
    }
    MEDICATION {
        string id PK "auto document ID"
        string name
        int quantity "doses left"
        int duration "days left"
        int originalDuration "days at creation"
        string time "H:MM, 24-hour"
        bool taken "always false, not read"
        string lastTakenDate "Y-M-D, set when taken"
        timestamp createdAt
    }
    DOSE_LOG {
        string id PK "auto document ID"
        string medicationId FK "MEDICATION.id"
        string name "copy of MEDICATION.name"
        timestamp takenAt
    }
    SYMPTOM {
        string id PK "auto document ID"
        string title
        string note
        string time "h:mm AM/PM"
        timestamp createdAt
    }
```

## 3.2 Firestore document tree

```mermaid
flowchart LR
    root[("Firestore")] --> users["users/"]
    users --> uid["{uid}<br/>username · email · createdAt"]
    uid --> meds["medications/"]
    uid --> taken["medications_taken/"]
    uid --> sym["symptoms/"]
    meds --> m1["{medicationId}<br/>name · quantity · duration · time …"]
    taken --> t1["{logId}<br/>medicationId · name · takenAt"]
    sym --> s1["{symptomId}<br/>title · note · time · createdAt"]
```

Because every sub-collection is nested under `users/{uid}`, a user's data is grouped physically, and every query in the app starts from the signed-in user's `uid`.

## 3.3 Relationship cardinalities

| Relationship | Cardinality | How it is stored | Notes |
| --- | --- | --- | --- |
| User → Medication | 1 : 0..N | Sub-collection `users/{uid}/medications` | Created in `add_medicine.dart` |
| User → Dose log | 1 : 0..N | Sub-collection `users/{uid}/medications_taken` | One log per tick of the checkbox |
| User → Symptom | 1 : 0..N | Sub-collection `users/{uid}/symptoms` | Created in `add_symptoms.dart` |
| Medication → Dose log | 1 : 0..N | Field `medicationId` in the log | A soft reference: logs remain after the medicine is deleted, which keeps the calendar history |

## 3.4 Data dictionary

### `users/{uid}`

| Field | Type | Required | Written by | Description |
| --- | --- | :---: | --- | --- |
| `username` | string | ✅ | Sign up, Profile | Display name shown in the greeting and drawer |
| `email` | string | ✅ | Sign up | Copy of the Firebase Auth email |
| `createdAt` | timestamp | ✅ | Sign up | `FieldValue.serverTimestamp()` |

### `users/{uid}/medications/{id}`

| Field | Type | Required | Written by | Description |
| --- | --- | :---: | --- | --- |
| `name` | string | ✅ | Add medicine | Trimmed medicine name |
| `quantity` | int | ✅ | Add medicine, Mark as taken | Doses left. Parsed with `int.tryParse`, default `1` |
| `duration` | int | ✅ | Add medicine, Mark as taken | Days left. Parsed with `int.tryParse`, default `0` |
| `originalDuration` | int | ✅ | Add medicine | The duration when the medicine was added. Never changes |
| `time` | string | ✅ | Add medicine | `"{hour}:{minute padded}"`, for example `8:05` or `21:30` |
| `taken` | bool | ✅ | Add medicine | Always written as `false`. The app uses `lastTakenDate` instead |
| `lastTakenDate` | string | – | Mark as taken | `"{year}-{month}-{day}"` without padding, for example `2025-9-22` |
| `createdAt` | timestamp | ✅ | Add medicine | Client time. Used to sort newest first |

### `users/{uid}/medications_taken/{id}`

| Field | Type | Required | Description |
| --- | --- | :---: | --- |
| `medicationId` | string | ✅ | ID of the medicine document |
| `name` | string | ✅ | Medicine name at the time of the dose, so the history still reads correctly after the medicine is deleted |
| `takenAt` | timestamp | ✅ | Client time of the dose. Used for calendar markers and the day query |

### `users/{uid}/symptoms/{id}`

| Field | Type | Required | Description |
| --- | --- | :---: | --- |
| `title` | string | ✅ | Short symptom name |
| `note` | string | ✅ | Details |
| `time` | string | ✅ | Display time, `h:mm AM` / `h:mm PM` |
| `createdAt` | timestamp | ✅ | Client time. Used to sort newest first |

## 3.5 Normalization

Firestore does not use normal forms, but checking the model against them shows where data is duplicated on purpose.

| Form | Status | Reasoning |
| --- | --- | --- |
| **1NF** | ✅ | Every field holds one value. There are no arrays or repeating groups |
| **2NF** | ✅ | Every entity has a single-field key (the document ID), so there are no partial dependencies |
| **3NF** | ⚠️ by design | `DOSE_LOG.name` depends on `medicationId`, not on the log's own key. It is copied deliberately: the medicine document is deleted when the course ends, and the history must still show its name. `USER.email` also copies the Firebase Auth email so the profile can be read with one query |

## 3.6 Indexes and constraints

| Query | Index needed | Notes |
| --- | --- | --- |
| `medications.orderBy("createdAt", descending)` | Single-field (automatic) | Home and Progress lists |
| `symptoms.orderBy("createdAt", descending)` | Single-field (automatic) | Symptoms list |
| `medications_taken.where(takenAt >= start).where(takenAt < end)` | Single-field (automatic) | Range on one field only, so no composite index is needed |

| Constraint | Where it is enforced |
| --- | --- |
| All medicine fields and a time are required | Client, `add_medicine.dart` |
| Title and note are required for symptoms | Client, `add_symptoms.dart` |
| Username, email and matching passwords are required | Client, `signUp.dart` |
| Email is unique, password has a minimum length | Firebase Authentication |
| A user can only reach their own documents | Client paths use `currentUser.uid`. Server-side Firestore security rules are managed in the Firebase console and are not stored in this repository (see [6.5](06-architecture.md#65-security-design)) |
