import SwiftUI
import TagSuggester

struct ContentView: View {
    @EnvironmentObject var contentStore: SharedContentStore
    @State private var selectedItem: SharedContent?

    var body: some View {
        NavigationStack {
            Group {
                if contentStore.savedItems.isEmpty {
                    emptyStateView
                } else {
                    contentListView
                }
            }
            .navigationTitle("Tagged URLs")
            .navigationBarTitleDisplayMode(.large)
        }
    }

    private var emptyStateView: some View {
        VStack(spacing: 20) {
            Image(systemName: "tag.circle")
                .font(.system(size: 80))
                .foregroundColor(.secondary)

            Text("No Tagged URLs Yet")
                .font(.title2)
                .fontWeight(.semibold)

            Text("Share a URL from Safari or any app\nto get started with tag suggestions")
                .font(.body)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal)

            VStack(alignment: .leading, spacing: 12) {
                InstructionRow(
                    number: 1,
                    text: "Open Safari or any app with a URL"
                )
                InstructionRow(
                    number: 2,
                    text: "Tap the Share button"
                )
                InstructionRow(
                    number: 3,
                    text: "Select 'Tag Suggester'"
                )
                InstructionRow(
                    number: 4,
                    text: "View and save suggested tags"
                )
            }
            .padding(.top, 30)
        }
        .padding()
    }

    private var contentListView: some View {
        List {
            ForEach(contentStore.savedItems, id: \.url) { item in
                ContentItemRow(item: item)
                    .contentShape(Rectangle())
                    .onTapGesture {
                        selectedItem = item
                    }
                    .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                        Button(role: .destructive) {
                            contentStore.deleteItem(item)
                        } label: {
                            Label("Delete", systemImage: "trash")
                        }
                    }
            }
        }
        .listStyle(.insetGrouped)
        .sheet(item: $selectedItem) { item in
            ContentDetailView(item: item)
        }
    }
}

struct InstructionRow: View {
    let number: Int
    let text: String

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Text("\(number)")
                .font(.headline)
                .foregroundColor(.white)
                .frame(width: 28, height: 28)
                .background(Color.accentColor)
                .clipShape(Circle())

            Text(text)
                .font(.body)
                .foregroundColor(.primary)

            Spacer()
        }
    }
}

struct ContentItemRow: View {
    let item: SharedContent

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            // Title or URL
            Text(item.title ?? item.url.absoluteString)
                .font(.headline)
                .lineLimit(2)

            // URL if we have a title
            if item.title != nil {
                Text(item.url.host ?? item.url.absoluteString)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }

            // Tags
            if !item.suggestedTags.isEmpty {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(item.suggestedTags.prefix(5)) { tag in
                            TagChip(tag: tag, isCompact: true)
                        }
                        if item.suggestedTags.count > 5 {
                            Text("+\(item.suggestedTags.count - 5)")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                    }
                }
            }

            // Timestamp
            Text(item.timestamp.formatted(date: .abbreviated, time: .shortened))
                .font(.caption2)
                .foregroundColor(.secondary)
        }
        .padding(.vertical, 4)
    }
}

struct ContentDetailView: View {
    let item: SharedContent
    @Environment(\.dismiss) var dismiss

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    // Title
                    if let title = item.title {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Title")
                                .font(.caption)
                                .foregroundColor(.secondary)
                            Text(title)
                                .font(.title2)
                                .fontWeight(.semibold)
                        }
                    }

                    // URL
                    VStack(alignment: .leading, spacing: 8) {
                        Text("URL")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        Link(destination: item.url) {
                            Text(item.url.absoluteString)
                                .font(.body)
                                .foregroundColor(.accentColor)
                        }
                    }

                    // Tags
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Tags")
                            .font(.caption)
                            .foregroundColor(.secondary)

                        if item.suggestedTags.isEmpty {
                            Text("No tags")
                                .foregroundColor(.secondary)
                        } else {
                            FlowLayout(spacing: 8) {
                                ForEach(item.suggestedTags) { tag in
                                    TagChip(tag: tag, isCompact: false)
                                }
                            }
                        }
                    }

                    // Timestamp
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Saved")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        Text(item.timestamp.formatted(date: .long, time: .shortened))
                            .font(.body)
                    }
                }
                .padding()
            }
            .navigationTitle("Details")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
        }
    }
}

struct TagChip: View {
    let tag: Tag
    let isCompact: Bool

    var body: some View {
        HStack(spacing: 4) {
            if !isCompact {
                Text(tag.category.emoji)
                    .font(.caption)
            }

            Text(tag.name)
                .font(isCompact ? .caption : .callout)
                .fontWeight(.medium)

            if !isCompact && tag.confidence < 1.0 {
                Text("\(Int(tag.confidence * 100))%")
                    .font(.caption2)
                    .foregroundColor(.secondary)
            }
        }
        .padding(.horizontal, isCompact ? 8 : 12)
        .padding(.vertical, isCompact ? 4 : 6)
        .background(Color.accentColor.opacity(0.1))
        .foregroundColor(.accentColor)
        .cornerRadius(isCompact ? 8 : 12)
    }
}

// Flow layout for wrapping tags
struct FlowLayout: Layout {
    var spacing: CGFloat = 8

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let result = FlowResult(
            in: proposal.replacingUnspecifiedDimensions().width,
            subviews: subviews,
            spacing: spacing
        )
        return result.size
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let result = FlowResult(
            in: bounds.width,
            subviews: subviews,
            spacing: spacing
        )
        for (index, subview) in subviews.enumerated() {
            subview.place(at: CGPoint(x: bounds.minX + result.positions[index].x,
                                     y: bounds.minY + result.positions[index].y),
                         proposal: .unspecified)
        }
    }

    struct FlowResult {
        var size: CGSize
        var positions: [CGPoint]

        init(in maxWidth: CGFloat, subviews: Subviews, spacing: CGFloat) {
            var positions: [CGPoint] = []
            var size: CGSize = .zero
            var currentX: CGFloat = 0
            var currentY: CGFloat = 0
            var lineHeight: CGFloat = 0

            for subview in subviews {
                let subviewSize = subview.sizeThatFits(.unspecified)

                if currentX + subviewSize.width > maxWidth && currentX > 0 {
                    currentX = 0
                    currentY += lineHeight + spacing
                    lineHeight = 0
                }

                positions.append(CGPoint(x: currentX, y: currentY))
                currentX += subviewSize.width + spacing
                lineHeight = max(lineHeight, subviewSize.height)
                size.width = max(size.width, currentX)
                size.height = currentY + lineHeight
            }

            self.size = size
            self.positions = positions
        }
    }
}

#Preview {
    ContentView()
        .environmentObject(SharedContentStore())
}
