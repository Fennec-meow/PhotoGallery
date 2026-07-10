import UIKit

struct HydraResponse: Decodable {
    
    let members: [Photo]
    let totalItems: Int
    
    enum CodingKeys: String, CodingKey {
        case members = "hydra:member"
        case totalItems = "hydra:totalItems"
    }
}
