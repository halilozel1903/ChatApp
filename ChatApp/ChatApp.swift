import FirebaseCore
import SwiftUI

@main
struct ChatApp: App {
    @State private var chat: Chat

    init() {
        // Without a Firebase project the app still runs, but messages stay on the device.
        if Bundle.main.url(forResource: "GoogleService-Info", withExtension: "plist") != nil {
            FirebaseApp.configure()
            chat = Chat(store: FirebaseMessageStore())
        } else {
            chat = Chat(store: DemoMessageStore())
        }
    }

    var body: some Scene {
        WindowGroup {
            ChatView(chat: chat)
        }
    }
}
