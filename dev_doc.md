# Developer Documentation
## How to obtain the source code 
The repo is a single repository, with no submodules. 
Run:
`git clone https://github.com/evanm05-UW/UW_Valuables2.git`
After you have been added to the GitHub repository. 

## Directory structure

At the highest level, there are many documentation documents, including developer documentation, testing documentations (from milestone 4), A general readme, and user documentation. There are a couple of maintainance folders, .github and .vscode that contain information for github and vscode. The UIs folder contains images for what the UI should look like. Status reports contains weekly status reports from the team. 

The main folder is `frontend\valuables2`. This contains many control files, such as the `.env` file, and the `.yaml` files. There is also the README, which outlines flutter and how it works. The folders include the lib folder which has main source code (`main.dart`), as well as as `models/`, `screens/`, `services/`, and `widgets/`. The test folder has all the test files oraganized by category (see testing_doc.md). The android, ios, web, linux, macos, and windows folders are all platform-specific code. The .dart_tool folder includes configuration files. the build folder includes many assets useful for the app. Coverage is where to find test coverage information. 

## Prerequisites

### Windows Users
Before installing Flutter, you need to set up the following components:

#### Visual Studio (Required for Windows Desktop Development)
1. Download and install **Visual Studio 2022** (Community edition is free)
   - Visit: https://visualstudio.microsoft.com/downloads/
2. During installation, select the **"Desktop development with C++"** workload
3. Ensure these individual components are selected:
   - MSVC v143 - VS 2022 C++ x64/x86 build tools
   - Windows 10 SDK (or later)
   - C++ CMake tools for Windows
4. Complete the installation (this may take 10-30 minutes)

#### Android SDK (Required for Android Development)
1. Download and install **Android Studio**
   - Visit: https://developer.android.com/studio
2. Open Android Studio and complete the setup wizard
3. The setup wizard will automatically download and install:
   - Android SDK
   - Android SDK Platform-Tools
   - Android SDK Build-Tools
4. Alternatively, you can install Android command line tools:
   - Visit: https://developer.android.com/studio#command-tools
   - Extract to a known location (e.g., `C:\Android\cmdline-tools`)
   - Configure the `ANDROID_HOME` environment variable to point to your SDK location

**Note:** Running `flutter doctor` will check if these components are properly installed and provide specific instructions if anything is missing.

### macOS Users
- Install Xcode from the Mac App Store for iOS development
- Install CocoaPods: `sudo gem install cocoapods`

### All Platforms
Install Flutter:
- Visit: https://docs.flutter.dev/install
- Follow the platform-specific installation instructions
- Add Flutter to your system PATH

## How to build the software

After completing the prerequisites above:

1. Setup .env file with API keys (reach out via ed)
   - This file should go in `frontend\valuables2\assets\`

2. Navigate to the project directory and install dependencies:
```bash
cd frontend\valuables2
flutter pub get
```

3. Verify your setup by running:
```bash
flutter doctor
```
   - This command checks if all required tools are installed
   - Follow any instructions provided to fix missing components
   - You should see green checkmarks for Flutter, your connected devices, and platform-specific tools

4. (Optional) If building for Android, clean and build the project:
```bash
cd android
./gradlew clean
./gradlew build
```
   - On Windows, use `gradlew.bat` instead of `./gradlew`
   - This step is only needed if you plan to build Android APKs or run on Android devices/emulators

5. Run the app:
```bash
flutter run
```
   - You'll be prompted to select a target device
   - For Windows: Choose [1] Windows, [2] Chrome, or [3] Edge
   - For macOS: Choose [1] macOS
   - No external simulator is required for desktop/web platforms

## How to test 
Run all tests
`flutter test`

Run tests with code coverage
`flutter test --coverage`

View coverage results in `frontend/valuables2/coverage/lcov.info`

## How to add new tests
See `test\testing_doc.md`

## How to build a release
Update version number in pubspec.yaml (version: 1.0.0+1)
### Run and test:
Android:
`flutter build apk`
iOS:
`flutter build ios`
Web:
`flutter build web`

Verify everything runs correctly and all test cases pass

Make git tags for the release:
```
git tag v1.0.0
git push origin v1.0.0
```