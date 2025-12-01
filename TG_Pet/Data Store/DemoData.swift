import Foundation

struct DemoData {
    let users: [String: User]
    let chats: [String: Chat]
    let messages: [String: Message]
    let currentUserId: String

    static func make() -> DemoData {
        // MARK: - Users

        let me = User(
            id: "user_me",
            firstName: "Magzhan",
            lastName: "Zhumaly",
            avatarAssetName: "avatar_me",
            bio: "iOS Developer",
            birthday: nil,
            username: "mg_zh",
            phoneNumber: "+77000000000",
            nameColorString: nil,
            personalChannelIds: [],
            lastSeenDate: Date(),
            isOnline: true
        )

        let martha = User(
            id: "user_martha",
            firstName: "Martha",
            lastName: "Craig",
            avatarAssetName: "avatar_martha",
            bio: "Traveler",
            birthday: nil,
            username: "martha_c",
            phoneNumber: "+18005550101",
            nameColorString: nil,
            personalChannelIds: [],
            lastSeenDate: Date().addingTimeInterval(-3600),
            isOnline: false
        )

        let telegramDesigners = User(
            id: "user_tg_designers",
            firstName: "Telegram",
            lastName: "Designers",
            avatarAssetName: "avatar_tg_designers",
            bio: "Official design channel",
            birthday: nil,
            username: "tg_designers",
            phoneNumber: "",
            nameColorString: nil,
            personalChannelIds: [],
            lastSeenDate: nil,
            isOnline: false
        )

        let usersDict: [String: User] = [
            me.id: me,
            martha.id: martha,
            telegramDesigners.id: telegramDesigners
        ]

        // MARK: - Chats

        let savedChat = Chat(
            id: "chat_saved",
            participantIds: [me.id],
            title: "Saved Messages",
            avatarAssetName: "saved_messages_icon",
            type: .savedMessages,
            isMuted: false,
            isPinned: true,
            isArchived: false,
            isRead: true,
            lastMessageId: "msg_saved_2",
            unreadCount: 0
        )

        // Личный чат с Марфой
        let marthaChat = Chat(
            id: "chat_me_martha",
            participantIds: [me.id, martha.id],
            title: "Martha Craig",
            avatarAssetName: nil,
            type: .direct,
            isMuted: false,
            isPinned: false,
            isArchived: false,
            isRead: false,
            lastMessageId: "msg_martha_13",
            unreadCount: 2
        )

        // Канал Telegram Designers
        let designersChat = Chat(
            id: "chat_designers",
            participantIds: [me.id, telegramDesigners.id],
            title: "Telegram Designers",
            avatarAssetName: "channel_designers_icon",
            type: .channel,
            isMuted: true,
            isPinned: false,
            isArchived: false,
            isRead: false,
            lastMessageId: "msg_designers_2",
            unreadCount: 2
        )

        // Групповой чат (3+ участников)
        let japanTripGroup = Chat(
            id: "chat_group_japan",
            participantIds: [me.id, martha.id, telegramDesigners.id],
            title: "Japan Trip 2025",
            avatarAssetName: "group_japan_trip",
            type: .group,
            isMuted: false,
            isPinned: true,
            isArchived: false,
            isRead: false,
            lastMessageId: nil,
            unreadCount: 5
        )

        // Ещё один канал
        let iosDevChannel = Chat(
            id: "chat_ios_dev",
            participantIds: [me.id, telegramDesigners.id],
            title: "iOS Dev Channel",
            avatarAssetName: "channel_ios_dev",
            type: .channel,
            isMuted: false,
            isPinned: false,
            isArchived: false,
            isRead: true,
            lastMessageId: nil,
            unreadCount: 0
        )

        let chatsDict: [String: Chat] = [
            savedChat.id: savedChat,
            marthaChat.id: marthaChat,
            designersChat.id: designersChat,
//            japanTripGroup.id: japanTripGroup,
//            iosDevChannel.id: iosDevChannel
        ]
        
        // MARK: - Messages

        let now = Date()

        let msgSaved1 = Message(
            id: "msg_saved_1",
            chatId: savedChat.id,
            senderId: me.id,
            text: "Don’t forget to finish Telegram clone",
            imageAssetName: nil,
            fileURL: nil,
            voiceNoteURL: nil,
            createdAt: now.addingTimeInterval(-7200),
            timeOfLastEdit: nil,
            isRead: true,
            replyToMessageId: nil
        )

        let msgSaved2 = Message(
            id: "msg_saved_2",
            chatId: savedChat.id,
            senderId: me.id,
            text: "Drop UIKit demo tomorrow",
            imageAssetName: nil,
            fileURL: nil,
            voiceNoteURL: nil,
            createdAt: now.addingTimeInterval(-3600),
            timeOfLastEdit: nil,
            isRead: true,
            replyToMessageId: msgSaved1.id
        )

        let msgMartha1 = Message(
            id: "msg_martha_1",
            chatId: marthaChat.id,
            senderId: martha.id,
            text: "Japan looks amazing!",
            imageAssetName: nil,
            fileURL: nil,
            voiceNoteURL: nil,
            createdAt: now.addingTimeInterval(-5400),
            timeOfLastEdit: nil,
            isRead: true,
            replyToMessageId: nil
        )

        let msgMartha2 = Message(
            id: "msg_martha_2",
            chatId: marthaChat.id,
            senderId: me.id,
            text: "It’s morning in Tokyo 😎",
            imageAssetName: nil,
            fileURL: nil,
            voiceNoteURL: nil,
            createdAt: now.addingTimeInterval(-5300),
            timeOfLastEdit: nil,
            isRead: false,
            replyToMessageId: msgMartha1.id
        )

        let msgMartha3 = Message(
            id: "msg_martha_3",
            chatId: marthaChat.id,
            senderId: martha.id,
            text: "What is the most popular meal in Japan?",
            imageAssetName: nil,
            fileURL: nil,
            voiceNoteURL: nil,
            createdAt: now.addingTimeInterval(-5200),
            timeOfLastEdit: nil,
            isRead: false,
            replyToMessageId: msgMartha2.id
        )

        let msgMartha4 = Message(
            id: "msg_martha_4",
            chatId: marthaChat.id,
            senderId: me.id,
            text: "Let me think… probably sushi?",
            imageAssetName: nil,
            fileURL: nil,
            voiceNoteURL: nil,
            createdAt: now.addingTimeInterval(-5100),
            timeOfLastEdit: nil,
            isRead: false,
            replyToMessageId: nil
        )

        let msgMartha5 = Message(
            id: "msg_martha_5",
            chatId: marthaChat.id,
            senderId: me.id,
            text: "Or maybe ramen",
            imageAssetName: nil,
            fileURL: nil,
            voiceNoteURL: nil,
            createdAt: now.addingTimeInterval(-5090),
            timeOfLastEdit: nil,
            isRead: false,
            replyToMessageId: msgMartha4.id
        )

        let msgMartha6 = Message(
            id: "msg_martha_6",
            chatId: marthaChat.id,
            senderId: me.id,
            text: "Actually there are tons of dishes 😂",
            imageAssetName: nil,
            fileURL: nil,
            voiceNoteURL: nil,
            createdAt: now.addingTimeInterval(-5080),
            timeOfLastEdit: nil,
            isRead: false,
            replyToMessageId: msgMartha5.id
        )

        let msgMartha7 = Message(
            id: "msg_martha_7",
            chatId: marthaChat.id,
            senderId: martha.id,
            text: "I really want to try authentic ramen!",
            imageAssetName: nil,
            fileURL: nil,
            voiceNoteURL: nil,
            createdAt: now.addingTimeInterval(-5000),
            timeOfLastEdit: nil,
            isRead: false,
            replyToMessageId: msgMartha6.id
        )

        let msgMartha8 = Message(
            id: "msg_martha_8",
            chatId: marthaChat.id,
            senderId: martha.id,
            text: "And mochi 🤤",
            imageAssetName: nil,
            fileURL: nil,
            voiceNoteURL: nil,
            createdAt: now.addingTimeInterval(-4990),
            timeOfLastEdit: nil,
            isRead: false,
            replyToMessageId: msgMartha7.id
        )
        
        let msgMartha9 = Message(
            id: "msg_martha_9",
            chatId: marthaChat.id,
            senderId: me.id,
            text: "how do you like these trees?",
            imageAssetName: "img_tokyo_trees",
            fileURL: nil,
            voiceNoteURL: nil,
            createdAt: now.addingTimeInterval(-4900),
            timeOfLastEdit: nil,
            isRead: false,
            replyToMessageId: msgMartha1.id
        )

        let msgMartha10 = Message(
            id: "msg_martha_10",
            chatId: marthaChat.id,
            senderId: me.id,
            text: "or this city pic?",
            imageAssetName: "img_tokyo_city",
            fileURL: nil,
            voiceNoteURL: nil,
            createdAt: now.addingTimeInterval(-4850),
            timeOfLastEdit: nil,
            isRead: false,
            replyToMessageId: msgMartha9.id
        )

        let msgMartha11 = Message(
            id: "msg_martha_11",
            chatId: marthaChat.id,
            senderId: martha.id,
            text: "Good morning!",
            imageAssetName: nil,
            fileURL: nil,
            voiceNoteURL: nil,
            createdAt: now.addingTimeInterval(-4800),
            timeOfLastEdit: nil,
            isRead: false,
            replyToMessageId: msgMartha10.id
        )

        let msgMartha12 = Message(
            id: "msg_martha_12",
            chatId: marthaChat.id,
            senderId: martha.id,
            text: "Do you know what time it is?",
            imageAssetName: nil,
            fileURL: nil,
            voiceNoteURL: nil,
            createdAt: now.addingTimeInterval(-4750),
            timeOfLastEdit: nil,
            isRead: false,
            replyToMessageId: msgMartha11.id
        )

        let msgMartha13 = Message(
            id: "msg_martha_13",
            chatId: marthaChat.id,
            senderId: me.id,
            text: "It’s morning in Tokyo 😎",
            imageAssetName: nil,
            fileURL: nil,
            voiceNoteURL: nil,
            createdAt: now.addingTimeInterval(-4700),
            timeOfLastEdit: nil,
            isRead: false,
            replyToMessageId: msgMartha12.id
        )

        let msgDesigners1 = Message(
            id: "msg_designers_1",
            chatId: designersChat.id,
            senderId: telegramDesigners.id,
            text: "GIF, Suggested by @alex_21",
            imageAssetName: "demo_gif_preview",
            fileURL: nil,
            voiceNoteURL: nil,
            createdAt: now.addingTimeInterval(-10000),
            timeOfLastEdit: nil,
            isRead: false,
            replyToMessageId: nil
        )

        let msgDesigners2 = Message(
            id: "msg_designers_2",
            chatId: designersChat.id,
            senderId: telegramDesigners.id,
            text: "Check out our new iOS 13 design kit.",
            imageAssetName: nil,
            fileURL: nil,
            voiceNoteURL: nil,
            createdAt: now.addingTimeInterval(-9000),
            timeOfLastEdit: nil,
            isRead: false,
            replyToMessageId: msgDesigners1.id
        )

        let messagesDict: [String: Message] = [
            msgSaved1.id: msgSaved1,
            msgSaved2.id: msgSaved2,
            msgMartha1.id: msgMartha1,
            msgMartha2.id: msgMartha2,
            msgMartha3.id: msgMartha3,
            msgMartha4.id: msgMartha4,
            msgMartha5.id: msgMartha5,
            msgMartha6.id: msgMartha6,
            msgMartha7.id: msgMartha7,
            msgMartha8.id: msgMartha8,
            msgMartha9.id: msgMartha9,
            msgMartha10.id: msgMartha10,
            msgMartha11.id: msgMartha11,
            msgMartha12.id: msgMartha12,
            msgMartha13.id: msgMartha13,
            msgDesigners1.id: msgDesigners1,
            msgDesigners2.id: msgDesigners2
        ]

        return DemoData(
            users: usersDict,
            chats: chatsDict,
            messages: messagesDict,
            currentUserId: me.id
        )
    }
}
