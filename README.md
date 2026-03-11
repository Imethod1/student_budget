# Student Budget Manager

Student-focused budget planning and expense tracking app built with Flutter and Riverpod.

## Implementation Summary (March 2026)

### Core Features Completed

- Budget feasibility check with adaptive tolerance based on real spending variance.
- Four guided solutions for infeasible plans:
	- Reduce daily costs (`/budget-settings`)
	- Lower protection floors (`/protection-floors`)
	- Add future income (`/future-income`)
	- View crisis projection (`/reports`)
- Expense tracking flow with add/list/delete support.
- Admin MVP screens inside the Flutter app:
	- `AdminScreen`
	- `AdminBudgetReviewScreen`
	- `AdminExpenseLogScreen`

### Feasibility Logic

- `weeklyDifference = weeklyBudget - weeklyRequired`
- Enhanced feasibility uses internal adaptive epsilon:
	- `isFeasible = weeklyDifference >= -adaptiveEpsilon`
- `adaptiveEpsilon` is derived from recent category variance (not a fixed magic number).

### Recent Stability Work

- Resolved router and admin screen syntax/runtime issues.
- Wired admin tool navigation routes correctly.
- Implemented expense delete confirmation with provider state refresh.
- Updated widget smoke test to include `ProviderScope`.

## Verification Commands

Run these commands from the project root:

```bash
flutter pub get
flutter analyze lib --no-fatal-infos --no-fatal-warnings
flutter test
flutter run
```

## Project Structure (Key Paths)

- `lib/providers/providers.dart` - derived budget and feasibility providers
- `lib/utils/variance_analyzer.dart` - variance and adaptive epsilon logic
- `lib/screens/feasibility_check_screen.dart` - feasibility UX and solution cards
- `lib/screens/expense_history_screen.dart` - expense history and delete flow
- `lib/config/router.dart` - route definitions

## Notes

- Analyzer output currently includes info-level lints (mainly `prefer_const_constructors`) that do not block build/test.
- Keep all money calculations in providers/models to preserve a single source of truth for UI and reports.

## Release Readiness (Final Pass — March 7, 2026)

### Build Status ✅

- **flutter test**: `All tests passed!`
- **flutter analyze**: 26 info-only lints (down from 33; const cleanup in progress)
- **flutter build web --release**: Succeeds with clean artifact (`build/web`)
- **Package Health**: 0 errors, 0 warnings, dependency lock stable

### Quality Gates Passed

- ✅ No blocking analyzer errors or warnings
- ✅ Widget test suite runs without ProviderScope issues
- ✅ Release web build succeeds (JS target ready)
- ✅ All major routes verified and functional
- ✅ Core expense workflow (add/list/delete) end-to-end

### Optional Enhancements (Post-Release)

1. **Expense Edit Flow**: Currently shows "coming soon" message. Requires new `EditExpenseScreen`.
2. **Lint Polish**: Apply remaining `const` keywords to ~25 constructor calls for 100-lint-free report.
3. **WebAssembly Support**: Guard secure storage on web to enable future wasm builds (currently prints dry-run warnings).
4. **Admin Features**: A02-A09 screens per mockup (currently MVP dashboard implemented).

### Deploy Instructions

iOS/Android:
```bash
flutter build apk      # Android
flutter build ios      # iOS (requires macOS)
```

Web:
```bash
flutter build web --release
# Serve build/web directory or push to cloud
```

### Known Limitations (By Design)

- Expense editing is placeholder (delete + re-add workflow available)
- Admin panel is MVP (full 9-screen admin web app is separate project per mockup docs)
- Secure storage on web uses JS interop (not wasm-ready)

**Status: Production-ready for MVP scope. All core features stable.**
