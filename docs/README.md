<div align="center">

# 📐 TimelyDose: Design Documentation

**Software engineering documentation for TimelyDose, a Flutter app for daily medicine reminders and dose tracking.**

Every diagram on these pages was written from the actual source code: the pages, services, model and Firestore paths in `lib/`.

</div>

## Contents

| # | Document | Contains |
| --- | --- | --- |
| 1 | [**Software Requirements Specification**](01-requirements.md) | Problem statement, scope, actors, 20 functional and 8 non-functional requirements, 10 business rules |
| 2 | [**Use Case Model**](02-use-cases.md) | Use case diagram, actor matrix, detailed use case specifications, user stories |
| 3 | [**Database Design**](03-database-design.md) | **ERD**, relationship cardinalities, data dictionary, normalization, indexes and constraints |
| 4 | [**UML Diagrams**](04-uml-diagrams.md) | **Class diagrams**, 5 **sequence diagrams**, 2 **activity diagrams**, 3 **state machine diagrams** |
| 5 | [**Data Flow Diagrams**](05-data-flow-diagrams.md) | DFD Level 0 (context), Level 1, Level 2 (dose tracking) |
| 6 | [**System Architecture**](06-architecture.md) | Layered architecture, **component diagram**, **deployment diagram**, CI/CD pipeline, security design, access matrix |
| 7 | [**Data Access Reference**](07-api-reference.md) | Every Firebase Auth call and Firestore query, with its path, screen and errors |
| 8 | [**Testing and Project Plan**](08-testing-and-project-plan.md) | Test cases, requirements traceability matrix, **Gantt chart**, known issues, future work |

## Diagram index

| Diagram | Type | Location |
| --- | --- | --- |
| Entity Relationship Diagram | Database | [3.1](03-database-design.md#31-entity-relationship-diagram-erd) |
| Firestore document tree | Database | [3.2](03-database-design.md#32-firestore-document-tree) |
| Use case diagram | UML behavioural | [2.1](02-use-cases.md#21-use-case-diagram) |
| Domain class diagram | UML structural | [4.1](04-uml-diagrams.md#41-class-diagram-domain-and-services) |
| UI-layer class diagram | UML structural | [4.2](04-uml-diagrams.md#42-class-diagram-ui-layer) |
| Sequence: sign up | UML interaction | [4.3](04-uml-diagrams.md#43-sequence-diagram-sign-up) |
| Sequence: sign in with remember me | UML interaction | [4.4](04-uml-diagrams.md#44-sequence-diagram-sign-in-with-remember-me) |
| Sequence: add a medicine | UML interaction | [4.5](04-uml-diagrams.md#45-sequence-diagram-add-a-medicine-and-schedule-its-reminder) |
| Sequence: mark a dose as taken | UML interaction | [4.6](04-uml-diagrams.md#46-sequence-diagram-mark-a-dose-as-taken) |
| Sequence: view a day's history | UML interaction | [4.7](04-uml-diagrams.md#47-sequence-diagram-view-a-days-history) |
| Activity: daily dose routine | UML behavioural | [4.8](04-uml-diagrams.md#48-activity-diagram-daily-dose-routine) |
| Activity: app launch and authentication | UML behavioural | [4.9](04-uml-diagrams.md#49-activity-diagram-app-launch-and-authentication) |
| State machines (medication, daily dose, reminder) | UML behavioural | [4.10 – 4.12](04-uml-diagrams.md#410-state-machine-medication) |
| DFD Level 0, 1, 2 | Structured analysis | [5](05-data-flow-diagrams.md) |
| Layered architecture | Architecture | [6.1](06-architecture.md#61-architectural-style) |
| Component diagram | UML structural | [6.2](06-architecture.md#62-component-diagram) |
| Deployment diagram | UML structural | [6.3](06-architecture.md#63-deployment-diagram) |
| CI/CD pipeline | DevOps | [6.4](06-architecture.md#64-cicd-pipeline) |
| Gantt chart | Project management | [8.4](08-testing-and-project-plan.md#84-project-timeline) |

> All diagrams are written in [Mermaid](https://mermaid.js.org/), so GitHub renders them directly and they can be edited as text next to the code.
