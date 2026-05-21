import SwiftUI

struct ContentView: View {
    @EnvironmentObject var viewModel: WordViewModel
    @State private var searchText = ""
    @State private var showSettings = false
    
    var body: some View {
        NavigationSplitView {
            sidebar
        } detail: {
            if let word = viewModel.selectedWord {
                WordDetailView(word: word)
            } else {
                EmptyStateView()
            }
        }
        .sheet(isPresented: $showSettings) {
            SettingsView()
        }
        .sheet(isPresented: $viewModel.showQuickAddPopup) {
            QuickAddView(text: $viewModel.selectedTextForQuickAdd)
        }
        .toolbar {
            ToolbarItem(placement: .automatic) {
                Button(action: { viewModel.toggleSelectionMonitoring() }) {
                    Image(systemName: viewModel.isMonitoringSelection ? "eye.fill" : "eye")
                }
                .help(viewModel.isMonitoringSelection ? "停止监控选中文本" : "开始监控选中文本")
            }
            
            ToolbarItem(placement: .automatic) {
                Button(action: { showSettings = true }) {
                    Image(systemName: "gearshape")
                }
            }
        }
    }
    
    private var sidebar: some View {
        VStack(spacing: 0) {
            searchBar
            filterAndSortBar
            Divider()
            wordList
            addWordBar
        }
        .navigationTitle("英语单词本")
    }
    
    private var searchBar: some View {
        HStack {
            Image(systemName: "magnifyingglass")
                .foregroundColor(.secondary)
            TextField("搜索单词...", text: $searchText)
                .textFieldStyle(.plain)
        }
        .padding(8)
        .background(Color(NSColor.controlBackgroundColor))
        .cornerRadius(8)
        .padding(.horizontal)
        .padding(.top)
    }
    
    private var filterAndSortBar: some View {
        HStack(spacing: 12) {
            Picker("筛选", selection: $viewModel.filterOption) {
                ForEach(WordViewModel.FilterOption.allCases) { option in
                    Text(option.rawValue).tag(option)
                }
            }
            .pickerStyle(.menu)
            .labelsHidden()
            
            Picker("排序", selection: $viewModel.sortOption) {
                ForEach(WordViewModel.SortOption.allCases) { option in
                    Text(option.rawValue).tag(option)
                }
            }
            .pickerStyle(.menu)
            .labelsHidden()
            
            Spacer()
        }
        .padding(.horizontal)
        .padding(.vertical, 8)
    }
    
    private var wordList: some View {
        List(viewModel.filteredWords, selection: $viewModel.selectedWord) { word in
            WordRowView(word: word)
                .tag(word)
        }
        .listStyle(.sidebar)
    }
    
    private var addWordBar: some View {
        AddWordBar()
            .padding()
            .background(Color(NSColor.windowBackgroundColor))
    }
}

struct WordRowView: View {
    @EnvironmentObject var viewModel: WordViewModel
    let word: Word
    
    var body: some View {
        HStack(alignment: .center, spacing: 8) {
            VStack(alignment: .leading, spacing: 4) {
                Text(word.text)
                    .font(.headline)
                if let phonetic = word.phonetic {
                    Text(phonetic)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
            
            Spacer()
            
            HStack(spacing: 4) {
                if word.isFavorite {
                    Image(systemName: "star.fill")
                        .foregroundColor(.yellow)
                }
                if word.reviewCount > 0 {
                    Text("\(word.reviewCount)")
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(Color(NSColor.controlBackgroundColor))
                        .cornerRadius(4)
                }
            }
        }
        .padding(.vertical, 4)
        .contextMenu {
            Button(action: { viewModel.toggleFavorite(word) }) {
                Label(word.isFavorite ? "取消收藏" : "收藏", systemImage: word.isFavorite ? "star.slash" : "star")
            }
            
            Button(role: .destructive, action: { viewModel.deleteWord(word) }) {
                Label("删除", systemImage: "trash")
            }
        }
    }
}

struct AddWordBar: View {
    @EnvironmentObject var viewModel: WordViewModel
    @State private var newWordText = ""
    @FocusState private var isFocused: Bool
    
    var body: some View {
        HStack(spacing: 8) {
            TextField("输入新单词...", text: $newWordText)
                .textFieldStyle(.roundedBorder)
                .focused($isFocused)
                .onSubmit(addWord)
            
            Button(action: addWord) {
                if viewModel.isLoading {
                    ProgressView()
                        .controlSize(.small)
                } else {
                    Image(systemName: "plus.circle.fill")
                        .font(.title2)
                }
            }
            .disabled(newWordText.isEmpty || viewModel.isLoading)
            .keyboardShortcut(.return, modifiers: .command)
        }
        .onAppear {
            isFocused = true
        }
    }
    
    private func addWord() {
        guard !newWordText.isEmpty else { return }
        Task {
            await viewModel.addWord(newWordText)
            newWordText = ""
        }
    }
}

struct EmptyStateView: View {
    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: "book")
                .font(.system(size: 60))
                .foregroundColor(.secondary)
            Text("选择或添加一个单词")
                .font(.title2)
                .foregroundColor(.secondary)
        }
    }
}

struct SettingsView: View {
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var viewModel: WordViewModel
    @State private var tempAPIKey: String = ""
    
    var body: some View {
        VStack(spacing: 20) {
            Text("设置")
                .font(.headline)
            
            VStack(alignment: .leading, spacing: 8) {
                Text("DeepSeek API Key")
                    .font(.caption)
                    .foregroundColor(.secondary)
                SecureField("输入 API Key", text: $tempAPIKey)
                    .textFieldStyle(.roundedBorder)
            }
            .padding()
            .background(Color(NSColor.controlBackgroundColor))
            .cornerRadius(8)
            
            Spacer()
            
            HStack {
                Button("取消") {
                    dismiss()
                }
                .keyboardShortcut(.cancelAction)
                
                Spacer()
                
                Button("保存") {
                    viewModel.updateAPIKey(tempAPIKey)
                    dismiss()
                }
                .keyboardShortcut(.return)
                .buttonStyle(.borderedProminent)
            }
        }
        .padding()
        .frame(width: 400, height: 300)
        .onAppear {
            tempAPIKey = viewModel.apiKey
        }
    }
}

struct QuickAddView: View {
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var viewModel: WordViewModel
    @Binding var text: String
    
    var body: some View {
        VStack(spacing: 20) {
            Text("快速添加单词")
                .font(.headline)
            
            Text(text)
                .font(.title)
                .padding()
                .background(Color(NSColor.controlBackgroundColor))
                .cornerRadius(8)
            
            if let error = viewModel.errorMessage {
                Text(error)
                    .font(.caption)
                    .foregroundColor(.red)
            }
            
            HStack {
                Button("取消") {
                    dismiss()
                    viewModel.showQuickAddPopup = false
                }
                .keyboardShortcut(.cancelAction)
                
                Spacer()
                
                Button(action: addWord) {
                    if viewModel.isLoading {
                        ProgressView()
                            .controlSize(.small)
                    } else {
                        Text("添加")
                    }
                }
                .disabled(viewModel.isLoading)
                .buttonStyle(.borderedProminent)
            }
        }
        .padding()
        .frame(width: 400, height: 250)
    }
    
    private func addWord() {
        Task {
            await viewModel.addWord(text)
            if viewModel.errorMessage == nil {
                dismiss()
            }
        }
    }
}

#Preview {
    ContentView()
        .environmentObject(WordViewModel())
}
