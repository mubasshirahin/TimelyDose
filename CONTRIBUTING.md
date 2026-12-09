# Contributing to TimelyDose

Thanks for your interest in improving TimelyDose, the Flutter app for daily medicine reminders and dose tracking.

## Development setup

Follow [Getting started](README.md#getting-started): install Flutter 3.32 or later, run `flutter pub get`, then `flutter run` on an Android device or emulator.

## Workflow

1. Open or pick an issue.
2. Create a branch from `main`:
   - `feat/<short-name>` for features
   - `fix/issue-<number>-<short-name>` for bug fixes
   - `docs/<short-name>` for documentation
3. Commit using [Conventional Commits](https://www.conventionalcommits.org/): `feat:`, `fix:`, `docs:`, `refactor:`, `style:`, `test:`, `ci:`.
4. Open a pull request and fill in the template.

> [!WARNING]
> Every pull request must pass CI: `flutter analyze` with no errors, the test matrix and the release APK build. When releases are enabled, every merge into `main` sends a build to testers automatically.

## Code style

| Task | Command |
| --- | --- |
| Static analysis (`flutter_lints`) | `flutter analyze` |
| Format | `dart format lib test` |
| Tests | `flutter test` |

## Ground rules

- Keep every Firestore path under `users/{uid}`, using the signed-in user's ID. Never query another user's data.
- When you add or delete a medicine, schedule or cancel its reminder with the same ID (`docId.hashCode`).
- Don't store passwords or other secrets on the device.
- When you change the data model or a user flow, update the matching document in [`docs/`](docs/README.md).
