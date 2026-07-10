import UIKit

class SceneDelegate: UIResponder, UIWindowSceneDelegate {
    
    var window: UIWindow?
    
    func scene(
        _ scene: UIScene,
        willConnectTo session: UISceneSession,
        options connectionOptions: UIScene.ConnectionOptions
    ) {
        
        guard let windowScene = scene as? UIWindowScene else {
            return
        }
        
        loginIfNeeded { [weak self] in
            
            DispatchQueue.main.async {
                
                let window = UIWindow(windowScene: windowScene)
                window.rootViewController = TabBarController()
                
                self?.window = window
                window.makeKeyAndVisible()
            }
        }
    }
}

// MARK: - Private Methods

private extension SceneDelegate {
    
    func loginIfNeeded(
        completion: @escaping () -> Void
    ) {
        AuthService.shared.login { result in
            switch result {
            case .success:
                completion()
                
            case .failure(let error):
                print(error)
                completion()
            }
        }
    }
}
