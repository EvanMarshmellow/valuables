# CSE 403 Milestone 4 - Testing Summary

## Team: Valuables2

**Date**: February 10, 2026

---

**Framework**: Flutter's built-in testing framework

**Test Types**:
- **Unit & Widget Tests**: `flutter_test` package (what we're currently using)
  - Tests individual functions, classes, and widgets in isolation
  - Fast execution, no device/emulator required
  - Ideal for testing business logic and UI components
- **End-to-End/Integration Tests**: `integration_test` package (planned future enhancement)
  - Tests complete user flows on real devices/emulators
  - Slower execution, requires running app
  - For testing full app interactions

**Why Flutter's testing framework?**
- Native integration with Flutter SDK (zero setup)
- Comprehensive coverage for all test types
- Excellent documentation and community support
- Fast execution for unit/widget tests
- Full IDE support in VS Code and Android Studio
- Industry standard for Flutter apps
- Completely free and open-source

---

## How to Add a New Test

1. **Choose location** in test/ directory:
   - `test/models/` - for data models
   - `test/services/` - for backend logic
   - `test/widgets/` - for UI components
   - `test/utils/` - for utilities

2. **Create test file** following pattern: `feature_name_test.dart`

3. **Write test** using Arrange-Act-Assert pattern:
```dart
test('description of what is tested', () {
  // Arrange: setup
  final input = 'test data';
  
  // Act: execute
  final result = functionUnderTest(input);
  
  // Assert: verify
  expect(result, expectedValue);
});
```

4. **Run tests**:
```bash
flutter test                                    # All tests
flutter test test/models/found_item_test.dart   # file
flutter test --watch                            # Watch mode
```

---

## Running Tests Locally

```bash
# Navigate to Flutter project
cd frontend/valuables2

# Install dependencies (first time)
flutter pub get

# Run all tests
flutter test

# Run with coverage
flutter test --coverage

# Run in verbose mode
flutter test --verbose
```
---

### CI Configuration
- `.github/workflows/flutter_ci.yml`

### Documentation
- `TESTING.md` (comprehensive testing guide)

### Modified
- `lib/services/supabase_service.dart` (added missing import)
- Removed default `test/widget_test.dart`

---

## Next Steps for Development

When team members add code:

1. Write tests for new features
2. Run `flutter test` locally before pushing
3. Wait for CI green checkmark
4. Maintain code coverage

---
