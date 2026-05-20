import Foundation
import AppKit
import Combine

class SelectionMonitor: ObservableObject {
    @Published var selectedText: String?
    private var timer: Timer?
    private var lastSelectedText: String = ""
    
    init() {
        startMonitoring()
    }
    
    deinit {
        stopMonitoring()
    }
    
    func startMonitoring() {
        timer = Timer.scheduledTimer(withTimeInterval: 0.5, repeats: true) { [weak self] _ in
            self?.checkSelection()
        }
    }
    
    func stopMonitoring() {
        timer?.invalidate()
        timer = nil
    }
    
    private func checkSelection() {
        guard let selectedText = getSelectedTextFromPasteboard() else { return }
        
        let trimmed = selectedText.trimmingCharacters(in: .whitespacesAndNewlines)
        
        if trimmed != lastSelectedText && !trimmed.isEmpty {
            lastSelectedText = trimmed
            self.selectedText = trimmed
        }
    }
    
    private func getSelectedTextFromPasteboard() -> String? {
        let pasteboard = NSPasteboard.general
        
        let originalChangeCount = pasteboard.changeCount
        
        simulateCopy()
        
        Thread.sleep(forTimeInterval: 0.1)
        
        defer {
            if pasteboard.changeCount > originalChangeCount {
                pasteboard.clearContents()
            }
        }
        
        return pasteboard.string(forType: .string)
    }
    
    private func simulateCopy() {
        let source = CGEventSource(stateID: .combinedSessionState)
        
        let keyDown = CGEvent(keyboardEventSource: source, virtualKey: 0x08, keyDown: true)!
        let keyUp = CGEvent(keyboardEventSource: source, virtualKey: 0x08, keyDown: false)!
        
        keyDown.flags = .maskCommand
        keyUp.flags = .maskCommand
        
        keyDown.post(tap: .cghidEventTap)
        keyUp.post(tap: .cghidEventTap)
    }
}
