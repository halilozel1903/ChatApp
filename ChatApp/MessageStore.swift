import Foundation

/// Where the messages are kept. The app has one store for Firebase and one for the demo.
@MainActor
protocol MessageStore {
    /// Returns the ID of the current user.
    func signIn() async throws -> String

    /// Emits the whole conversation each time it changes.
    func conversation() -> AsyncThrowingStream<[Message], Error>

    func send(_ message: Message) async throws
}

/// Keeps the messages in memory and answers the first one.
@MainActor
final class DemoMessageStore: MessageStore {
    private var messages: [Message] = []
    private var continuation: AsyncThrowingStream<[Message], Error>.Continuation?

    func signIn() async throws -> String { "demo-user" }

    func conversation() -> AsyncThrowingStream<[Message], Error> {
        let (stream, continuation) = AsyncThrowingStream.makeStream(of: [Message].self)
        self.continuation = continuation
        continuation.yield(messages)
        return stream
    }

    func send(_ message: Message) async throws {
        messages.append(message)
        if messages.count == 1 {
            messages.append(Message(
                id: UUID().uuidString,
                senderID: "chatapp",
                senderName: "ChatApp",
                text: "This is the demo mode. Add your GoogleService-Info.plist to chat with others."
            ))
        }
        continuation?.yield(messages)
    }
}
