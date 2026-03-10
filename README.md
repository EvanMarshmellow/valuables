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

## Documents
- **User Documentation:** located at user_doc.md
- **Developer Documentation:** located at dev_doc.md

## UW Valuables2

- [Living Project Document](https://docs.google.com/document/d/1iF8nfwGuj0K-hpLh1iN-1OKtf7wsrf0dSilNMW6BSQw/edit?usp=sharing)

## Tech Stack

- **Frontend:** Flutter
- **Backend/Database:** Supabase
- **ML/AI:** Sightengine
- **Deployment** Netlify

## Gen AI used for code development

- **Claude**
- **Gemini**

## Folder Layout

- **Status Reports:** Weekly goals and progress report of the week
- **frontend/valubales2:** Flutter app for the frontend

```
lib/
├── main.dart                                         # App entry point; initialises Supabase connection and bootstraps the widget tree
│
├── models/
│   ├── claim.dart                                    # Data model for an ownership claim on a lost/found item (status, claimant, security answers)
│   ├── found_item.dart                               # Data model for a reported found item (location, description, image, status)
│   ├── item_match.dart                               # Data model pairing a lost item with a found item candidate, including a 0–100 match score and reason
│   ├── lost_item.dart                                # Data model for a reported lost item (location, description, optional bounty, status)
│   └── user.dart                                     # Data model for an app user (username, email, profile pic, rating, location)
│
├── screens/
│   ├── add_item/
│   │   ├── add_item_form.dart                        # Stateful form for submitting a lost or found item (type, description, photo, date, security questions)
│   │   ├── add_item_screen.dart                      # Scaffold/page wrapper that hosts AddItemForm with an app bar
│   │   ├── add_item_success_dialog.dart              # Modal confirmation dialog shown after a new item is successfully submitted
│   │   └── location_picker_screen.dart               # Interactive map screen for selecting the exact location of a lost/found item
│   │
│   ├── chat/
│   │   ├── chat_bubble.dart                          # Single chat message bubble widget (colour-coded by sender, with timestamp and read indicator)
│   │   ├── chat_list_screen.dart                     # Screen listing all of the current user's active conversations with profile pictures
│   │   ├── chat_screen.dart                          # Full messaging screen for a single conversation, with claim-context banner and real-time messages
│   │   ├── mark_as_read.dart                         # Widget that marks an incoming message as read on the server and shows a read/unread icon
│   │   └── message.dart                              # Data model for a single chat message (content, sender, recipient, timestamp, read status)
│   │
│   ├── claims/
│   │   ├── claim_form_screen.dart                    # Full-page form where a user answers security questions and adds a message to claim an item
│   │   ├── item_detail_screen.dart                   # Detailed view of a single lost/found item with poster info and options to claim or chat
│   │   └── my_claims_screen.dart                     # Tabbed screen showing claims the user has submitted and claims made on their own items
│   │
│   ├── home/
│   │   ├── found_items_list.dart                     # Scrollable list of recently reported found items fetched from Supabase
│   │   ├── home_screen.dart                          # Main feed screen with category filters, search bar, and combined lost/found item listings
│   │   ├── lost_items_list.dart                      # (Currently commented out) Scrollable list of recently reported lost items
│   │   └── recommendations_screen.dart               # Shows AI-matched found items ranked by similarity to the current user's lost items
│   │
│   ├── login/
│   │   └── login_screen.dart                         # Email/password login screen with error handling and a link to sign up
│   │
│   ├── map/
│   │   └── map_screen.dart                           # Interactive map displaying lost and found item pins with live location tracking and search
│   │
│   ├── profile/
│   │   ├── profile_screen.dart                       # Private profile screen for editing username, profile picture, and viewing own posted items
│   │   └── public_profile_screen.dart                # Read-only profile view shown when tapping another user's name or avatar
│   │
│   └── signup/
│       └── signup_screen.dart                        # New account registration screen (email, password, confirm password) with Supabase sign-up
│
├── services/
│   ├── content_moderation_service.dart               # Checks uploaded images for inappropriate content via the Sightengine API before saving
│   ├── image_embedding_service.dart                  # Generates 512-dimensional CLIP embeddings for item images via HuggingFace, used in visual matching
│   ├── matching_service.dart                         # Scores lost-vs-found item pairs (0–100) using item type, semantic text embeddings, location, and date
│   └── supabase_service.dart                         # Central data-access layer wrapping all Supabase calls (auth, CRUD for items/claims/messages/users)
│
└── widgets/
    ├── bottom_nav_bar.dart                           # Persistent bottom navigation bar linking Home, Add Item, Map, Chat, and Profile screens
    ├── claim_review_banner.dart                      # Banner shown at the top of a chat screen allowing a finder to approve or reject a pending claim
    └── security_question_dialog.dart                 # (Deprecated) Legacy dialog for answering a single security question when claiming an item
```


## Installation and Testing Instructions

### Prerequisites (Windows Users - READ THIS FIRST!)
**Before installing Flutter**, Windows users need:
1. **Visual Studio 2022** with "Desktop development with C++" workload (for Windows development)
2. **Android Studio** or Android command line tools (for Android SDK)

See [dev_doc.md](dev_doc.md#prerequisites) for detailed installation instructions.

### Setup Steps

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

# Check your setup and verify all components are installed
flutter doctor
# - ADDRESS ANY ISSUES shown by flutter doctor before proceeding
# - On Windows, ensure Visual Studio and Android SDK show green checkmarks

# (Optional) If building for Android
cd android
./gradlew clean        # On Windows use: gradlew.bat clean
./gradlew build        # On Windows use: gradlew.bat build
cd ..

# Run the app
flutter run
# - you can also directly run the app from VS Code by clicking "Run" then "Start Debugging" in the top navbar 

# Running on a Device
# - after entering the "flutter run" command, you will be asked where you want to run the app
# - Windows users: Choose [1] Windows, [2] Chrome, or [3] Edge
# - macOS users: Choose [1] macOS
# - These should exist on your machine by default, and setting up an external simulator is not necessary to run and test our app

## API keys
# - the .env file containing the API keys for our project has not been pushed to our repo
# - please reach out to us via Ed and we will share it
# - the .env file should be placed inside "frontend/valuables2/assets/" folder (create the "assets" folder if it doesn't exist)

## Testing
# Run all tests
flutter test

# Run tests with code coverage
flutter test --coverage

# View coverage results in frontend/valuables2/coverage/lcov.info
```

## Functional Use Cases
When users open our app they are able to login or signup by making their own account.

One use case we have is after logging in, users are able to "Add an Item" by going to the add page, filling in a description, and submitting it.
The new item is successfully added to the database of the app and automatically displayed on the homepage 
so users are able to browse through all the items that are currently found and need to be claimed
and items that are lost and need to be found.  

Another use case we have is that the user is able to browse the homepage, looking for items that might be theirs. If they have posted it before, 
they can use our AI matching feature that looks for posts that are similar to theirs to see if someone has already found their item. 
Through our homepage, they can message the user and submit a claim and arrange to meet up to give back the item

The last functional use case we have is that a user can browse the map, looking for their item where they think they might have lost their item.
To make this process easier, they can filter out to just see the found items on the map. Once they find their item, they can follow the use case
above by searching for their item and messaging the finder.


## Beta Release
To checkout the beta version of our app run this command
``` bash
git checkout v1.0.0-beta
```
## Gamma Release
To checkout the Gamma version of our app run this command
``` bash
git checkout gamma-release
```

## Final Release
To checkout the Final version of our app run this command
``` bash
git checkout final-release
```
