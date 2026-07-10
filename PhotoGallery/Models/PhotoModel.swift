import UIKit

struct Photo: Decodable {
    let file: File
    let user: User?
    
    let description: String?
    let name: String?
    let new: Bool?
    let popular: Bool?
    let id: Int
    let dateCreate: String?
    let dateUpdate: String?
    let deleted: String?
}

struct File: Decodable {
    let path: String
    let id: Int
}

struct User: Decodable {
    let displayName: String
    let id: Int
    let dateCreate: String
    let dateUpdate: String
    let deleted: String?
}
