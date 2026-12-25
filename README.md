# ChatApp

[![CI](https://github.com/halilozel1903/ChatApp/actions/workflows/ci.yml/badge.svg)](https://github.com/halilozel1903/ChatApp/actions/workflows/ci.yml)

A group chat for iPhone and iPad with text messages and photos, written in Swift with SwiftUI and [Firebase Realtime Database](https://firebase.google.com/docs/database).

| Demo mode |
| :---: |
| <img src="docs/screenshots/chat.png" width="220" alt="Demo mode"> |

The screenshot shows the demo mode, which runs without a Firebase project and answers the first message itself.

## Set up Firebase

1. Create a project in the [Firebase console](https://console.firebase.google.com) and add an iOS app with the bundle identifier `com.halil.ozel.ChatApp`, or your own.
2. Turn on **Anonymous** sign-in under Authentication.
3. Create a Realtime Database with these rules. Only signed-in users can read, and nobody can write in the name of someone else or change a message:

   ```json
   {
     "rules": {
       "messages": {
         ".read": "auth != null",
         "$message": {
           ".write": "auth != null && !data.exists()",
           ".validate": "newData.child('senderId').val() === auth.uid && newData.hasChildren(['senderName', 'text'])"
         }
       }
     }
   }
   ```

4. Put the downloaded `GoogleService-Info.plist` in the `ChatApp` folder. Git ignores it.

## How it works

- [`MessageStore.swift`](ChatApp/MessageStore.swift) says what the app needs from a store, and has the store for the demo mode.
- [`FirebaseMessageStore.swift`](ChatApp/FirebaseMessageStore.swift) signs in, follows the last 100 messages and sends new ones.
- [`Chat.swift`](ChatApp/Chat.swift) holds the state of the screen, and [`ChatView.swift`](ChatApp/ChatView.swift) shows it. Photos are scaled down and sent inside the message, so the app needs no Cloud Storage.

## Build

Open `ChatApp.xcodeproj` in Xcode 27 and run the app on iOS 17 or later. Xcode downloads Firebase with Swift Package Manager.
