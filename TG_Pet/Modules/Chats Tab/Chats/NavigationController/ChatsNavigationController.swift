import UIKit

class ChatsNavigationController: UINavigationController {
    
    override func viewDidLoad() {
        super.viewDidLoad()
        self.navigationBar.prefersLargeTitles = false
        navigationBar.isTranslucent = false
        view.backgroundColor = .systemBackground
    }
    
}
