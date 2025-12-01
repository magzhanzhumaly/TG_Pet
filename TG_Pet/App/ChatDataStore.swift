final class ChatDataStore {

    static let shared = ChatDataStore()

    private(set) var users: [String: User] = [:]
    private(set) var chats: [String: Chat] = [:]
    private(set) var messages: [String: Message] = [:]

    var currentUserId: String

    private init() {
        let demo = DemoData.make()
        self.users = demo.users
        self.chats = demo.chats
        self.messages = demo.messages
        self.currentUserId = demo.currentUserId
    }


    func markChatAsRead(chatId: String) {
        if var chat = chats[chatId] {
            chat.unreadCount = 0
            chats[chatId] = chat
        }
        
//        messages = messages.mapValues { message in
//            guard message.chatId == chatId else { return message }
//            var updated = message
//            updated.isRead = true
//            return updated
//        }
    }
    
    func addMessage(_ message: Message) {
        messages[message.id] = message
        chats[message.chatId]?.lastMessageId = message.id
    }

    func user(withId id: String) -> User? {
        users[id]
    }

    func chat(withId id: String) -> Chat? {
        chats[id]
    }

    func messages(forChatId id: String) -> [Message] {
        messages.values
            .filter { $0.chatId == id }
            .sorted { $0.createdAt < $1.createdAt }
    }
    
}

extension ChatDataStore {
    func chatsForCurrentUser() -> [Chat] {
        chats.values
            .filter { $0.participantIds.contains(currentUserId) }
            .sorted { $0.id < $1.id }
    }
}
