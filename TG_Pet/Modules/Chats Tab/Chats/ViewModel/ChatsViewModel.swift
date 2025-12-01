import Combine
import Foundation

final class ChatsViewModel: ObservableObject {
    @Published var chats: [Chat] = []
    @Published var searchText: String = ""
    let store: ChatDataStore
    var pinnedChatsCount = 0
    var maxPinnedChatsCount = 5
    
    init(store: ChatDataStore = .shared) {
        self.store = store
//        handle(.updateDataFromStore)
    }

    var filteredChats: [Chat] {
        guard !searchText.isEmpty else { return chats }
        let query = searchText.lowercased()
        return chats.filter { chat in
            chat.title.lowercased().contains(query)
        }
    }
    
    enum Action {
        case muteAction(Chat), deleteAction(Chat), archiveAction(Chat), pinAction(Chat), openChat(Chat), toggleRead(Chat), editAction, composeAction, updateDataFromStore
    }
    
    func handle(_ action: Action) {
        switch action {
            
        case .muteAction(let chat):
            toggleMute(chat: chat)
        case .deleteAction(let chat):
            delete(chat: chat)
        case .archiveAction(let chat):
            toggleArchive(chat: chat)
        case .pinAction(let chat):
            togglePin(chat: chat)
        case .toggleRead(let chat):
            toggleRead(chat: chat)
        case .openChat(let chat):
            break
        case .editAction:
            break
        case .composeAction:
            break
        case .updateDataFromStore:
            chats = store.chatsForCurrentUser()
            sortChats()
        }
    }
    
    private func toggleArchive(chat: Chat) {
        guard let index = chats.firstIndex(where: { $0.id == chat.id }) else {
            return
        }
        chats[index].isArchived.toggle()
        sortChats()
    }
    
    private func toggleRead(chat: Chat) {
        guard let index = chats.firstIndex(where: { $0.id == chat.id }) else {
            return
        }
        chats[index].isRead.toggle()
    }
    
    private func toggleMute(chat: Chat) {
        guard let index = chats.firstIndex(where: { $0.id == chat.id }) else { return }
        chats[index].isMuted.toggle()
    }

    private func delete(chat: Chat) {
        chats.removeAll { $0.id == chat.id }
    }

    private func togglePin(chat: Chat) {
        guard let index = chats.firstIndex(where: { $0.id == chat.id }) else { return }
        chats[index].isPinned.toggle()
        sortChats()
    }
    
    private func lastMessageDate(for chat: Chat) -> Date? {
        guard let lastId = chat.lastMessageId,
              let msg = store.messages[lastId] else {
            return nil
        }
        return msg.createdAt
    }

    private func sortChats() {
        chats.sort { lhs, rhs in
            // 1. pinned всегда выше
            if lhs.isPinned != rhs.isPinned {
                return lhs.isPinned && !rhs.isPinned
            }
            
            // 2. дальше сравниваем по дате последнего сообщения (новее выше)
            let lDate = lastMessageDate(for: lhs)
            let rDate = lastMessageDate(for: rhs)
            
            switch (lDate, rDate) {
            case let (l?, r?):
                return l > r          // более новая дата выше
            case (nil, _?):
                return false          // у lhs нет даты → он ниже
            case (_?, nil):
                return true           // у rhs нет даты → rhs ниже
            case (nil, nil):
                // вообще без сообщений — можно добить по title, чтобы сорт был стабильный
                return lhs.title < rhs.title
            }
        }
    }
}
