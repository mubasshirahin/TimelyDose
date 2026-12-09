# Security Policy

## Reporting a vulnerability

Please **don't open a public issue** for security problems. Report them privately to the maintainer, [@mubasshirahin](https://github.com/mubasshirahin), or through GitHub's **Report a vulnerability** button on the Security tab.

Include:
- The affected screen or Firestore path
- Steps to reproduce
- The potential impact (for example, reading another user's medicines or symptom notes)

You'll get a response within 7 days.

## Scope

Of particular interest:
- Reading or changing another user's data under `users/{uid}`
- Ways around Firebase Authentication
- Credentials or personal health data stored insecurely on the device

Known weaknesses that are already tracked (for example, "Remember me" storing the password in plain text) are listed in [docs/08-testing-and-project-plan.md](docs/08-testing-and-project-plan.md#85-known-issues). The security design is described in [docs/06-architecture.md](docs/06-architecture.md#65-security-design).
