import UIKit

final class TabBarController: UITabBarController {
    
    // MARK: Lifecycle
    
    override func viewDidLoad() {
        super.viewDidLoad()
        mode = .tabBar
        
        setupViewControllers()
        setupUI()
    }
}

// MARK: - Private Methods

private extension TabBarController {
    
    func setupViewControllers() {
        
        let newPhotoVC = NewPhotoViewController()
        newPhotoVC.tabBarItem = UITabBarItem(
            title: "New",
            image: UIImage(systemName: "photo"),
            selectedImage: nil
        )
        
        let popularPhotoVC = PopularPhotoViewController()
        popularPhotoVC.tabBarItem = UITabBarItem(
            title: "Popular",
            image: UIImage(systemName: "star"),
            selectedImage: nil
        )
        
        viewControllers = [
            UINavigationController(rootViewController: newPhotoVC),
            UINavigationController(rootViewController: popularPhotoVC)
        ]
    }
    
    func setupUI() {
        let appearance = UITabBarAppearance()
        appearance.configureWithOpaqueBackground()
        appearance.backgroundColor = .ypWhite
        
        // Неактивные
        appearance.stackedLayoutAppearance.normal.iconColor = .ypGrey
        appearance.stackedLayoutAppearance.normal.titleTextAttributes = [
            .foregroundColor: UIColor.ypGrey
        ]
        
        // Активная
        appearance.stackedLayoutAppearance.selected.iconColor = .ypMain
        appearance.stackedLayoutAppearance.selected.titleTextAttributes = [
            .foregroundColor: UIColor.ypMain
        ]
        
        tabBar.standardAppearance = appearance
    }
}
