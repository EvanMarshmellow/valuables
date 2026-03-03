# Developer Documentation
## How to obtain the source code 
The repo is a single repository, with no submodules. 
Run:
`git clone https://github.com/evanm05-UW/UW_Valuables2.git`
After you have been added to the GitHub repository. 

## Directory structure

At the highest level, there are many documentation documents, including developer documentation, testing documentations (from milestone 4), A general readme, and user documentation. There are a couple of maintainance folders, .github and .vscode that contain information for github and vscode. The UIs folder contains images for what the UI should look like. Status reports contains weekly status reports from the team. 

The main folder is `frontend\valuables2`. This contains many control files, such as the `.env` file, and the `.yaml` files. There is also the README, which outlines flutter and how it works. The folders include the lib folder which has main source code (`main.dart`), as well as as `models/`, `screens/`, `services/`, and `widgets/`. The test folder has all the test files oraganized by category (see testing_doc.md). The android, ios, web, linux, macos, and windows folders are all platform-specific code. The .dart_tool folder includes configuration files. the build folder includes many assets useful for the app. Coverage is where to find test coverage information. 

## How to build the software

You need to:
Install flutter at: flutter.dev/install

Setup .env file with API keys (reach out via ed)
This file should go in `frontend\valuables2`

Run:
```
cd frontend\valuables2
flutter pub get
flutter doctor
```

If android:
```
cd android
./gradlew clean
./gradlew build
```

Run the app:
`flutter run`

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