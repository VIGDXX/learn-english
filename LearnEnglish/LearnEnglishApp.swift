import SwiftUI

@main
struct LearnEnglishApp: App {
    @StateObject private var viewModel = WordViewModel()
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(viewModel)
        }
        .windowStyle(HiddenTitleBarWindowStyle())
    }
}
