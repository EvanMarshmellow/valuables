# UW_Valuables2
Our goal with this project is to create a mobile app to enable user to submit and find their lost items using our app Valuables

Our goals are 
1st) to implement a map and pin feature and store it in our system 
2nd) attach user data to that pin and image of the lost item / small description
3rd) Create a bounty system for lost items where users can put cash bounties for lost items
4th) Add on a reputation system for users based on how trustworthy they are
5th) ML categorization for lost items
6th) Implement a way for places like the HUB to become official Lost and Found drop off points

Our living doc: https://docs.google.com/document/d/1iF8nfwGuj0K-hpLh1iN-1OKtf7wsrf0dSilNMW6BSQw/edit?usp=sharing

## UW Valuables2

- [Living Project Document](https://docs.google.com/document/d/1iF8nfwGuj0K-hpLh1iN-1OKtf7wsrf0dSilNMW6BSQw/edit?usp=sharing)

## Tech Stack

- **Frontend:** Flutter
- **Backend/Database:** Supabase
- **ML/AI:** TBD (for item categorization)

## Folder Layout

- **Status Reports:** Weekly goals and progress report of the week
- **frontend/valubales2:** Flutter app for the frontend

## Installation and Testing Instructions

```bash
# Install Flutter
# - visit this link and follow the steps under "Install and set up Flutter":
https://docs.flutter.dev/install/quick

# Clone the repository
git clone https://github.com/evanm05-UW/UW_Valuables2.git

# Navigate to frontend
cd frontend/valuables2

# Install dependencies
flutter pub get

# Check latest versions
# - to make sure all your dependencies are upto date or if you are missing anything use:
flutter doctor

# if android
cd android
./gradlew clean
./gradle build

# Run the app
flutter run
# - you can also directly run the app from VS Code by clicking "Run" then "Start Debugging" in the top navbar on your mac 

# Running on a Device
# - after entering the above command you will be asked where you want to run the app
# - run it on either one of these options [1]: macOS (macos) or [2]: Chrome (chrome)
# - these should exist on your machine by default and setting up an external simulator is not necessary to run and test our app

## API keys
# - the .env file containing the API keys for our project has not been pushed to our repo
# - please reach out to us via Ed and we will share it
# - the .env file should be placed inside a folder called "assets" which should be in the project root

## Testing
# Run all tests
flutter test

# Run tests with code coverage
flutter test --coverage

# View coverage results in frontend/valuables2/coverage/lcov.info
```

## Functional Use Cases
So far, when users open our app they are able to login. However, they must use the test email and password provided.
After logging in, users are able to "Add an Item" by going to the add page, filling in a description, and submitting it.
The new item is successfully added to the database of the app and automatically displayed on the homepage 
so users are able to browse through all the items which are currently found and need to be claimed
and items which are lost and need to be found. So this use case ensures that the frontend of our app is connected to the backed
such that users are able to successfully add items to the app and all users are able to view them. 

The next use case we are working on is setting up the MAP UI so users are able to view the lost items and found items on a map
where they will be pinned at the location lost/found. We are also working on setting up a profile page so users are able to create 
an account with the desired email and password instead of the default test one. This will allow users to chat with each other so 
they can communicate how to retrieve items.

## Beta Release
To checkout the beta version of our app run this command
``` bash
git checkout v1.0.0-beta
```
## Gamma Release
To checkout the beta version of our app run this command
``` bash
git checkout gamma-release
```
