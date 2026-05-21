import SwiftUI

struct WordDetailView: View {
    @EnvironmentObject var viewModel: WordViewModel
    let word: Word
    @State private var newTag = ""
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                headerSection
                Divider()
                definitionsSection
                Divider()
                tagsSection
                Divider()
                infoSection
            }
            .padding()
        }
        .navigationTitle(word.text)
        .toolbar {
            ToolbarItem(placement: .automatic) {
                Button(action: { viewModel.toggleFavorite(word) }) {
                    Image(systemName: word.isFavorite ? "star.fill" : "star")
                        .foregroundColor(word.isFavorite ? .yellow : .secondary)
                }
            }
            
            ToolbarItem(placement: .automatic) {
                Menu {
                    Button(action: { viewModel.playPronunciation(word, type: .us) }) {
                        Label("美式发音", systemImage: "speaker.wave.2.fill")
                    }
                    Button(action: { viewModel.playPronunciation(word, type: .uk) }) {
                        Label("英式发音", systemImage: "speaker.wave.2.fill")
                    }
                } label: {
                    Image(systemName: "speaker.wave.2.fill")
                }
            }
        }
    }
    
    private var headerSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text(word.text)
                    .font(.system(size: 36, weight: .bold))
                
                Spacer()
                
                Button(action: { viewModel.playPronunciation(word) }) {
                    Image(systemName: "speaker.wave.2.circle.fill")
                        .font(.title)
                }
                .buttonStyle(.plain)
            }
            
            if let phonetic = word.phonetic {
                Text(phonetic)
                    .font(.title2)
                    .foregroundColor(.secondary)
            }
        }
    }
    
    private var definitionsSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("释义")
                .font(.headline)
            
            ForEach(word.definitions) { definition in
                DefinitionCard(definition: definition)
            }
        }
    }
    
    private var tagsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("标签")
                .font(.headline)
            
            if !word.tags.isEmpty {
                FlowLayout(spacing: 8) {
                    ForEach(word.tags, id: \.self) { tag in
                        TagView(tag: tag) {
                            viewModel.removeTag(tag, from: word)
                        }
                    }
                }
            }
            
            HStack {
                TextField("添加标签...", text: $newTag)
                    .textFieldStyle(.roundedBorder)
                
                Button("添加") {
                    guard !newTag.isEmpty else { return }
                    viewModel.addTag(newTag, to: word)
                    newTag = ""
                }
                .disabled(newTag.isEmpty)
                .buttonStyle(.borderedProminent)
            }
        }
    }
    
    private var infoSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("信息")
                .font(.headline)
            
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("添加时间")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    Text(word.createdAt.formatted(date: .abbreviated, time: .shortened))
                }
                
                Spacer()
                
                VStack(alignment: .trailing, spacing: 4) {
                    Text("复习次数")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    Text("\(word.reviewCount)")
                }
            }
            
            if let lastReviewed = word.lastReviewedAt {
                HStack {
                    Text("最近复习")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    Text(lastReviewed.formatted(date: .abbreviated, time: .shortened))
                }
            }
            
            Button("标记已复习") {
                viewModel.updateReview(word)
            }
            .buttonStyle(.bordered)
        }
    }
}

struct DefinitionCard: View {
    let definition: Definition
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .top, spacing: 8) {
                Text(definition.partOfSpeech)
                    .font(.caption)
                    .fontWeight(.semibold)
                    .foregroundColor(.white)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(Color.blue)
                    .cornerRadius(4)
                
                Text(definition.meaning)
                    .font(.body)
            }
            
            if !definition.examples.isEmpty {
                VStack(alignment: .leading, spacing: 8) {
                    Text("例句")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    
                    ForEach(definition.examples) { example in
                        ExampleView(example: example)
                    }
                }
            }
        }
        .padding()
        .background(Color(NSColor.controlBackgroundColor))
        .cornerRadius(12)
    }
}

struct ExampleView: View {
    let example: Example
    
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(example.english)
                .font(.body)
                .italic()
            
            if let chinese = example.chinese {
                Text(chinese)
                    .font(.callout)
                    .foregroundColor(.secondary)
            }
        }
        .padding(.vertical, 4)
    }
}

struct TagView: View {
    let tag: String
    let onDelete: () -> Void
    
    var body: some View {
        HStack(spacing: 4) {
            Text(tag)
                .font(.caption)
            
            Button(action: onDelete) {
                Image(systemName: "xmark.circle.fill")
                    .font(.caption)
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 6)
        .background(Color(NSColor.controlBackgroundColor))
        .cornerRadius(8)
    }
}

struct FlowLayout: Layout {
    var spacing: CGFloat = 8
    
    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let result = calculateRows(proposal: proposal, subviews: subviews)
        return result.size
    }
    
    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let result = calculateRows(proposal: proposal, subviews: subviews)
        for (index, row) in result.rows.enumerated() {
            var x = bounds.minX
            let y = bounds.minY + row.y
            for subview in row.subviews {
                subview.place(at: CGPoint(x: x, y: y), proposal: ProposedViewSize(subview.size))
                x += subview.size.width + spacing
            }
        }
    }
    
    private func calculateRows(proposal: ProposedViewSize, subviews: Subviews) -> (size: CGSize, rows: [(y: CGFloat, subviews: [(index: Int, size: CGSize)])]) {
        var rows: [(y: CGFloat, subviews: [(index: Int, size: CGSize)])] = []
        var currentRow: [(index: Int, size: CGSize)] = []
        var currentX: CGFloat = 0
        var currentY: CGFloat = 0
        var maxHeightInRow: CGFloat = 0
        
        let containerWidth = proposal.width ?? .infinity
        
        for (index, subview) in subviews.enumerated() {
            let size = subview.sizeThatFits(.unspecified)
            
            if currentX + size.width > containerWidth && !currentRow.isEmpty {
                rows.append((y: currentY, subviews: currentRow))
                currentY += maxHeightInRow + spacing
                currentRow = []
                currentX = 0
                maxHeightInRow = 0
            }
            
            currentRow.append((index: index, size: size))
            currentX += size.width + spacing
            maxHeightInRow = max(maxHeightInRow, size.height)
        }
        
        if !currentRow.isEmpty {
            rows.append((y: currentY, subviews: currentRow))
        }
        
        let totalHeight = rows.isEmpty ? 0 : currentY + maxHeightInRow
        return (CGSize(width: containerWidth, height: totalHeight), rows)
    }
}

#Preview {
    let sampleDefinition = Definition(
        partOfSpeech: "verb",
        meaning: "学习；研究",
        examples: [
            Example(english: "I study English every day.", chinese: "我每天学习英语。")
        ]
    )
    
    let sampleWord = Word(
        text: "study",
        phonetic: "/ˈstʌdi/",
        definitions: [sampleDefinition],
        tags: ["动词", "基础词汇"]
    )
    
    NavigationStack {
        WordDetailView(word: sampleWord)
            .environmentObject(WordViewModel())
    }
}
