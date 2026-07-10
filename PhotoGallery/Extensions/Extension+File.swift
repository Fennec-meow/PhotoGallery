import UIKit

extension File {
    
    var fullPath: String {
        "\(API.baseURL)/uploads/\(path)"
    }
}
