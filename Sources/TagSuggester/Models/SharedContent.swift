import Foundation

/// Represents content shared via the share sheet
public struct SharedContent: Codable {
    public let url: URL
    public let title: String?
    public let text: String?
    public let suggestedTags: [Tag]
    public let timestamp: Date

    public init(url: URL, title: String? = nil, text: String? = nil, suggestedTags: [Tag] = [], timestamp: Date = Date()) {
        self.url = url
        self.title = title
        self.text = text
        self.suggestedTags = suggestedTags
        self.timestamp = timestamp
    }
}

/// Result of content analysis
public struct ContentAnalysis {
    public let keywords: [String]
    public let entities: [String]
    public let topics: [String]
    public let language: String?

    public init(keywords: [String] = [], entities: [String] = [], topics: [String] = [], language: String? = nil) {
        self.keywords = keywords
        self.entities = entities
        self.topics = topics
        self.language = language
    }
}
