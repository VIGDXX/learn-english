import Foundation

class WordValidator {
    private let commonNames: Set<String> = [
        "john", "jane", "mary", "james", "robert", "william", "david", "richard",
        "charles", "joseph", "thomas", "christopher", "daniel", "paul", "mark",
        "elizabeth", "patricia", "jennifer", "linda", "barbara", "margaret", "susan",
        "dorothy", "lisa", "nancy", "karen", "betty", "helen", "sandra", "donna",
        "beijing", "shanghai", "new york", "london", "paris", "tokyo", "berlin",
        "moscow", "rome", "madrid", "athens", "vienna", "cairo", "delhi", "mumbai"
    ]
    
    private let specialPrefixes: Set<String> = [
        "mr", "mrs", "ms", "dr", "prof", "sir", "lady", "lord"
    ]
    
    func isValidWord(_ text: String) -> Bool {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        let lowercased = trimmed.lowercased()
        
        guard !trimmed.isEmpty else { return false }
        guard trimmed.count >= 2 else { return false }
        guard trimmed.count <= 50 else { return false }
        
        let letters = CharacterSet.letters
        let hyphens = CharacterSet(charactersIn: "-' ")
        let allowed = letters.union(hyphens)
        
        guard trimmed.rangeOfCharacter(from: allowed.inverted) == nil else {
            return false
        }
        
        if commonNames.contains(lowercased) {
            return false
        }
        
        for prefix in specialPrefixes {
            if lowercased.hasPrefix(prefix + " ") || lowercased.hasPrefix(prefix + ".") {
                return false
            }
        }
        
        if trimmed.first?.isUppercase ?? false && trimmed.count > 1 {
            let rest = String(trimmed.dropFirst())
            if rest.allSatisfy({ $0.isLowercase || $0 == " " || $0 == "-" }) {
                return false
            }
        }
        
        return true
    }
    
    func normalizeWord(_ text: String) -> String {
        return text.trimmingCharacters(in: .whitespacesAndNewlines)
            .lowercased()
            .replacingOccurrences(of: "\\s+", with: " ", options: .regularExpression)
    }
}
