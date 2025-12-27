import Foundation

struct Note: Codable, Identifiable {
    let id: String
    var title: String
    var content: String
    var createdAt: Date
    var updatedAt: Date
    
    init(id: String = UUID().uuidString, title: String, content: String, createdAt: Date = Date(), updatedAt: Date = Date()) {
        self.id = id
        self.title = title
        self.content = content
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }
    
    var formattedCreatedAt: String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .short
        return formatter.string(from: createdAt)
    }
    
    var formattedUpdatedAt: String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .short
        return formatter.string(from: updatedAt)
    }
    
    var contentPreview: String {
        if content.count > 100 {
            return String(content.prefix(100)) + "..."
        }
        return content
    }
}
