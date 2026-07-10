import UIKit

final class NewPhotoViewController: BasePhotoViewController {
    
    override var isNew: Bool? {
        true
    }
    
    // MARK: Lifecycle
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        title = "New"
    }
}
