import UIKit
import Combine

final class ChatViewController: UIViewController {
    private let tableView: UITableView = UITableView()
    let vm: ChatViewModel
    
    private var cancellables = Set<AnyCancellable>()
    
    private let nameLabel = UILabel()
    private let statusLabel = UILabel()
    private let avatarButton = UIButton()
    
    init(vm: ChatViewModel) {
        self.vm = vm
        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        self.tabBarController?.tabBar.isHidden = true
    }
    
    private var didScrollInitially = false

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        if !didScrollInitially {
            didScrollInitially = true
            scrollToBottom(animated: false)
        }
        
        vm.handle(.markChatAsRead)
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        self.tabBarController?.tabBar.isHidden = false
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        setupNavBar()
        setupTableView()
        setupBackground()
        
        messageInputBar.onSendTapped = { [weak self] text in
            guard let self = self else { return }

            let store = self.vm.store
            let currentUserId = store.currentUserId

            let newMessage = Message(
                id: UUID().uuidString,
                chatId: self.vm.chat.id,
                senderId: currentUserId,
                text: text,
                imageAssetName: nil,
                fileURL: nil,
                voiceNoteURL: nil,
                createdAt: Date(),
                timeOfLastEdit: nil,
                isRead: false,
                replyToMessageId: nil
            )

            store.addMessage(newMessage)

            self.vm.append(message: newMessage)

            let newRow = self.vm.messages.count - 1
            
            let newIndexPath = IndexPath(row: newRow, section: 0)

            self.tableView.performBatchUpdates({
                self.tableView.insertRows(at: [newIndexPath], with: .automatic)

                if newRow > 0 {
                    let prevIndexPath = IndexPath(row: newRow - 1, section: 0)
                    self.tableView.reloadRows(at: [prevIndexPath], with: .none)
                }
            }, completion: { _ in
                self.scrollToBottom(animated: true)
            })
        }
    }
    
    private func scrollToBottom(animated: Bool) {
        let lastRow = vm.messages.count - 1
        guard lastRow >= 0 else { return }
        
        let indexPath = IndexPath(row: lastRow, section: 0)
        tableView.scrollToRow(at: indexPath, at: .bottom, animated: animated)
    }
    
    private func setupNavBar() {
        view.backgroundColor = .systemBackground
        
        // left button (back)
        let backButton = UIButton(type: .system)
        backButton.setImage(UIImage(systemName: "chevron.left"), for: .normal)
        backButton.setTitle(" Chats", for: .normal)
        backButton.titleLabel?.font = UIFont.systemFont(ofSize: 17)
        backButton.tintColor = .black
        backButton.addTarget(self, action: #selector(backTapped), for: .touchUpInside)
        backButton.sizeToFit()
        
        navigationItem.leftBarButtonItem = UIBarButtonItem(customView: backButton)
        
        nameLabel.text = vm.chat.title
        nameLabel.textColor = .label
        nameLabel.font = UIFont.systemFont(ofSize: 17, weight: .medium)
        nameLabel.textAlignment = .center
        
        statusLabel.text = makeLastSeenText()
        statusLabel.font = UIFont.systemFont(ofSize: 13, weight: .regular)
        statusLabel.textColor = .secondaryLabel
        statusLabel.textAlignment = .center
        
        let titleStack = UIStackView(arrangedSubviews: [nameLabel, statusLabel])
        titleStack.axis = .vertical
        titleStack.spacing = -2
        titleStack.alignment = .center
        
        navigationItem.titleView = titleStack
        
        configureAvatarButton()
    }
    
    @objc private func backTapped() {
        navigationController?.popViewController(animated: true)
    }
    
    @objc private func avatarTapped() {
        vm.handle(.avatarTapped)
    }
    
    private func configureAvatarButton() {
        let chat = vm.chat
        let store = vm.store
        var image: UIImage?
        
        switch chat.type {
        case .savedMessages:
            image = UIImage(named: "saved_avatar")
        case .direct:
            let currentUserId = store.currentUserId
            if let otherUserId = chat.participantIds.first(where: { $0 != currentUserId }),
               let otherUser = store.user(withId: otherUserId),
               let avatarName = otherUser.avatarAssetName {
                image = UIImage(named: avatarName)
            } else {
                image = UIImage(named: "default_user")
            }
        case .group:
            image = UIImage(named: chat.avatarAssetName ?? "default_group")
        case .channel:
            image = UIImage(named: chat.avatarAssetName ?? "default_channel")
        }
        
        avatarButton.setImage(image?.withRenderingMode(.alwaysOriginal), for: .normal)
        avatarButton.imageView?.contentMode = .scaleAspectFill
        avatarButton.imageView?.clipsToBounds = true
        avatarButton.contentHorizontalAlignment = .fill
        avatarButton.contentVerticalAlignment = .fill
        avatarButton.imageEdgeInsets = .zero
        avatarButton.clipsToBounds = true
        avatarButton.layer.cornerRadius = 37 / 2
        avatarButton.addTarget(self, action: #selector(avatarTapped), for: .touchUpInside)
        
        let container = UIView(frame: CGRect(x: 0, y: 0, width: 37, height: 37))
        avatarButton.frame = container.bounds
        avatarButton.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        container.addSubview(avatarButton)
        
        let item = UIBarButtonItem(customView: container)
        navigationItem.rightBarButtonItem = item
    }
    
    private func makeLastSeenText() -> String {
        guard vm.chat.type == .direct else { return "" }
        
        let store = vm.store
        let currentUserId = store.currentUserId
        guard let otherUserId = vm.chat.participantIds.first(where: { $0 != currentUserId }),
              let otherUser = store.user(withId: otherUserId) else {
            return ""
        }
        
        guard let lastSeen = otherUser.lastSeenDate else {
            return "last seen recently"
        }
        
        let now = Date()
        let interval = now.timeIntervalSince(lastSeen)
        
        // < 1 мин
        if interval < 60 {
            return "last seen just now"
        }
        
        // < 1 часа
        if interval < 3600 {
            let minutes = Int(interval / 60)
            return "last seen \(minutes) minute\(minutes == 1 ? "" : "s") ago"
        }
        
        // < 24 часов
        if interval < 24 * 3600 {
            let hours = Int(interval / 3600)
            return "last seen \(hours) hour\(hours == 1 ? "" : "s") ago"
        }
        
        let calendar = Calendar.current
        let days = calendar.dateComponents([.day], from: lastSeen, to: now).day ?? 0
        
        let df = DateFormatter()
        df.locale = Locale(identifier: "en_US_POSIX")
        
        // 1–6 дней: "on Friday"
        if days < 7 {
            df.dateFormat = "EEEE" // Friday, Saturday, ...
            let weekday = df.string(from: lastSeen)
            return "last seen on \(weekday)"
        }
        
        // больше недели
        let thisYear = calendar.component(.year, from: now)
        let lastYear = calendar.component(.year, from: lastSeen)
        
        if thisYear == lastYear {
            df.dateFormat = "d MMMM" // "12 November"
            let dateString = df.string(from: lastSeen)
            return "last seen \(dateString)"
        } else {
            df.dateFormat = "d MMMM yyyy" // "12 November 2024"
            let dateString = df.string(from: lastSeen)
            return "last seen \(dateString)"
        }
    }
        
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        if tableView.backgroundView == nil {
            setupBackground()
        }
    }

    
    private func setupTableView() {
        view.addSubview(tableView)
        tableView.translatesAutoresizingMaskIntoConstraints = false
        
        view.addSubview(messageInputBar)
        messageInputBar.translatesAutoresizingMaskIntoConstraints = false
    
        let justView = UIView()
        justView.backgroundColor = UIColor(
            red: 246/255,
            green: 246/255,
            blue: 246/255,
            alpha: 1
        )
        
        view.addSubview(justView)
        justView.translatesAutoresizingMaskIntoConstraints = false
        
        NSLayoutConstraint.activate([
            justView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            justView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            justView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            justView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor),
            
            messageInputBar.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            messageInputBar.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            messageInputBar.bottomAnchor.constraint(equalTo: justView.topAnchor),
            
            tableView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            tableView.bottomAnchor.constraint(equalTo: messageInputBar.topAnchor)
        ])
        
        tableView.separatorStyle = .none
        tableView.backgroundColor = .clear
        tableView.rowHeight = UITableView.automaticDimension
        tableView.estimatedRowHeight = 44
        
        tableView.dataSource = self
        tableView.delegate = self
        
        tableView.register(MessageCell.self, forCellReuseIdentifier: "message_cell")
    }
    
    let messageInputBar = MessageInputBar(frame: .zero)

    private func setupBackground() {
        let bgImageView = UIImageView(image: UIImage(named: "chat_background"))
        bgImageView.contentMode = .scaleAspectFill
        bgImageView.clipsToBounds = true
        tableView.backgroundView = bgImageView
    }
    
}

extension ChatViewController: UITableViewDelegate, UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return vm.messages.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let message = vm.messages[indexPath.row]
        let repliedTo = vm.repliedMessage(for: message)
        let currentUserId = vm.store.currentUserId
        
        let previous = indexPath.row > 0 ? vm.messages[indexPath.row - 1] : nil
        let next = indexPath.row + 1 < vm.messages.count ? vm.messages[indexPath.row + 1] : nil
        
        let position: BubblePosition = {
            let sameAsPrev = previous?.senderId == message.senderId
            let sameAsNext = next?.senderId == message.senderId
            
            switch (sameAsPrev, sameAsNext) {
            case (false, false): return .single   // одно сообщение
            case (false, true):  return .first    // начало пачки
            case (true, true):   return .middle   // середина
            case (true, false):  return .last     // конец пачки
            }
        }()
        
        guard let cell = tableView.dequeueReusableCell(
            withIdentifier: "message_cell",
            for: indexPath
        ) as? MessageCell else {
            return UITableViewCell()
        }
        
        cell.configure(
            with: message,
            repliedTo: repliedTo,
            currentUserId: currentUserId,
            position: position
        )
        
        return cell
    }
}
