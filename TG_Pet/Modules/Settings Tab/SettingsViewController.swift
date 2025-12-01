import UIKit

class SettingsViewController: UIViewController {

    private let store: ChatDataStore
    
    init(store: ChatDataStore = .shared) {
        self.store = store
        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()

    }
    
}
