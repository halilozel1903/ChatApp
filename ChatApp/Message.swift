import Foundation

struct Message: Identifiable, Hashable, Sendable {
    let id: String
    let senderID: String
    let senderName: String
    var text = ""
    /// A photo as JPEG data.
    var photo: Data?
}
