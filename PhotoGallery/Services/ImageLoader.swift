import UIKit

final class ImageLoader {
    
    // MARK: Public Property
    
    static let shared = ImageLoader()
    
    // MARK: Private Property
    
    private let cache = NSCache<NSString, UIImage>()
    
    // MARK: Constructor
    
    private init() {}
}

// MARK: - Public Methods

extension ImageLoader {
    
    func loadImage(
        from urlString: String,
        completion: @escaping(UIImage?) -> Void
    ) {
        
        if let image = cache.object(forKey: urlString as NSString) {
            completion(image)
            return
        }
        
        guard let url = URL(string: urlString) else {
            completion(nil)
            return
        }
        
        var request = URLRequest(url: url)
        
        if let token = TokenStorage.shared.accessToken {
            request.setValue(
                "Bearer \(token)",
                forHTTPHeaderField: "Authorization"
            )
            print("IMAGE TOKEN:", TokenStorage.shared.accessToken ?? "nil")
        }
        
        if let token = TokenStorage.shared.accessToken {
            print("IMAGE TOKEN:", token)
        } else {
            print("NO TOKEN")
        }
        
        
        URLSession.shared.dataTask(with: request) { data, _, error in
            
            if let error {
                print(error)
            }
            
            guard
                let data,
                let image = UIImage(data: data)
            else {
                DispatchQueue.main.async {
                    completion(nil)
                }
                return
            }
            
            self.cache.setObject(
                image,
                forKey: urlString as NSString
            )
            
            DispatchQueue.main.async {
                completion(image)
            }
        }.resume()
    }
}
