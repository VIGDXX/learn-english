import Foundation

class DeepSeekAPIService {
    private let apiKey: String
    private let baseURL = "https://api.deepseek.com/v1/chat/completions"
    
    init(apiKey: String) {
        self.apiKey = apiKey
    }
    
    func fetchWordDetails(_ word: String) async throws -> Word {
        let prompt = """
        请为单词 \"\(word)\" 提供以下信息，以 JSON 格式返回：
        {
            "phonetic": "国际音标",
            "definitions": [
                {
                    "partOfSpeech": "词性",
                    "meaning": "中文释义",
                    "examples": [
                        {
                            "english": "英文例句",
                            "chinese": "中文翻译"
                        }
                    ]
                }
            ]
        }
        
        要求：
        1. 提供 2-3 个最常用的释义
        2. 每个释义提供 1-2 个例句
        3. 只返回 JSON，不要其他文字
        """
        
        let request = try createRequest(prompt: prompt)
        let (data, response) = try await URLSession.shared.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode == 200 else {
            throw APIError.invalidResponse
        }
        
        let chatResponse = try JSONDecoder().decode(ChatCompletionResponse.self, from: data)
        let jsonString = chatResponse.choices.first?.message.content.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        
        guard let jsonData = jsonString.data(using: .utf8) else {
            throw APIError.invalidData
        }
        
        let wordResponse = try JSONDecoder().decode(WordResponse.self, from: jsonData)
        
        let definitions = wordResponse.definitions.map { def in
            Definition(
                partOfSpeech: def.partOfSpeech,
                meaning: def.meaning,
                examples: def.examples.map { Example(english: $0.english, chinese: $0.chinese) }
            )
        }
        
        return Word(
            text: word,
            phonetic: wordResponse.phonetic,
            definitions: definitions
        )
    }
    
    private func createRequest(prompt: String) throws -> URLRequest {
        guard let url = URL(string: baseURL) else {
            throw APIError.invalidURL
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")
        
        let body: [String: Any] = [
            "model": "deepseek-chat",
            "messages": [
                ["role": "user", "content": prompt]
            ],
            "temperature": 0.7
        ]
        
        request.httpBody = try JSONSerialization.data(withJSONObject: body)
        return request
    }
}

enum APIError: Error {
    case invalidURL
    case invalidResponse
    case invalidData
    case networkError(Error)
}

struct ChatCompletionResponse: Codable {
    let choices: [Choice]
}

struct Choice: Codable {
    let message: Message
}

struct Message: Codable {
    let content: String
}

struct WordResponse: Codable {
    let phonetic: String
    let definitions: [DefinitionResponse]
}

struct DefinitionResponse: Codable {
    let partOfSpeech: String
    let meaning: String
    let examples: [ExampleResponse]
}

struct ExampleResponse: Codable {
    let english: String
    let chinese: String
}
