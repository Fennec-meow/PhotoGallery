import UIKit

extension String {
    
    func formattedDate() -> String {
        let formatter = ISO8601DateFormatter()
        
        guard let date = formatter.date(from: self) else { return self }
        
        let output = DateFormatter()
        output.dateFormat = "dd.MM.yyyy"
        
        return output.string(from: date)
    }
}
