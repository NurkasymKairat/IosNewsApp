import Foundation

struct NewsResponse: Codable {
    let status: String
    let news: [Article]
}

struct Article: Codable {
    let id: String
    let title: String
    let description: String?
    let url: String
    let author: String?
    let image: String?
    let language: String?
    let category: [String]?
    let published: String
    
    var formattedDate: String {
        let inputFormatter = ISO8601DateFormatter()
        inputFormatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        
        if let date = inputFormatter.date(from: published) {
            let outputFormatter = DateFormatter()
            outputFormatter.dateStyle = .medium
            outputFormatter.timeStyle = .short
            return outputFormatter.string(from: date)
        }
        
        let altFormatter = DateFormatter()
        altFormatter.dateFormat = "yyyy-MM-dd HH:mm:ss Z"
        if let date = altFormatter.date(from: published) {
            let outputFormatter = DateFormatter()
            outputFormatter.dateStyle = .medium
            outputFormatter.timeStyle = .short
            return outputFormatter.string(from: date)
        }
        
        return published
    }
    
    var safeDescription: String {
        return description ?? "No description available"
    }
    
    var safeAuthor: String {
        return author ?? "Unknown Author"
    }
    
    var categoryString: String {
        return category?.joined(separator: ", ") ?? "General"
    }
}
