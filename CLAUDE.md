This app ("Expense Guardian") is a simple iOS app built with SwiftUI.

The goal is to make it easy for people to track their expenses and get a clear overview of their monthly/yearly spending.

To achieve that goal, build the app:
- as simple as possible
- with good UI/UX
- with self-explaining features
- following iOS design guidelines — refer to the `mobile-ios-design` skill (`.agents/skills/mobile-ios-design/SKILL.md`) for anything UI/UX-related
- following iOS networking best practices — refer to the `ios-networking` skill (`.agents/skills/ios-networking/SKILL.md`) for anything involving network requests

## Architecture

- `ExpenseTracker/Components/` — SwiftUI views. Each view's state/logic lives in a matching `ViewModel` under `Components/ViewModels/`.
- `ExpenseTracker/Model/Domain/` — business logic and domain types (e.g. expense statistics, repeating-expense generation) with no UI or persistence dependencies.
- `ExpenseTracker/Model/Persistence/` — data access behind the `ExpenseRepository` protocol, implemented with SwiftData (`SwiftDataExpenseRepository`). Depend on the protocol, not the concrete type, so it can be mocked.
- `ExpenseTracker/Model/Formatting/` — currency/amount formatting and app configuration.
- `ExpenseTracker/Model/Notifications/` — reminder scheduling and notification handling.

## Code conventions

- Each component/file should be no more than 100 lines of code; split large views into smaller child components rather than one large block.
- Prefer protocols for repositories/services (as with `ExpenseRepository`) so they can be mocked in tests.
- No `print()` statements in production code paths.

## Testing

- Tests live in `ExpenseTrackerTests/`. Mocks for repository/service protocols live in `ExpenseTrackerTests/Mocks/`.
- Add tests for new domain logic and view models alongside the existing pattern (e.g. `ExpenseStatisticsTests`, `ExpenseTrackerViewModelTests`).

## Release

- Before submitting to the App Store, check `APP_STORE_REVIEW_CHECKLIST.md`.
