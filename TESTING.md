# Valuables2 - Testing and CI Documentation

## Testing Plan

### Test-Automation Infrastructure

This project uses **Flutter's built-in testing framework**, which includes:
- **flutter_test**: The core testing package that comes with Flutter SDK
- **Dart test package**: Underlying test framework for writing and running tests
- **Widget testing utilities**: Tools for testing UI components
- **Unit testing support**: For testing business logic and models

### Justification for Test-Automation Infrastructure

We chose **Flutter's built-in testing framework** for the following reasons:

1. **Native Integration**: Comes pre-installed with Flutter SDK, requiring zero additional setup
2. **Comprehensive Coverage**: Supports unit tests, widget tests, and integration tests all in one framework
3. **Excellent Documentation**: Flutter provides extensive documentation and examples for testing
4. **Fast Execution**: Tests run quickly without needing external dependencies or emulators
5. **IDE Support**: Full support in VS Code and Android Studio with test runners and debugging
6. **Community Standard**: Industry standard for Flutter applications, making it easy for new developers to contribute
7. **No Additional Cost**: Completely free and open-source

**Alternatives Considered:**
- **Mockito**: While useful for complex mocking, our current test needs are met by Flutter's built-in capabilities
- **Integration_test package**: Will be added later for full end-to-end testing as the app grows
- **Third-party frameworks**: Unnecessary given Flutter's comprehensive native testing support

---

## Current Test Suite

Our test suite includes **5 different test files** covering multiple aspects of the application:

### 1. **Model Tests - FoundItem** (`test/models/found_item_test.dart`)
Tests the `FoundItem` model class:
- JSON parsing from backend responses
- JSON serialization for API requests
- Handling of null values (security questions)
- Data reversibility (parse → serialize → parse)

### 2. **Model Tests - LostItem** (`test/models/lost_item_test.dart`)
Tests the `LostItem` model class:
- JSON parsing with various data types
- Correct handling of numeric bounty values (int to double conversion)
- Completeness of serialized JSON
- Null security question handling

### 3. **Service Tests - SupabaseService** (`test/services/supabase_service_test.dart`)
Tests the Supabase backend integration:
- Service instantiation
- Method signatures and return types
- Proper async/await Future handling

### 4. **Widget Tests - MyApp** (`test/widgets/my_app_test.dart`)
Tests the main application widgets:
- MaterialApp initialization
- Theme configuration
- HomePage structure (AppBar, Scaffold)
- UI element presence and text content

### 5. **Validation Tests** (`test/utils/validation_test.dart`)
Tests data validation logic:
- Geographic coordinate validation (latitude/longitude ranges)
- Bounty amount validation (non-negative values)
- String validation (empty, whitespace, valid descriptions)

**Total Test Count**: 25+ individual test cases across 5 test files

---

## How to Add a New Test

### Step 1: Choose Test Location
Create or navigate to the appropriate test file:
```
test/
├── models/          # For model/data class tests
├── services/        # For backend service tests
├── widgets/         # For UI/widget tests
└── utils/           # For utility/validation tests
```

### Step 2: Create Test File Structure
If creating a new test file, use this template:

```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:valuables2/path/to/your/code.dart';

void main() {
  group('YourFeature Tests', () {
    test('should do something specific', () {
      // Arrange: Set up test data
      final input = 'test data';
      
      // Act: Execute the code being tested
      final result = yourFunction(input);
      
      // Assert: Verify the result
      expect(result, expectedValue);
    });
  });
}
```

### Step 3: Write Your Test
Follow the **Arrange-Act-Assert** pattern:
1. **Arrange**: Set up test data and preconditions
2. **Act**: Execute the function or widget being tested
3. **Assert**: Verify the actual outcome matches expected outcome

### Step 4: Run Tests Locally
```bash
# Run all tests
flutter test

# Run specific test file
flutter test test/models/found_item_test.dart

# Run with coverage
flutter test --coverage

# Run in watch mode (re-runs on file changes)
flutter test --watch
```

### Step 5: Verify Test Passes
- Check that your new test passes locally
- Ensure existing tests still pass
- Review coverage report if needed

---

## Continuous Integration (CI)

### CI Service: GitHub Actions

We use **GitHub Actions** as our CI service. It is configured via `.github/workflows/flutter_ci.yml`.

### Justification for GitHub Actions

We selected **GitHub Actions** for the following reasons:

1. **Native GitHub Integration**: Seamlessly integrated with our repository, no external account setup needed
2. **Free for Public Repos**: Generous free tier with 2,000 minutes/month for private repos
3. **Zero Configuration**: Works immediately after adding workflow file
4. **Fast Execution**: Hosted runners are fast and reliable
5. **Extensive Marketplace**: Large ecosystem of pre-built actions for Flutter
6. **Built-in Artifact Storage**: Can store test results, coverage reports, and APK builds
7. **Matrix Testing**: Easy to test across multiple Flutter versions or platforms
8. **Transparent Logs**: Detailed logs visible directly in GitHub UI

**Alternatives Considered:**
- **Travis CI**: Requires separate account, less generous free tier
- **CircleCI**: More complex configuration, steeper learning curve
- **Azure Pipelines**: Overkill for our project size, Microsoft-specific
- **Jenkins**: Requires self-hosting and significant maintenance

### Link Between CI Service and Repository

**Setup Process:**
1. Created `.github/workflows/flutter_ci.yml` in the repository root
2. GitHub automatically detects workflow files in `.github/workflows/`
3. No additional authentication needed - GitHub Actions has native repository access
4. Workflow is version-controlled alongside code

**Configuration Details:**
- **Workflow File**: `.github/workflows/flutter_ci.yml`
- **Flutter Version**: 3.10.8 (stable channel)
- **Runner OS**: ubuntu-latest
- **Working Directory**: `frontend/valuables2`

### Which Tests Are Executed in CI

The CI pipeline runs **all tests** in the test suite:

```bash
flutter test --coverage
```

This executes:
- All unit tests (models, services, utils)
- All widget tests
- Generates code coverage report

**Additional CI Steps:**
1. **Code Analysis**: `flutter analyze` checks for code quality issues
2. **Dependency Resolution**: `flutter pub get` ensures all packages are available
3. **Build Verification**: Builds Android APK to ensure compilability
4. **Coverage Upload**: Stores coverage report as GitHub artifact

### Development Actions That Trigger CI

CI builds are automatically triggered by:

1. **Push to Main Branches**:
   - `main`
   - `master`
   - `develop`

2. **Pull Requests**:
   - Any PR targeting `main`, `master`, or `develop`
   - Runs on every commit pushed to the PR

3. **Manual Trigger**:
   - `workflow_dispatch` allows manual CI runs from GitHub Actions tab

**Workflow Configuration:**
```yaml
on:
  push:
    branches: [ main, master, develop ]
  pull_request:
    branches: [ main, master, develop ]
  workflow_dispatch:
```

**CI Process:**
1. Developer pushes code or opens PR
2. GitHub Actions automatically starts workflow
3. Tests run in isolated environment
4. Results appear in PR checks and Actions tab
5. Green check ✓ indicates passing tests
6. Red X ✗ indicates test failures (blocks merge if required)

---

## Running Tests Locally

### Prerequisites
- Flutter SDK 3.10.8 or higher
- All dependencies installed (`flutter pub get`)

### Commands

```bash
# Navigate to project directory
cd frontend/valuables2

# Install dependencies (first time only)
flutter pub get

# Run all tests
flutter test

# Run specific test file
flutter test test/models/found_item_test.dart

# Run tests with coverage
flutter test --coverage

# Run tests in verbose mode
flutter test --verbose

# Watch mode (runs tests on file changes)
flutter test --watch
```

### Viewing Coverage Reports

After running `flutter test --coverage`:

1. Coverage file generated at: `coverage/lcov.info`
2. Install lcov to view HTML report:
   ```bash
   # On macOS
   brew install lcov
   
   # On Ubuntu/Linux
   sudo apt-get install lcov
   
   # On Windows (using Chocolatey)
   choco install lcov
   ```

3. Generate HTML report:
   ```bash
   genhtml coverage/lcov.info -o coverage/html
   ```

4. Open `coverage/html/index.html` in your browser

---

## Test Execution in CI

When CI runs, you can view:

1. **Test Results**: Click on the workflow run in GitHub Actions tab
2. **Logs**: Expand each step to see detailed output
3. **Coverage Report**: Download from artifacts section
4. **Build Artifacts**: APK file available for download

**Expected CI Duration**: ~3-5 minutes for full pipeline

---

## Future Testing Enhancements

Planned additions as the project grows:

1. **Integration Tests**: Full user flow testing with `integration_test` package
2. **Golden Tests**: Screenshot comparison testing for UI consistency
3. **Mock Backend**: Using `mockito` or `http_mock_adapter` for isolated service testing
4. **Performance Tests**: Measuring widget rebuild performance
5. **Accessibility Tests**: Ensuring app meets accessibility standards

---

## Contributing

When contributing code:

1. ✅ Write tests for new features
2. ✅ Ensure all tests pass locally before pushing
3. ✅ Maintain >80% code coverage
4. ✅ Follow existing test patterns and structure
5. ✅ Wait for CI to pass before requesting code review

---

## Questions or Issues?

- **Test failures locally?** Run `flutter clean`, then `flutter pub get`, then rerun tests
- **CI failing but local tests pass?** Check Flutter version matches CI (3.10.8)
- **Need help writing tests?** Review existing test files for patterns and examples

---

**Last Updated**: February 10, 2026
**Project**: UW Valuables2 - CSE 403 Winter 2026
