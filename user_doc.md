# Valuables – Lost & Found Mobile App

## High-Level Description

**Valuables** is a mobile application for Android and iOS that allows users to post items they have found or lost. The home page displays a feed of both lost and found items from the community, including any bounties that owners have offered for the return of their lost belongings.

---

## Installation & Prerequisites

### Requirements
- **macOS** (recommended for the most stable iOS development experience)
- **Xcode** with iOS SDK (iPhone 17 simulator)
- **Flutter** (added to your system's environment PATH)
- **Git**

### Setup Steps

1. **Install Xcode iOS SDK**
   Follow the official Apple guide to download and install additional Xcode components:
   https://developer.apple.com/documentation/xcode/downloading-and-installing-additional-xcode-components#Install-downloaded-packages-from-the-command-line

2. **Download the iPhone 17 Virtual Device**
   Within Xcode, download and configure the iPhone 17 simulator.

3. **Clone the Repository**
   ```bash
   git clone https://github.com/evanm05-UW/UW_Valuables2.git
   ```

4. **Install Flutter**
   Ensure Flutter is installed on your machine. Add the Flutter binary folder to your system's environment variables (PATH).

---

## Running the App

1. Launch the iPhone 17 simulator in Xcode.
2. Navigate to the cloned project directory.
3. Run the Flutter application:
   ```bash
   flutter run
   ```
Or could also run a local host if you don't want to use the VD

---

## How to Use

### Login / Sign Up
When the app launches, you will see a login page. Create a new account or sign in with your existing credentials.

### Home Page
After logging in, you are taken to the home page, which displays a feed of items posted by other users — both lost and found. Lost items may include a **bounty** offered by the owner for the item's return.

### Navigation Bar
At the bottom of the screen, a navigation bar provides access to four sections: **Home**, **Map**, **Chats**, and **Profile**.

### Map
The map displays pins representing lost and found items posted by users. Lost item pins include a **circle** around them indicating the area where the owner believes the item may be. Found item pins have no circle. You can toggle the map to show only lost items, only found items, or both.

**To create a pin:** Drag a new pin onto the map at the location where you found or lost the item, then fill in the relevant details.

**To claim a found item:** Tap the pin and press the claim button. You will be prompted to answer security questions created by the finder. Answering correctly will open a chat with them.

**To report finding a lost item:** Tap the pin and press the find button. You must answer security questions to confirm you have located the item.

### Chats
After successfully answering security questions, you will be connected with the other user in a chat. Use this to arrange a meetup, verify ownership, or handle any other logistics. All active chats are accessible from the **Chats** tab in the navigation bar.

### Profile
Your profile page displays your **reputation score**, which reflects your trustworthiness based on past interactions (items returned or received). You can also view a history of your found and lost items along with ratings left by other users.

To view another user's profile, tap their profile picture while in a chat or when viewing one of their pins.

---

## Reporting a Bug

To report a bug, navigate to the [GitHub repository](https://github.com/evanm05-UW/UW_Valuables2) and open a new issue using the bug report template. Please include:

- A clear description of the bug
- Step-by-step instructions to reproduce it
- Screenshots of the issue
- The device/simulator and OS version you are using

---

## Known Bugs

Known bugs and limitations are tracked in the [GitHub Issues tracker](https://github.com/evanm05-UW/UW_Valuables2/issues). Please check there before reporting a new bug to avoid duplicates.
