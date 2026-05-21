import Foundation
import SwiftUI

@MainActor
class WordViewModel: ObservableObject {
    @Published var words: [Word] = []
    @Published var selectedWord: Word?
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var apiKey: String = ""
    @Published var sortOption: SortOption = .dateAdded
    @Published var filterOption: FilterOption = .all
    @Published var isMonitoringSelection = false
    @Published var showQuickAddPopup = false
    @Published var selectedTextForQuickAdd: String = ""
    
    private let deepSeekService: DeepSeekAPIService?
    private let pronunciationService = PronunciationService()
    private let persistenceService = PersistenceService()
    private let validator = WordValidator()
    private var selectionMonitor: SelectionMonitor?
    private var cancellables = Set<AnyCancellable>()
    
    enum SortOption: String, CaseIterable, Identifiable {
        case dateAdded = "添加日期"
        case alphabetical = "字母顺序"
        case reviewCount = "复习次数"
        case lastReviewed = "最近复习"
        
        var id: String { rawValue }
    }
    
    enum FilterOption: String, CaseIterable, Identifiable {
        case all = "全部"
        case favorites = "收藏"
        case recent = "最近"
        
        var id: String { rawValue }
    }
    
    init() {
        self.apiKey = persistenceService.loadAPIKey() ?? ""
        self.words = persistenceService.loadWords()
        
        if !apiKey.isEmpty {
            self.deepSeekService = DeepSeekAPIService(apiKey: apiKey)
        } else {
            self.deepSeekService = nil
        }
    }
    
    func toggleSelectionMonitoring() {
        if isMonitoringSelection {
            stopSelectionMonitoring()
        } else {
            startSelectionMonitoring()
        }
    }
    
    func startSelectionMonitoring() {
        selectionMonitor = SelectionMonitor()
        isMonitoringSelection = true
        
        selectionMonitor?.$selectedText
            .compactMap { $0 }
            .sink { [weak self] text in
                self?.handleSelectedText(text)
            }
            .store(in: &cancellables)
    }
    
    func stopSelectionMonitoring() {
        selectionMonitor?.stopMonitoring()
        selectionMonitor = nil
        isMonitoringSelection = false
        cancellables.removeAll()
    }
    
    private func handleSelectedText(_ text: String) {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        
        guard validator.isValidWord(trimmed) else { return }
        
        selectedTextForQuickAdd = trimmed
        showQuickAddPopup = true
    }
    
    func updateAPIKey(_ key: String) {
        self.apiKey = key
        persistenceService.saveAPIKey(key)
    }
    
    var filteredWords: [Word] {
        var result = words
        
        switch filterOption {
        case .all:
            break
        case .favorites:
            result = result.filter { $0.isFavorite }
        case .recent:
            let oneWeekAgo = Date().addingTimeInterval(-7 * 24 * 60 * 60)
            result = result.filter { $0.createdAt >= oneWeekAgo }
        }
        
        switch sortOption {
        case .dateAdded:
            result.sort { $0.createdAt > $1.createdAt }
        case .alphabetical:
            result.sort { $0.text.lowercased() < $1.text.lowercased() }
        case .reviewCount:
            result.sort { $0.reviewCount > $1.reviewCount }
        case .lastReviewed:
            result.sort { ($0.lastReviewedAt ?? .distantPast) > ($1.lastReviewedAt ?? .distantPast) }
        }
        
        return result
    }
    
    func addWord(_ text: String) async {
        let normalized = validator.normalizeWord(text)
        
        guard validator.isValidWord(normalized) else {
            errorMessage = "无效的单词"
            return
        }
        
        if words.contains(where: { $0.text.lowercased() == normalized.lowercased() }) {
            errorMessage = "单词已存在"
            return
        }
        
        isLoading = true
        errorMessage = nil
        
        do {
            guard let service = deepSeekService else {
                errorMessage = "请先配置 API Key"
                isLoading = false
                return
            }
            
            var word = try await service.fetchWordDetails(normalized)
            word.audioURL = pronunciationService.getAudioURL(for: normalized)?.absoluteString
            
            words.insert(word, at: 0)
            saveWords()
            selectedWord = word
        } catch {
            errorMessage = "获取单词信息失败: \(error.localizedDescription)"
        }
        
        isLoading = false
    }
    
    func deleteWord(_ word: Word) {
        words.removeAll { $0.id == word.id }
        if selectedWord?.id == word.id {
            selectedWord = nil
        }
        saveWords()
    }
    
    func toggleFavorite(_ word: Word) {
        if let index = words.firstIndex(where: { $0.id == word.id }) {
            words[index].isFavorite.toggle()
            saveWords()
        }
    }
    
    func updateReview(_ word: Word) {
        if let index = words.firstIndex(where: { $0.id == word.id }) {
            words[index].lastReviewedAt = Date()
            words[index].reviewCount += 1
            saveWords()
        }
    }
    
    func addTag(_ tag: String, to word: Word) {
        if let index = words.firstIndex(where: { $0.id == word.id }),
           !words[index].tags.contains(tag) {
            words[index].tags.append(tag)
            saveWords()
        }
    }
    
    func removeTag(_ tag: String, from word: Word) {
        if let index = words.firstIndex(where: { $0.id == word.id }) {
            words[index].tags.removeAll { $0 == tag }
            saveWords()
        }
    }
    
    func playPronunciation(_ word: Word, type: PronunciationType = .us) {
        Task {
            await pronunciationService.playPronunciation(for: word.text, type: type)
        }
    }
    
    private func saveWords() {
        persistenceService.saveWords(words)
    }
}
