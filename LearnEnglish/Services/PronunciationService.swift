import Foundation
import AVFoundation

class PronunciationService {
    private let baseURL = "https://dict.youdao.com/dictvoice"
    
    func getAudioURL(for word: String, type: PronunciationType = .us) -> URL? {
        let encodedWord = word.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? word
        let typeString = type == .us ? "2" : "1"
        let urlString = "\(baseURL)?type=\(typeString)&audio=\(encodedWord)"
        return URL(string: urlString)
    }
    
    func playPronunciation(for word: String, type: PronunciationType = .us) async {
        guard let url = getAudioURL(for: word, type: type) else { return }
        
        do {
            let (data, _) = try await URLSession.shared.data(from: url)
            let player = try AVAudioPlayer(data: data)
            player.play()
        } catch {
            print("Failed to play pronunciation: \(error)")
        }
    }
}

enum PronunciationType {
    case us
    case uk
}
