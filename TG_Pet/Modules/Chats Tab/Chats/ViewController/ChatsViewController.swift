import UIKit
import Combine

class ChatsViewController: UIViewController {
    
    private let searchController = UISearchController(searchResultsController: nil)
    private let tableView: UITableView = UITableView()
    
    let vm: ChatsViewModel
    
    private var cancellables = Set<AnyCancellable>()
    
    init(vm: ChatsViewModel) {
        self.vm = vm
        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        setupNavBar()
        setupSearchController()
        setupTableView()
        bindViewModel()
    }
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        
        vm.handle(.updateDataFromStore)
        
        tableView.reloadData()
    }
    
    private func setupSearchController() {
        searchController.searchResultsUpdater = self
        searchController.obscuresBackgroundDuringPresentation = false
        searchController.searchBar.placeholder = "Search for messages or users"
        navigationItem.searchController = searchController
        navigationItem.hidesSearchBarWhenScrolling = false
        definesPresentationContext = true
    }
    
    private func bindViewModel() {
        vm.$chats
            .receive(on: RunLoop.main)
            .sink { [weak self] _ in
                self?.tableView.reloadData()
            }
            .store(in: &cancellables)
    }
    
    private func setupNavBar() {
        title = "Chats"
        
        navigationItem.leftBarButtonItem = UIBarButtonItem(
            title: "Edit",
            style: .plain,
            target: self,
            action: #selector(editTapped)
        )
        
        navigationItem.rightBarButtonItem = UIBarButtonItem(
            image: UIImage.startChat,
            style: .plain,
            target: self,
            action: #selector(composeTapped)
        )
    }
    
    @objc private func editTapped() {
        vm.handle(.editAction)
    }
    
    @objc private func composeTapped() {
        vm.handle(.composeAction)
    }
    
    private func setupTableView() {
        tableView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(tableView)
        
        NSLayoutConstraint.activate([
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            tableView.topAnchor.constraint(equalTo: view.topAnchor),
            tableView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
        
        tableView.delegate = self
        tableView.dataSource = self
        tableView.separatorStyle = .none
        
        tableView.register(ChatCell.self, forCellReuseIdentifier: Constants.chatCellIdentifier)
    }
}

extension ChatsViewController: UITableViewDelegate, UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return vm.filteredChats.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let chat = vm.filteredChats[indexPath.row]
        
        let cell = tableView.dequeueReusableCell(
            withIdentifier: Constants.chatCellIdentifier,
            for: indexPath
        ) as! ChatCell
        
        cell.configure(with: chat, store: vm.store)
        
        return cell
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        let chat = vm.filteredChats[indexPath.row]
        
        let chatVC = ChatViewController(vm: ChatViewModel(chat: chat, store: vm.store))
        navigationController?.pushViewController(chatVC, animated: true)
    }
    
    func tableView(_ tableView: UITableView, leadingSwipeActionsConfigurationForRowAt indexPath: IndexPath) -> UISwipeActionsConfiguration? {
        
        let chat = vm.filteredChats[indexPath.row]

        // toggle read
        let toggleReadAction = UIContextualAction(
            style: .normal,
            title: chat.unreadCount == 0 ? "Read" : "Unread"
        ) { [weak self] _, _, completion in
            guard let self else { return }
            self.vm.handle(.muteAction(chat))
            completion(true)
        }
        toggleReadAction.image = UIImage(systemName: chat.unreadCount == 0 ? "envelope.open.fill" : "envelope.badge.fill")
        toggleReadAction.backgroundColor = .systemBlue
        
        // pin
        let pinAction = UIContextualAction(
            style: .normal,
            title: chat.isPinned ? "Unpin" : "Pin"
        ) { [weak self] _, _, completion in
            guard let self else { return }
            self.vm.handle(.pinAction(chat))
            completion(true)
        }
        pinAction.image = UIImage(systemName: chat.isPinned ? "pin.slash.fill" : "pin.fill")
        pinAction.backgroundColor = .systemGreen
        
        let configuration = UISwipeActionsConfiguration(
            actions: [toggleReadAction, pinAction]
        )
        
        return configuration
        
    }
    
    
    func tableView(_ tableView: UITableView, trailingSwipeActionsConfigurationForRowAt indexPath: IndexPath) -> UISwipeActionsConfiguration? {
        let chat = vm.filteredChats[indexPath.row]
        
        // mute
        let muteAction = UIContextualAction(
            style: .normal,
            title: chat.isMuted ? "Unmute" : "Mute"
        ) { [weak self] _, _, completion in
            guard let self else { return }
            self.vm.handle(.muteAction(chat))
            completion(true)
        }
        muteAction.image = UIImage(systemName: chat.isMuted ? "speaker.slash.fill" : "speaker.fill")
        muteAction.backgroundColor = .systemOrange
        
        // delete
        let deleteAction = UIContextualAction(
            style: .destructive,
            title: "Delete"
        ) { [weak self] _, _, completion in
            guard let self else { return }
            self.vm.handle(.deleteAction(chat))
            completion(true)
        }
        deleteAction.image = UIImage(systemName: "trash.fill")
        deleteAction.backgroundColor = .systemRed
        
        // archive
        let archiveAction = UIContextualAction(
            style: .normal,
            title: chat.isArchived ? "Unarchive" : "Archive"
        ) { [weak self] _, _, completion in
            guard let self else { return }
            self.vm.handle(.archiveAction(chat))
            completion(true)
        }
        archiveAction.image = UIImage(systemName: chat.isArchived ? "archivebox.fill" : "archivebox")
        archiveAction.backgroundColor = .systemGray
        
        let configuration = UISwipeActionsConfiguration(
            actions: [archiveAction, deleteAction, muteAction]
        )
        
        return configuration
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return 76
    }
}

extension ChatsViewController: UISearchResultsUpdating {
    func updateSearchResults(for searchController: UISearchController) {
        vm.searchText = searchController.searchBar.text ?? ""
        tableView.reloadData()
    }
}


final class PaddedLabel: UILabel {
    var contentInsets = UIEdgeInsets(top: 2, left: 5.5, bottom: 2, right: 5.5)

    override func drawText(in rect: CGRect) {
        super.drawText(in: rect.inset(by: contentInsets))
    }

    override var intrinsicContentSize: CGSize {
        let size = super.intrinsicContentSize
        return CGSize(
            width: size.width + contentInsets.left + contentInsets.right,
            height: size.height + contentInsets.top + contentInsets.bottom
        )
    }
}

private enum Constants {
    static let chatCellIdentifier = "ChatCell"
}
