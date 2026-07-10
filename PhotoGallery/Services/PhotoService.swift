import UIKit

final class PhotoService {
    
    // MARK: Public Property
    
    static let shared = PhotoService()
    
    // MARK: Constructor
    
    private init() {}
}

// MARK: - Public Methods

extension PhotoService {
    
    func fetchPhotos(
        page: Int,
        new: Bool? = nil,
        popular: Bool? = nil,
        completion: @escaping(Result<HydraResponse, Error>) -> Void
    ) {
        
        var components = URLComponents(string: "\(API.baseURL)/photos")!
        var queryItems: [URLQueryItem] = [
            URLQueryItem(name: "page", value: "\(page)"),
            URLQueryItem(name: "itemsPerPage", value: "10")
        ]
        
        if let new {
            
            queryItems.append(
                URLQueryItem(name: "new", value: "\(new)")
            )
        }
        
        if let popular {
            
            queryItems.append(
                URLQueryItem(name: "popular", value: "\(popular)")
            )
        }
        
        components.queryItems = queryItems
        
        guard let url = components.url else { return }
        
        NetworkService.shared.request(url: url) { result in
            
            switch result {
            case .success(let data):
                
                do {
                    print(String(data: data, encoding: .utf8) ?? "")
                    
                    let response = try JSONDecoder().decode(
                        HydraResponse.self,
                        from: data
                    )
                    print(String(data: data, encoding: .utf8)!)
                    
                    completion(.success(response))
                } catch {
                    completion(.failure(error))
                }
                
            case .failure(let error):
                completion(.failure(error))
            }
        }
    }
    
    func fetchPhoto(
        id: Int,
        completion: @escaping (Result<Photo, Error>) -> Void
    ) {
        
        guard let url = URL(string: "\(API.baseURL)/photos/\(id)") else { return }
        
        NetworkService.shared.request(url: url) { result in
            switch result {
            case .success(let data):
                
                do {
                    let photo = try JSONDecoder().decode(
                        Photo.self,
                        from: data
                    )
                    completion(.success(photo))
                } catch {
                    completion(.failure(error))
                }
                
            case .failure(let error):
                completion(.failure(error))
            }
        }
    }
}
