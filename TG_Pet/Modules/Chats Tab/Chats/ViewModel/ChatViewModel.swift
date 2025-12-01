import Combine

final class ChatViewModel: ObservableObject {
    @Published private(set) var messages: [Message] = []
    
    var chat: Chat
    let store: ChatDataStore
    
    init(chat: Chat, store: ChatDataStore = .shared) {
        self.chat = chat
        self.store = store
        loadMessages()
    }
    
    enum Action {
        case avatarTapped, markChatAsRead
    }

    func handle(_ action: Action) {
        switch action {
        case .markChatAsRead:
            markChatAsRead()
        default:
            break
        }
    }
    
    private func loadMessages() {
        messages = store.messages(forChatId: chat.id)
            .sorted { $0.createdAt < $1.createdAt }
    }
    
    func repliedMessage(for message: Message) -> Message? {
        guard let replyId = message.replyToMessageId else { return nil }
        return messages.first(where: { $0.id == replyId })
    }
    
    func append(message: Message) {
        messages.append(message)
    }
    
    func markChatAsRead() {
        store.markChatAsRead(chatId: chat.id)
        
        if let updated = store.chat(withId: chat.id) {
            chat = updated
        }
        messages = store.messages(forChatId: chat.id)
    }
}
