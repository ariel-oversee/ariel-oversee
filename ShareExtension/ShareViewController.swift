import UIKit
import SwiftUI
import Social
import UniformTypeIdentifiers
import TagSuggester

/// Main view controller for the share extension
class ShareViewController: UIViewController {

    private var hostingController: UIHostingController<ShareView>?
    private var sharedURL: URL?

    override func viewDidLoad() {
        super.viewDidLoad()

        // Extract URL from share sheet
        extractSharedURL { [weak self] url in
            guard let self = self, let url = url else {
                self?.showError("No URL found in shared content")
                return
            }

            self.sharedURL = url
            self.setupShareView(with: url)
        }
    }

    private func extractSharedURL(completion: @escaping (URL?) -> Void) {
        guard let extensionItem = extensionContext?.inputItems.first as? NSExtensionItem,
              let itemProvider = extensionItem.attachments?.first else {
            completion(nil)
            return
        }

        // Check for URL type
        if itemProvider.hasItemConformingToTypeIdentifier(UTType.url.identifier) {
            itemProvider.loadItem(forTypeIdentifier: UTType.url.identifier, options: nil) { (item, error) in
                DispatchQueue.main.async {
                    if let url = item as? URL {
                        completion(url)
                    } else if let data = item as? Data, let url = URL(dataRepresentation: data, relativeTo: nil) {
                        completion(url)
                    } else {
                        completion(nil)
                    }
                }
            }
        }
        // Check for plain text that might be a URL
        else if itemProvider.hasItemConformingToTypeIdentifier(UTType.plainText.identifier) {
            itemProvider.loadItem(forTypeIdentifier: UTType.plainText.identifier, options: nil) { (item, error) in
                DispatchQueue.main.async {
                    if let text = item as? String, let url = URL(string: text) {
                        completion(url)
                    } else {
                        completion(nil)
                    }
                }
            }
        } else {
            completion(nil)
        }
    }

    private func setupShareView(with url: URL) {
        let shareView = ShareView(
            url: url,
            onSave: { [weak self] content in
                self?.saveContent(content)
            },
            onCancel: { [weak self] in
                self?.cancel()
            }
        )

        let hostingController = UIHostingController(rootView: shareView)
        addChild(hostingController)
        view.addSubview(hostingController.view)
        hostingController.view.translatesAutoresizingMaskIntoConstraints = false

        NSLayoutConstraint.activate([
            hostingController.view.topAnchor.constraint(equalTo: view.topAnchor),
            hostingController.view.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            hostingController.view.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            hostingController.view.trailingAnchor.constraint(equalTo: view.trailingAnchor)
        ])

        hostingController.didMove(toParent: self)
        self.hostingController = hostingController
    }

    private func saveContent(_ content: SharedContent) {
        // Save to shared UserDefaults
        if let groupDefaults = UserDefaults(suiteName: "group.com.tagsuggester.shared") {
            var savedItems: [SharedContent] = []

            if let data = groupDefaults.data(forKey: "savedContent"),
               let items = try? JSONDecoder().decode([SharedContent].self, from: data) {
                savedItems = items
            }

            savedItems.insert(content, at: 0)

            if let data = try? JSONEncoder().encode(savedItems) {
                groupDefaults.set(data, forKey: "savedContent")
            }
        }

        // Dismiss the extension
        extensionContext?.completeRequest(returningItems: nil, completionHandler: nil)
    }

    private func cancel() {
        extensionContext?.completeRequest(returningItems: nil, completionHandler: nil)
    }

    private func showError(_ message: String) {
        let alert = UIAlertController(title: "Error", message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default) { [weak self] _ in
            self?.cancel()
        })
        present(alert, animated: true)
    }
}

/// SwiftUI view for the share extension
struct ShareView: View {
    let url: URL
    let onSave: (SharedContent) -> Void
    let onCancel: () -> Void

    @StateObject private var viewModel: ShareViewModel

    init(url: URL, onSave: @escaping (SharedContent) -> Void, onCancel: @escaping () -> Void) {
        self.url = url
        self.onSave = onSave
        self.onCancel = onCancel
        _viewModel = StateObject(wrappedValue: ShareViewModel(url: url))
    }

    var body: some View {
        NavigationStack {
            ZStack {
                if viewModel.isLoading {
                    loadingView
                } else if let error = viewModel.error {
                    errorView(error: error)
                } else {
                    contentView
                }
            }
            .navigationTitle("Tag Suggester")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        onCancel()
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        saveContent()
                    }
                    .disabled(viewModel.selectedTags.isEmpty)
                }
            }
        }
    }

    private var loadingView: some View {
        VStack(spacing: 20) {
            ProgressView()
                .scaleEffect(1.5)

            Text("Analyzing content...")
                .font(.headline)
                .foregroundColor(.secondary)

            Text(url.host ?? "")
                .font(.caption)
                .foregroundColor(.secondary)
        }
    }

    private func errorView(error: String) -> some View {
        VStack(spacing: 20) {
            Image(systemName: "exclamationmark.triangle")
                .font(.system(size: 60))
                .foregroundColor(.orange)

            Text("Error")
                .font(.title2)
                .fontWeight(.semibold)

            Text(error)
                .font(.body)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal)

            Button("Retry") {
                Task {
                    await viewModel.analyzePage()
                }
            }
            .buttonStyle(.borderedProminent)
        }
        .padding()
    }

    private var contentView: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                // URL Info
                urlSection

                // Suggested Tags
                suggestedTagsSection

                // Selected Tags
                if !viewModel.selectedTags.isEmpty {
                    selectedTagsSection
                }
            }
            .padding()
        }
    }

    private var urlSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label("URL", systemImage: "link")
                .font(.headline)

            if let title = viewModel.pageTitle {
                Text(title)
                    .font(.title3)
                    .fontWeight(.semibold)
            }

            Text(url.absoluteString)
                .font(.caption)
                .foregroundColor(.secondary)
                .lineLimit(2)
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(.systemBackground))
        .cornerRadius(12)
        .shadow(color: .black.opacity(0.05), radius: 8, x: 0, y: 2)
    }

    private var suggestedTagsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label("Suggested Tags", systemImage: "sparkles")
                .font(.headline)

            Text("Tap to select tags for this URL")
                .font(.caption)
                .foregroundColor(.secondary)

            if viewModel.suggestedTags.isEmpty {
                Text("No tags suggested")
                    .foregroundColor(.secondary)
                    .padding()
            } else {
                FlowLayout(spacing: 8) {
                    ForEach(viewModel.suggestedTags) { tag in
                        SelectableTagChip(
                            tag: tag,
                            isSelected: viewModel.selectedTags.contains(tag)
                        ) {
                            viewModel.toggleTag(tag)
                        }
                    }
                }
            }
        }
    }

    private var selectedTagsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label("Selected Tags (\(viewModel.selectedTags.count))", systemImage: "checkmark.circle.fill")
                .font(.headline)
                .foregroundColor(.green)

            FlowLayout(spacing: 8) {
                ForEach(viewModel.selectedTags) { tag in
                    SelectableTagChip(
                        tag: tag,
                        isSelected: true
                    ) {
                        viewModel.toggleTag(tag)
                    }
                }
            }
        }
        .padding()
        .background(Color.green.opacity(0.05))
        .cornerRadius(12)
    }

    private func saveContent() {
        let content = SharedContent(
            url: url,
            title: viewModel.pageTitle,
            text: nil,
            suggestedTags: viewModel.selectedTags,
            timestamp: Date()
        )
        onSave(content)
    }
}

/// View model for share extension
@MainActor
class ShareViewModel: ObservableObject {
    let url: URL

    @Published var isLoading = true
    @Published var error: String?
    @Published var pageTitle: String?
    @Published var suggestedTags: [Tag] = []
    @Published var selectedTags: [Tag] = []

    private let tagService = TagSuggestionService()

    init(url: URL) {
        self.url = url
        Task {
            await analyzePage()
        }
    }

    func analyzePage() async {
        isLoading = true
        error = nil

        do {
            // Get tag suggestions
            let tags = try await tagService.suggestTags(for: url)
            suggestedTags = tags

            // Try to fetch title
            let contentFetcher = ContentFetcher()
            if let html = try? await contentFetcher.fetchContent(from: url) {
                let parsed = contentFetcher.parseHTML(html)
                pageTitle = parsed.title
            }

            // Auto-select high confidence tags
            selectedTags = tags.filter { $0.confidence >= 0.8 }

            isLoading = false
        } catch {
            self.error = error.localizedDescription
            isLoading = false
        }
    }

    func toggleTag(_ tag: Tag) {
        if selectedTags.contains(tag) {
            selectedTags.removeAll { $0.id == tag.id }
        } else {
            selectedTags.append(tag)
        }
    }
}

struct SelectableTagChip: View {
    let tag: Tag
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 6) {
                Text(tag.category.emoji)
                    .font(.caption)

                Text(tag.name)
                    .font(.callout)
                    .fontWeight(.medium)

                if tag.confidence < 1.0 {
                    Text("\(Int(tag.confidence * 100))%")
                        .font(.caption2)
                        .foregroundColor(.secondary)
                }

                if isSelected {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.caption)
                }
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(isSelected ? Color.accentColor : Color(.systemGray5))
            .foregroundColor(isSelected ? .white : .primary)
            .cornerRadius(12)
        }
        .buttonStyle(.plain)
    }
}

// Flow layout for wrapping tags (duplicate from main app)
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
