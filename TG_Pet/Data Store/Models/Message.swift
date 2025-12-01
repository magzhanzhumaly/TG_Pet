import Foundation

struct Message {
    var id: String
    let chatId: String
    var senderId: String
    
    var text: String?
    var imageAssetName: String?
    var fileURL: String?
    var voiceNoteURL: String?
    
    
    var createdAt: Date
    var timeOfLastEdit: Date?
    var isRead: Bool
    
    var replyToMessageId: String?
}
