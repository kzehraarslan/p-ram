# P-RAM

## Product
P-RAM is an iOS personal assistant designed to reduce mental load through natural-language capture, reminders, follow-up, tasks, and lists.

## Stack
- Swift 6
- SwiftUI
- SwiftData
- Swift Testing
- iOS

## Architecture
- MVVM for presentation
- Use Cases for business logic
- Repository pattern for persistence access
- Services for external/system integrations
- Keep responsibilities separated
- Avoid premature abstraction

## Rules
- Prefer simple, maintainable solutions.
- Do not modify unrelated files.
- Do not add dependencies without justification.
- Do not put business logic inside Views.
- Do not put AI/networking logic inside data models.
- Preserve existing architecture and naming conventions.
- Add or update tests when behavior changes.
- Explain significant architectural decisions before implementation.
