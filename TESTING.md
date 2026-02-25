# Valuables2 - Testing and CI Documentation

---

## Test Types and Framework

**Current Testing Framework**: Flutter's `flutter_test` package

### Test Types in This Project

1. **Unit Tests** (using `flutter_test`)
   - Test individual functions, classes, and methods in isolation
   - Fast execution, no UI rendering
   - Example: Testing model serialization, service logic
   - Location: `test/models/`, `test/services/`, `test/utils/`

2. **Widget Tests** (using `flutter_test`)
   - Test UI components and interactions
   - Renders widgets in memory (no emulator needed)
   - Example: Testing button taps, screen navigation
   - Location: `test/widgets/`

3. **End-to-End/Integration Tests** (NOT YET IMPLEMENTED)
   - Would use `integration_test` package (different from `flutter_test`)
   - Tests complete user flows on real devices/emulators
   - Slower, requires running full app
   - Planned as future enhancement

**Important**: `flutter_test` is for unit and widget tests only. End-to-end testing requires the separate `integration_test` package.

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

### Link Between CI Service and Repository

**Setup Process:**
1. Created `.github/workflows/flutter_ci.yml` in the repository root
2. GitHub automatically detects workflow files in `.github/workflows/`
3. No additional authentication needed - GitHub Actions has native repository access
4. Workflow is version-controlled alongside code

**Configuration Details:**
- **Workflow File**: `.github/workflows/flutter_ci.yml`
- **Flutter Version**: 3.41.0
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
   - `curr_branch`

2. **Pull Requests**:
   - Any PR targeting `main`
   - Runs on every commit pushed to the PR

3. **Manual Trigger**:
   - `workflow_dispatch` allows manual CI runs from GitHub Actions tab
   - **How to trigger manually**:
     1. Go to your GitHub repository
     2. Click the "Actions" tab
     3. Select "Flutter CI" workflow from the left sidebar
     4. Click "Run workflow" button (top right)
     5. Select branch and choose options:
        - **Run tests**: Check to execute test suite
        - **Build Android APK**: Check to build APK
     6. Click "Run workflow" to start
   - Options: Choose whether to run tests and/or build APK independently
   - Default: Both tests and build are enabled

**Workflow Configuration:**
```yaml
on:
  push:
    branches: [ main, master, develop ]
  pull_request:
    branches: [ main, master, develop ]
  workflow_dispatch:
    inputs:
      run_tests:
        description: 'Run tests'
        required: false
        default: 'true'
        type: boolean
      run_build:
        description: 'Build Android APK'
        required: false
        default: 'true'
        type: boolean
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
- Flutter SDK 3.41.0 or higher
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
3. **Mock Backend**: Using mock data from the backend to see if we can fetch
4. **Performance Tests**: Measuring widget rebuild performance
5. **ML Categorization**: Ensuring ML categorization correctly categorizes a pin

---

## Contributing

When contributing code:

1.  Write tests for new features
2. Ensure all tests pass locally before pushing
3. Maintain code coverage
4. Follow existing test patterns and structure

---

## Questions or Issues?

- **Test failures locally?** Run `flutter clean`, then `flutter pub get`, then rerun tests
- **CI failing but local tests pass?** Check Flutter version matches CI
- **writing tests?** Review existing test files for patterns and examples

---

**Last Updated**: February 18, 2026
**Project**: UW Valuables2 - CSE 403 Winter 2026
