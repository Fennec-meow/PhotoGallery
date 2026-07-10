import UIKit

final class NetworkService {
    
    // MARK: Public Property
    
    static let shared = NetworkService()
    
    // MARK: Constructor
    
    private init() {}
}

// MARK: - Public Methods

extension NetworkService {
    
    func request(
        url: URL,
        completion: @escaping(Result<Data, Error>) -> Void
    ) {
        
        var request = URLRequest(url: url)
        
        if let token = TokenStorage.shared.accessToken {
            request.setValue(
                "Bearer \(token)",
                forHTTPHeaderField: "Authorization"
            )
        }
        
        URLSession.shared.dataTask(with: request) { data, response, error in
            
            if let error {
                print(error.localizedDescription)
                
                DispatchQueue.main.async {
                    completion(.failure(error))
                }
                return
            }
            
            guard let response = response as? HTTPURLResponse else {
                
                DispatchQueue.main.async {
                    completion(.failure(URLError(.badServerResponse)))
                }
                return
            }
            
            print("STATUS:", response.statusCode)
            
            guard (200...299).contains(response.statusCode) else {
                
                DispatchQueue.main.async {
                    completion(.failure(URLError(.badServerResponse)))
                }
                return
            }
            
            guard let data else {
                
                DispatchQueue.main.async {
                    completion(.failure(URLError(.badServerResponse)))
                }
                return
            }
            
            DispatchQueue.main.async {
                completion(.success(data))
            }
        }.resume()
    }
}
