import Foundation

struct User {
    var id: String
    var firstName: String
    var lastName: String?
    var avatarAssetName: String?
    
    var bio: String?
    var birthday: Date?
    var username: String?
    var phoneNumber: String
    var nameColorString: String?
    var personalChannelIds: [String]
    var lastSeenDate: Date?
    var isOnline: Bool
}
