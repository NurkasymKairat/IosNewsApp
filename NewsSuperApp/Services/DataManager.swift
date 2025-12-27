import Foundation

class DataManager {
    
    static let shared = DataManager()
    
    private enum Keys {
        static let notes = "saved_notes"
        static let savedArticles = "saved_articles"
    }
    
    private let defaults = UserDefaults.standard
    private let encoder = JSONEncoder()
    private let decoder = JSONDecoder()
    
    private init() {}
    
    func getAllNotes() -> [Note] {
        guard let data = defaults.data(forKey: Keys.notes) else {
            return []
        }
        
        do {
            let notes = try decoder.decode([Note].self, from: data)
            return notes.sorted { $0.updatedAt > $1.updatedAt }
        } catch {
            print("Error decoding notes: \(error)")
            return []
        }
    }
    
    func saveNote(_ note: Note) {
        var notes = getAllNotes()
        notes.append(note)
        saveNotes(notes)
    }
    
    func updateNote(_ note: Note) {
        var notes = getAllNotes()
        if let index = notes.firstIndex(where: { $0.id == note.id }) {
            var updatedNote = note
            updatedNote.updatedAt = Date()
            notes[index] = updatedNote
            saveNotes(notes)
        }
    }
    
    func deleteNote(withId id: String) {
        var notes = getAllNotes()
        notes.removeAll { $0.id == id }
        saveNotes(notes)
    }
    
    func deleteNote(at index: Int) {
        var notes = getAllNotes()
        guard index >= 0 && index < notes.count else { return }
        notes.remove(at: index)
        saveNotes(notes)
    }
    
    func getNote(withId id: String) -> Note? {
        return getAllNotes().first { $0.id == id }
    }
    
    func searchNotes(query: String) -> [Note] {
        let allNotes = getAllNotes()
        if query.isEmpty {
            return allNotes
        }
        return allNotes.filter {
            $0.title.localizedCaseInsensitiveContains(query) ||
            $0.content.localizedCaseInsensitiveContains(query)
        }
    }
    
    private func saveNotes(_ notes: [Note]) {
        do {
            let data = try encoder.encode(notes)
            defaults.set(data, forKey: Keys.notes)
        } catch {
            print("Error encoding notes: \(error)")
        }
    }
    
    func getSavedArticles() -> [Article] {
        guard let data = defaults.data(forKey: Keys.savedArticles) else {
            return []
        }
        
        do {
            return try decoder.decode([Article].self, from: data)
        } catch {
            print("Error decoding saved articles: \(error)")
            return []
        }
    }
    
    func saveArticle(_ article: Article) {
        var articles = getSavedArticles()
        if !articles.contains(where: { $0.id == article.id }) {
            articles.insert(article, at: 0)
            saveArticles(articles)
        }
    }
    
    func removeArticle(withId id: String) {
        var articles = getSavedArticles()
        articles.removeAll { $0.id == id }
        saveArticles(articles)
    }
    
    func isArticleSaved(_ article: Article) -> Bool {
        return getSavedArticles().contains { $0.id == article.id }
    }
    
    private func saveArticles(_ articles: [Article]) {
        do {
            let data = try encoder.encode(articles)
            defaults.set(data, forKey: Keys.savedArticles)
        } catch {
            print("Error encoding articles: \(error)")
        }
    }
    
    func clearAllNotes() {
        defaults.removeObject(forKey: Keys.notes)
    }
    
    func clearAllSavedArticles() {
        defaults.removeObject(forKey: Keys.savedArticles)
    }
    
    func clearAllData() {
        clearAllNotes()
        clearAllSavedArticles()
        AppSettings.shared.resetToDefaults()
    }
}
