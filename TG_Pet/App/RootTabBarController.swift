import UIKit

class RootTabBarController: UITabBarController {
    
    private let store: ChatDataStore
    
    init(store: ChatDataStore = .shared) {
        self.store = store
        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupTabs()
        
        setupTabBarAppearance()
    }
    
    private func setupTabs() {
        let store = ChatDataStore.shared
        let currentUser = store.user(withId: store.currentUserId)!

        let contacts = ContactsNavigationController(rootViewController: ContactsViewController(store: store))
        
        contacts.tabBarItem = UITabBarItem(
            title: "Contacts",
            image: UIImage(named: "contacts_icon"),
            selectedImage: UIImage(named: "contacts_icon_selected")
        )
        
        let calls = CallsNavigationController(rootViewController: CallsViewController(store: store))
        calls.tabBarItem = UITabBarItem(
            title: "Calls",
            image: UIImage(named: "calls_icon"),
            selectedImage: UIImage(named: "calls_icon_selected")
        )

        let chatsVM = ChatsViewModel(store: store)
        let chats = ChatsNavigationController(rootViewController: ChatsViewController(vm: chatsVM))
        chats.tabBarItem = UITabBarItem(
            title: "Chats",
            image: UIImage(named: "chats_icon"),
            selectedImage: UIImage(named: "chats_icon_selected")
        )
        
        
        let unreadCount = store.chatsForCurrentUser().map(\.unreadCount).reduce(0, +)
        
        chats.tabBarItem.badgeValue = unreadCount > 99 ? "99+" : "\(unreadCount)"
        chats.tabBarItem.badgeColor = .systemRed
        
        var avatarImage: UIImage
        
        if let avatarAssetName = currentUser.avatarAssetName,
           let avatar = UIImage(named: avatarAssetName) {
            
            let targetSize = CGSize(width: 25, height: 25)
            let renderer = UIGraphicsImageRenderer(size: targetSize)
            
            avatarImage = renderer.image { _ in
                let rect = CGRect(origin: .zero, size: targetSize)
                
                UIBezierPath(ovalIn: rect).addClip()
                
                avatar.draw(in: rect)
            }
            
            avatarImage = avatarImage.withRenderingMode(.alwaysOriginal)
            
        } else {
            avatarImage = UIImage(systemName: "gear") ?? UIImage()
        }
        
        let settings = SettingsNavigationController(rootViewController: SettingsViewController(store: store))
        
        settings.tabBarItem = UITabBarItem(
            title: "Settings",
            image: avatarImage,
            selectedImage: avatarImage
        )

        
        viewControllers = [contacts, calls, chats, settings]
       
        selectedIndex = 2
    }
    
    private func setupTabBarAppearance() {
        let appearance = UITabBarAppearance()
        
        appearance.configureWithOpaqueBackground()
        appearance.backgroundColor = .white
        
        let normalAttrs: [NSAttributedString.Key: Any] = [
            .foregroundColor: UIColor.gray,
            .font: UIFont.systemFont(ofSize: 11, weight: .regular)
        ]

        let selectedAttrs: [NSAttributedString.Key: Any] = [
            .foregroundColor: UIColor.black,
            .font: UIFont.systemFont(ofSize: 11, weight: .semibold)
        ]

        appearance.stackedLayoutAppearance.normal.titleTextAttributes = normalAttrs
        appearance.stackedLayoutAppearance.selected.titleTextAttributes = selectedAttrs

        appearance.inlineLayoutAppearance.normal.titleTextAttributes = normalAttrs
        appearance.inlineLayoutAppearance.selected.titleTextAttributes = selectedAttrs

        appearance.compactInlineLayoutAppearance.normal.titleTextAttributes = normalAttrs
        appearance.compactInlineLayoutAppearance.selected.titleTextAttributes = selectedAttrs

        tabBar.standardAppearance = appearance
        tabBar.scrollEdgeAppearance = appearance

        tabBar.tintColor = .systemBlue
        tabBar.unselectedItemTintColor = .lightGray

        tabBar.itemPositioning = .fill
    }
}
