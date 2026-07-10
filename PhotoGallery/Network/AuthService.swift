import UIKit

final class AuthService {
    
    // MARK: Public Property
    
    static let shared = AuthService()
    
    // MARK: Constructor
    
    private init() {}
}

// MARK: - Public Methods

extension AuthService {
    
    func login(completion: @escaping(Result<Void, Error>) -> Void) {
        
        guard let url = URL(string: "\(API.baseURL)/token") else {
            completion(.failure(URLError(.badURL)))
            return
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        
        let body = [
            "grant_type": "password",
            "username": API.username,
            "password": API.password,
            "client_id": API.clientID,
            "client_secret": API.clientSecret
        ]
        
        request.httpBody = body
            .map { "\($0.key)=\($0.value)" }
            .joined(separator: "&")
            .data(using: .utf8)
        
        request.setValue(
            "application/x-www-form-urlencoded",
            forHTTPHeaderField: "Content-Type"
        )
        
        URLSession.shared.dataTask(with: request) { data, response, error in
            
            if let error {
                DispatchQueue.main.async {
                    completion(.failure(error))
                }
                return
            }
            
            guard let data else {
                DispatchQueue.main.async {
                    completion(.failure(URLError(.badServerResponse)))
                }
                return
            }
            
            do {
                
                let token = try JSONDecoder().decode(
                    TokenResponse.self,
                    from: data
                )
                
                TokenStorage.shared.accessToken = token.accessToken
                TokenStorage.shared.refreshToken = token.refreshToken
                
                DispatchQueue.main.async {
                    completion(.success(()))
                }
                
            } catch {
                DispatchQueue.main.async {
                    completion(.failure(error))
                }
            }
        }.resume()
    }
}
