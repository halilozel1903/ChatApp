@preconcurrency import FirebaseAuth
@preconcurrency import FirebaseDatabase
import Foundation

/// Keeps the messages in Firebase Realtime Database.
@MainActor
final class FirebaseMessageStore: MessageStore {
    private let messages = Database.database().reference().child("messages")

    func signIn() async throws -> String {
        if let user = Auth.auth().currentUser { return user.uid }
        return try await Auth.auth().signInAnonymously().user.uid
    }

    func conversation() -> AsyncThrowingStream<[Message], Error> {
        let query = messages.queryOrderedByKey().queryLimited(toLast: 100)
        let (stream, continuation) = AsyncThrowingStream.makeStream(of: [Message].self)
        let handle = query.observe(.value) { snapshot in
            let children = snapshot.children.compactMap { $0 as? DataSnapshot }
            continuation.yield(children.compactMap(Message.init))
        } withCancel: { error in
            continuation.finish(throwing: error)
        }
        continuation.onTermination = { _ in
            query.removeObserver(withHandle: handle)
        }
        return stream
    }

    func send(_ message: Message) async throws {
        var value = ["senderId": message.senderID, "senderName": message.senderName, "text": message.text]
        value["photo"] = message.photo?.base64EncodedString()
        // The key of childByAutoId contains the time, so ordering by key orders by time.
        let child = messages.childByAutoId()
        try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<Void, Error>) in
            child.setValue(value) { error, _ in
                if let error {
                    continuation.resume(throwing: error)
                } else {
                    continuation.resume()
                }
            }
        }
    }
}

private extension Message {
    init?(_ snapshot: DataSnapshot) {
        guard let value = snapshot.value as? [String: Any],
              let senderID = value["senderId"] as? String,
              let senderName = value["senderName"] as? String
        else { return nil }
        self.init(
            id: snapshot.key,
            senderID: senderID,
            senderName: senderName,
            text: value["text"] as? String ?? "",
            photo: (value["photo"] as? String).flatMap { Data(base64Encoded: $0) }
        )
    }
}
