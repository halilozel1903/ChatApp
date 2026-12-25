import Foundation
import Observation

/// The state of the chat screen.
@MainActor
@Observable
final class Chat {
    private(set) var messages: [Message] = []
    private(set) var userID: String?
    var error: String?

    private let store: MessageStore

    init(store: MessageStore) {
        self.store = store
    }

    /// Signs in and follows the conversation until the task is cancelled.
    func connect() async {
        do {
            userID = try await store.signIn()
            for try await messages in store.conversation() {
                self.messages = messages
            }
        } catch {
            self.error = error.localizedDescription
        }
    }

    /// Returns false when the message could not be sent.
    func send(text: String = "", photo: Data? = nil, as name: String) async -> Bool {
        guard let userID else { return false }
        let message = Message(id: UUID().uuidString, senderID: userID, senderName: name, text: text, photo: photo)
        do {
            try await store.send(message)
            return true
        } catch {
            self.error = error.localizedDescription
            return false
        }
    }
}
