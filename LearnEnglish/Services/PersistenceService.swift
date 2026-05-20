import Foundation

class PersistenceService {
    private let userDefaults = UserDefaults.standard
    private let wordsKey = "savedWords"
    private let apiKeyKey = "deepseekAPIKey"
    
    func saveWords(_ words: [Word]) {
        if let encoded = try? JSONEncoder().encode(words) {
            userDefaults.set(encoded, forKey: wordsKey)
        }
    }
    
    func loadWords() -> [Word] {
        guard let data = userDefaults.data(forKey: wordsKey),
              let words = try? JSONDecoder().decode([Word].self, from: data) else {
            return []
        }
        return words
    }
    
    func saveAPIKey(_ key: String) {
        userDefaults.set(key, forKey: apiKeyKey)
    }
    
    func loadAPIKey() -> String? {
        return userDefaults.string(forKey: apiKeyKey)
    }
}
