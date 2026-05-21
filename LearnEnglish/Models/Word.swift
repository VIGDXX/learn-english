import Foundation

struct Word: Identifiable, Codable, Equatable {
    let id: UUID
    let text: String
    let phonetic: String?
    let audioURL: String?
    let definitions: [Definition]
    let createdAt: Date
    var lastReviewedAt: Date?
    var reviewCount: Int
    var isFavorite: Bool
    var tags: [String]
    
    init(
        id: UUID = UUID(),
        text: String,
        phonetic: String? = nil,
        audioURL: String? = nil,
        definitions: [Definition] = [],
        createdAt: Date = Date(),
        lastReviewedAt: Date? = nil,
        reviewCount: Int = 0,
        isFavorite: Bool = false,
        tags: [String] = []
    ) {
        self.id = id
        self.text = text
        self.phonetic = phonetic
        self.audioURL = audioURL
        self.definitions = definitions
        self.createdAt = createdAt
        self.lastReviewedAt = lastReviewedAt
        self.reviewCount = reviewCount
        self.isFavorite = isFavorite
        self.tags = tags
    }
    
    static func == (lhs: Word, rhs: Word) -> Bool {
        lhs.id == rhs.id
    }
}

struct Definition: Identifiable, Codable {
    let id: UUID
    let partOfSpeech: String
    let meaning: String
    let examples: [Example]
    
    init(
        id: UUID = UUID(),
        partOfSpeech: String,
        meaning: String,
        examples: [Example] = []
    ) {
        self.id = id
        self.partOfSpeech = partOfSpeech
        self.meaning = meaning
        self.examples = examples
    }
}

struct Example: Identifiable, Codable {
    let id: UUID
    let english: String
    let chinese: String?
    
    init(
        id: UUID = UUID(),
        english: String,
        chinese: String? = nil
    ) {
        self.id = id
        self.english = english
        self.chinese = chinese
    }
}
