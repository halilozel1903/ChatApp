import PhotosUI
import SwiftUI

struct ChatView: View {
    @Bindable var chat: Chat

    @AppStorage("name") private var name = ""
    @State private var isAskingForName = false
    @State private var newName = ""
    @State private var text = ""
    @State private var pickedPhoto: PhotosPickerItem?

    var body: some View {
        NavigationStack {
            ScrollView {
                LazyVStack(spacing: 8) {
                    ForEach(chat.messages) { message in
                        MessageBubble(message: message, isOwn: message.senderID == chat.userID)
                    }
                }
                .padding()
            }
            .defaultScrollAnchor(.bottom)
            .scrollDismissesKeyboard(.interactively)
            .overlay {
                if chat.messages.isEmpty {
                    ContentUnavailableView("No messages yet", systemImage: "bubble.left.and.bubble.right")
                }
            }
            .safeAreaInset(edge: .bottom) { composer }
            .navigationTitle("Chat")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                Button("Change name", systemImage: "person.crop.circle", action: askForName)
            }
        }
        .task { await chat.connect() }
        .onAppear { if name.isEmpty { askForName() } }
        .onChange(of: pickedPhoto) { sendPickedPhoto() }
        .alert("What is your name?", isPresented: $isAskingForName) {
            TextField("Name", text: $newName)
            Button("Save") { name = newName.trimmingCharacters(in: .whitespaces) }
        } message: {
            Text("Others see it above your messages.")
        }
        .alert("Something went wrong", isPresented: hasError) {
            Button("OK") {}
        } message: {
            Text(chat.error ?? "")
        }
    }

    private var composer: some View {
        HStack(alignment: .bottom, spacing: 12) {
            PhotosPicker(selection: $pickedPhoto, matching: .images) {
                Image(systemName: "photo")
                    .imageScale(.large)
                    .frame(minHeight: 36)
            }
            .accessibilityLabel("Send a photo")

            TextField("Message", text: $text, axis: .vertical)
                .lineLimit(1...5)
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .background(.background, in: .rect(cornerRadius: 18))

            Button("Send", systemImage: "arrow.up.circle.fill", action: sendText)
                .labelStyle(.iconOnly)
                .font(.title)
                .disabled(trimmedText.isEmpty)
        }
        .disabled(chat.userID == nil)
        .padding(.horizontal)
        .padding(.vertical, 8)
        .background(.bar)
    }

    private var trimmedText: String {
        text.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private var hasError: Binding<Bool> {
        Binding { chat.error != nil } set: { if !$0 { chat.error = nil } }
    }

    private func askForName() {
        newName = name
        isAskingForName = true
    }

    private func sendText() {
        let message = trimmedText
        text = ""
        Task {
            // Give the text back when it was not sent.
            if await !chat.send(text: message, as: displayName), text.isEmpty { text = message }
        }
    }

    private func sendPickedPhoto() {
        guard let item = pickedPhoto else { return }
        pickedPhoto = nil
        Task {
            guard let data = try? await item.loadTransferable(type: Data.self),
                  let photo = UIImage(data: data)?.jpeg(maxLength: 800)
            else {
                chat.error = "This photo cannot be read."
                return
            }
            _ = await chat.send(photo: photo, as: displayName)
        }
    }

    private var displayName: String { name.isEmpty ? "Guest" : name }
}

private struct MessageBubble: View {
    let message: Message
    let isOwn: Bool

    var body: some View {
        VStack(alignment: isOwn ? .trailing : .leading, spacing: 2) {
            if !isOwn {
                Text(message.senderName)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            content
                .foregroundStyle(isOwn ? .white : .primary)
                .background(isOwn ? Color.accentColor : Color(.secondarySystemBackground))
                .clipShape(.rect(cornerRadius: 18))
        }
        .padding(isOwn ? .leading : .trailing, 48)
        .frame(maxWidth: .infinity, alignment: isOwn ? .trailing : .leading)
    }

    @ViewBuilder
    private var content: some View {
        if let photo = message.photo.flatMap(UIImage.init(data:)) {
            Image(uiImage: photo)
                .resizable()
                .scaledToFit()
                .frame(maxWidth: 240, maxHeight: 320)
                .accessibilityLabel("Photo from \(message.senderName)")
        } else {
            Text(message.text)
                .padding(.horizontal, 14)
                .padding(.vertical, 9)
        }
    }
}

private extension UIImage {
    /// Scales the photo down, so that it is small enough for a message.
    func jpeg(maxLength: CGFloat) -> Data? {
        let scale = min(1, maxLength / max(size.width, size.height))
        let target = CGSize(width: size.width * scale, height: size.height * scale)
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        return UIGraphicsImageRenderer(size: target, format: format).jpegData(withCompressionQuality: 0.7) { _ in
            draw(in: CGRect(origin: .zero, size: target))
        }
    }
}
