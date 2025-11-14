import Foundation

/// Represents a tag that can be applied to content
public struct Tag: Identifiable, Codable, Hashable {
    public let id: UUID
    public let name: String
    public let confidence: Double // 0.0 to 1.0 confidence score
    public let category: TagCategory

    public init(id: UUID = UUID(), name: String, confidence: Double = 1.0, category: TagCategory = .general) {
        self.id = id
        self.name = name
        self.confidence = max(0.0, min(1.0, confidence))
        self.category = category
    }
}

/// Categories for organizing tags
public enum TagCategory: String, Codable, CaseIterable {
    case general
    case technology
    case programming
    case design
    case business
    case science
    case entertainment
    case news
    case education
    case health
    case finance

    public var displayName: String {
        rawValue.capitalized
    }

    public var emoji: String {
        switch self {
        case .general: return "🏷️"
        case .technology: return "💻"
        case .programming: return "👨‍💻"
        case .design: return "🎨"
        case .business: return "💼"
        case .science: return "🔬"
        case .entertainment: return "🎬"
        case .news: return "📰"
        case .education: return "📚"
        case .health: return "🏥"
        case .finance: return "💰"
        }
    }
}
