# ChatApp

[![CI](https://github.com/halilozel1903/ChatApp/actions/workflows/ci.yml/badge.svg)](https://github.com/halilozel1903/ChatApp/actions/workflows/ci.yml)

A group chat for iPhone and iPad with text messages and photos, written in Swift with SwiftUI and [Firebase Realtime Database](https://firebase.google.com/docs/database).

<!-- shots -->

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
           ".validate": "newData.child('senderId').val()
