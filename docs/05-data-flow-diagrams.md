# 5. Data Flow Diagrams

[← Back to index](README.md)

Notation: rounded boxes are **processes**, rectangles are **external entities**, and cylinders are **data stores**.

## 5.1 DFD Level 0: context diagram

```mermaid
flowchart LR
    U["👤 User"]
    FA["🔐 Firebase Authentication"]
    OS["🔔 Device notification system"]
    SYS(("0<br/>TimelyDose"))

    U -- "credentials, medicines,<br/>dose ticks, symptom notes" --> SYS
    SYS -- "medicine list, progress,<br/>history, symptom list" --> U
    SYS -- "sign-up, sign-in,<br/>reset requests" --> FA
    FA -- "uid, auth errors" --> SYS
    SYS -- "daily schedules, cancellations" --> OS
    OS -- "reminder at dose time" --> U
```

## 5.2 DFD Level 1

```mermaid
flowchart TB
    U["👤 User"]
    FA["🔐 Firebase Auth"]
    OS["🔔 Notification system"]

    P1(("1.0<br/>Manage account"))
    P2(("2.0<br/>Manage medicines"))
    P3(("3.0<br/>Track doses"))
    P4(("4.0<br/>Show progress"))
    P5(("5.0<br/>Manage symptoms"))

    D1[("D1 users")]
    D2[("D2 medications")]
    D3[("D3 medications_taken")]
    D4[("D4 symptoms")]
    D5[("D5 SharedPreferences")]

    U -- "sign-up / login details" --> P1
    P1 <--> FA
    P1 -- "profile" --> D1
    P1 <-- "remembered login" --> D5
    D1 -- "username" --> P1

    U -- "new medicine" --> P2
    P2 -- "medicine document" --> D2
    P2 -- "schedule / cancel" --> OS
    D2 -- "medicine list" --> U

    U -- "tick" --> P3
    D2 -- "quantity, duration, lastTakenDate" --> P3
    P3 -- "updated counts or delete" --> D2
    P3 -- "dose log" --> D3
    P3 -- "cancel when finished" --> OS

    D3 -- "dose dates and logs" --> P4
    D2 -- "duration, originalDuration" --> P4
    P4 -- "calendar, progress bars" --> U

    U -- "title, note" --> P5
    P5 <--> D4
    P5 -- "symptom list" --> U
```

## 5.3 DFD Level 2: process 3.0 Track doses

```mermaid
flowchart TB
    U["👤 User"]
    OS["🔔 Notification system"]
    D2[("D2 medications")]
    D3[("D3 medications_taken")]

    P31(("3.1<br/>Check taken today"))
    P32(("3.2<br/>Record taken date"))
    P33(("3.3<br/>Write dose log"))
    P34(("3.4<br/>Count down quantity"))
    P35(("3.5<br/>Count down duration"))
    P36(("3.6<br/>End course"))

    U -- "tick" --> P31
    D2 -- "lastTakenDate" --> P31
    P31 -- "not taken yet" --> P32
    P32 -- "lastTakenDate = today" --> D2
    P32 --> P33
    P33 -- "medicationId, name, takenAt" --> D3
    P33 --> P34
    P34 -- "quantity − 1" --> D2
    P34 --> P35
    P35 -- "duration − 1" --> D2
    P34 -- "reached 0" --> P36
    P35 -- "reached 0" --> P36
    P36 -- "delete document" --> D2
    P36 -- "cancel reminder" --> OS
```
