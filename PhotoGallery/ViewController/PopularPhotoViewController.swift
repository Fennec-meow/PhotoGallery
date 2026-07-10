import UIKit

final class PopularPhotoViewController: BasePhotoViewController {
    
    override var isPopular: Bool? {
        true
    }
    
    // MARK: Lifecycle
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        title = "Popular"
    }
}
