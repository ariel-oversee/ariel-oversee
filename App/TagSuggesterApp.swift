import SwiftUI

@main
struct TagSuggesterApp: App {
    @StateObject private var contentStore = SharedContentStore()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(contentStore)
        }
    }
}

/// Store for managing shared content across the app
class SharedContentStore: ObservableObject {
    @Published var savedItems: [SharedContent] = []

    private let userDefaults: UserDefaults

    init() {
        // Use shared app group for communication with extension
        if let groupDefaults = UserDefaults(suiteName: "group.com.tagsuggester.shared") {
            self.userDefaults = groupDefaults
        } else {
            self.userDefaults = .standard
        }

        loadSavedItems()
    }

    func loadSavedItems() {
        guard let data = userDefaults.data(forKey: "savedContent"),
              let items = try? JSONDecoder().decode([SharedContent].self, from: data) else {
            return
        }
        savedItems = items.sorted { $0.timestamp > $1.timestamp }
    }

    func saveItem(_ item: SharedContent) {
        savedItems.insert(item, at: 0)
        save()
    }

    func deleteItem(_ item: SharedContent) {
        savedItems.removeAll { $0.url == item.url }
        save()
    }

    private func save() {
        if let data = try? JSONEncoder().encode(savedItems) {
            userDefaults.set(data, forKey: "savedContent")
        }
    }
}
