import UIKit

final class ChatCell: UITableViewCell {
    // MARK: - Subviews
    
    private let avatarImageView = UIImageView()
    private let titleLabel = UILabel()
    private let subtitleLabel = UILabel()
    private let unreadMessagesCountLabel = PaddedLabel()
    private let lastMessageDateLabel = UILabel()
    private let readStatusImageView = UIImageView()
    private let pinnedImageView = UIImageView()

    private let topRightStackView = UIStackView()
    private let bottomRightStackView = UIStackView()

    private let bottomSeparator = UIView()

    // MARK: - Init
    
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        
        setupViews()
        setupLayout()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    // MARK: - Configure
    
    func configure(with chat: Chat, store: ChatDataStore) {
        // TITLE
        titleLabel.text = chat.title

        // SUBTITLE
        var lastMessage: Message?
        if let lastId = chat.lastMessageId,
           let msg = store.messages[lastId] {
            lastMessage = msg
            subtitleLabel.text = msg.text ?? "Attachment"
            
            let dateString = getShortDate(date: msg.createdAt)
            lastMessageDateLabel.text = dateString
        } else {
            lastMessage = nil
            subtitleLabel.text = "No messages yet"
            lastMessageDateLabel.text = nil
        }

        // AVATAR (как у тебя было)
        switch chat.type {
        case .savedMessages:
            avatarImageView.image = UIImage(named: "saved_avatar")

        case .direct:
            let currentUserId = store.currentUserId
            if let otherUserId = chat.participantIds.first(where: { $0 != currentUserId }),
               let otherUser = store.user(withId: otherUserId),
               let avatar = otherUser.avatarAssetName {
                avatarImageView.image = UIImage(named: avatar)
            } else {
                avatarImageView.image = UIImage(named: "default_user")
            }

        case .group:
            if let avatar = chat.avatarAssetName {
                avatarImageView.image = UIImage(named: avatar)
            } else {
                avatarImageView.image = UIImage(named: "default_group")
            }

        case .channel:
            if let avatar = chat.avatarAssetName {
                avatarImageView.image = UIImage(named: avatar)
            } else {
                avatarImageView.image = UIImage(named: "default_channel")
            }
        }
        
        // UNREAD BADGE
        if chat.unreadCount > 0 {
            unreadMessagesCountLabel.text = "\(chat.unreadCount)"
            unreadMessagesCountLabel.isHidden = false
        } else {
            unreadMessagesCountLabel.isHidden = true
        }
        
        // READ TICK
        if chat.type != .savedMessages,
           let last = lastMessage,
           last.senderId == store.currentUserId,
           last.isRead {
            readStatusImageView.isHidden = false
            readStatusImageView.image = UIImage(systemName: "checkmark.circle.fill")
        } else {
            readStatusImageView.isHidden = true
            readStatusImageView.image = nil
        }
        
        pinnedImageView.image = UIImage(named: "pin")
        
        if chat.isPinned {
            pinnedImageView.isHidden = false
        } else {
            pinnedImageView.isHidden = true
        }
        
        // UNREAD BADGE
        if chat.unreadCount > 0 {
            unreadMessagesCountLabel.text = "\(chat.unreadCount)"
            unreadMessagesCountLabel.isHidden = false

            // цвет в зависимости от mute
            unreadMessagesCountLabel.backgroundColor = chat.isMuted
                ? .quaternaryLabel
                : .systemBlue

            // делаем из неё капсулу
            unreadMessagesCountLabel.layoutIfNeeded()
            unreadMessagesCountLabel.layer.cornerRadius = unreadMessagesCountLabel.bounds.height / 2
        } else {
            unreadMessagesCountLabel.isHidden = true
        }
    }
    
    override func prepareForReuse() {
        super.prepareForReuse()
        
        avatarImageView.image = nil
        titleLabel.text = nil
        subtitleLabel.text = nil
        unreadMessagesCountLabel.text = nil
        unreadMessagesCountLabel.isHidden = true
        lastMessageDateLabel.text = nil
        readStatusImageView.image = nil
        readStatusImageView.isHidden = true
        pinnedImageView.isHidden = false
    }
    
    
    // MARK: - Setup
    
    private func setupViews() {
        avatarImageView.contentMode = .scaleAspectFill
        avatarImageView.clipsToBounds = true
        
        titleLabel.font = .systemFont(ofSize: 16, weight: .medium)
        titleLabel.numberOfLines = 1
        
        subtitleLabel.font = .systemFont(ofSize: 15, weight: .regular)
        subtitleLabel.textColor = .secondaryLabel
        subtitleLabel.numberOfLines = 2
        
        lastMessageDateLabel.font = .systemFont(ofSize: 14, weight: .regular)
        lastMessageDateLabel.textColor = .secondaryLabel
        
        readStatusImageView.contentMode = .scaleAspectFit
        readStatusImageView.tintColor = .systemBlue
        readStatusImageView.isHidden = true
        
        topRightStackView.addArrangedSubview(readStatusImageView)
        topRightStackView.addArrangedSubview(lastMessageDateLabel)
        
        topRightStackView.axis = .horizontal
        topRightStackView.spacing = 4.4
        
        unreadMessagesCountLabel.font = .systemFont(ofSize: 13, weight: .semibold)
        unreadMessagesCountLabel.textColor = .white
        unreadMessagesCountLabel.textAlignment = .center
        unreadMessagesCountLabel.layer.masksToBounds = true
        unreadMessagesCountLabel.isHidden = true

        bottomRightStackView.addArrangedSubview(unreadMessagesCountLabel)
        bottomRightStackView.addArrangedSubview(pinnedImageView)

        bottomRightStackView.axis = .horizontal
        bottomRightStackView.spacing = 4.4

        bottomSeparator.backgroundColor = .quaternaryLabel
        
        contentView.addSubview(avatarImageView)
        
        contentView.addSubview(topRightStackView)
        contentView.addSubview(bottomRightStackView)

        contentView.addSubview(titleLabel)
        contentView.addSubview(subtitleLabel)
        
        contentView.addSubview(bottomSeparator)
    }
    
    private func setupLayout() {
        avatarImageView.translatesAutoresizingMaskIntoConstraints = false
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        subtitleLabel.translatesAutoresizingMaskIntoConstraints = false
        topRightStackView.translatesAutoresizingMaskIntoConstraints = false
        bottomRightStackView.translatesAutoresizingMaskIntoConstraints = false
        bottomSeparator.translatesAutoresizingMaskIntoConstraints = false

        NSLayoutConstraint.activate([
            // avatar
            avatarImageView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 9),
            avatarImageView.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 7),
            avatarImageView.widthAnchor.constraint(equalToConstant: 60),
            avatarImageView.heightAnchor.constraint(equalToConstant: 60),
            
            // TOP RIGHT (дата + галочка)
            topRightStackView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -10),
            topRightStackView.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 10),

            // BOTTOM RIGHT (badge + pin) – по центру subtitle
            bottomRightStackView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -10),
            bottomRightStackView.centerYAnchor.constraint(equalTo: subtitleLabel.centerYAnchor),

            // TITLE
            titleLabel.leadingAnchor.constraint(equalTo: avatarImageView.trailingAnchor, constant: 10),
            titleLabel.trailingAnchor.constraint(lessThanOrEqualTo: topRightStackView.leadingAnchor, constant: -10),
            titleLabel.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 10),

            // SUBTITLE
            subtitleLabel.leadingAnchor.constraint(equalTo: titleLabel.leadingAnchor),
            subtitleLabel.trailingAnchor.constraint(lessThanOrEqualTo: bottomRightStackView.leadingAnchor, constant: -10),
            subtitleLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 2),
            subtitleLabel.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -8),

            // SEPARATOR
            bottomSeparator.leadingAnchor.constraint(equalTo: titleLabel.leadingAnchor),
            bottomSeparator.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),
            bottomSeparator.bottomAnchor.constraint(equalTo: contentView.bottomAnchor),
            bottomSeparator.heightAnchor.constraint(equalToConstant: 1),
        ])

        avatarImageView.layer.cornerRadius = 30
    }
    
    private func getShortDate(date: Date) -> String {
        let calendar = Calendar.current
        let now = Date()
        
        // ——— 1. SAME DAY → "15:30"
        if calendar.isDate(date, inSameDayAs: now) {
            let formatter = DateFormatter()
            formatter.dateFormat = "HH:mm"
            return formatter.string(from: date)
        }
        
        // ——— 2. LESS THAN ONE WEEK → "Fri"
        if let diff = calendar.dateComponents([.day], from: date, to: now).day,
           diff < 7 {
            let formatter = DateFormatter()
            formatter.dateFormat = "EEE"   // "Mon", "Tue", "Fri", etc.
            formatter.locale = Locale(identifier: "en_US_POSIX")
            return formatter.string(from: date)
        }
        
        // ——— 3. SAME YEAR → "9/29"
        if calendar.component(.year, from: date) ==
            calendar.component(.year, from: now) {
            let formatter = DateFormatter()
            formatter.dateFormat = "M/d"
            return formatter.string(from: date)
        }
        
        // ——— 4. OLDER → "9/29/2012"
        let formatter = DateFormatter()
        formatter.dateFormat = "M/d/yyyy"
        return formatter.string(from: date)
    }
    
}

