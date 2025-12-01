import Foundation

struct Chat {
    var id: String
 
    var participantIds: [String]
    
    var title: String
    
    var avatarAssetName: String? 
    var type: ChatType           

    var isMuted: Bool
    var isPinned: Bool
    var isArchived: Bool
    var isRead: Bool

    var lastMessageId: String?
    var unreadCount: Int
}

enum ChatType {
    case savedMessages
    case direct
    case group
    case channel
}
