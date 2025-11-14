import Foundation
import NaturalLanguage

/// Service for analyzing content and suggesting relevant tags
public class TagSuggestionService {

    private let contentFetcher: ContentFetcher

    public init(contentFetcher: ContentFetcher = ContentFetcher()) {
        self.contentFetcher = contentFetcher
    }

    /// Analyzes URL content and suggests tags
    public func suggestTags(for url: URL) async throws -> [Tag] {
        // Fetch content
        let html = try await contentFetcher.fetchContent(from: url)
        let parsed = contentFetcher.parseHTML(html)

        // Analyze content
        let analysis = analyzeContent(parsed: parsed, url: url)

        // Generate tags from analysis
        var tags = generateTags(from: analysis, url: url)

        // Add tags from meta keywords if available
        if !parsed.metaKeywords.isEmpty {
            let metaTags = parsed.metaKeywords.prefix(5).map { keyword in
                Tag(name: keyword.lowercased(), confidence: 0.7, category: .general)
            }
            tags.append(contentsOf: metaTags)
        }

        // Remove duplicates and sort by confidence
        tags = removeDuplicates(tags)
        tags.sort { $0.confidence > $1.confidence }

        // Return top 10 tags
        return Array(tags.prefix(10))
    }

    /// Analyzes parsed content
    private func analyzeContent(parsed: ParsedContent, url: URL) -> ContentAnalysis {
        var keywords: [String] = []
        var entities: [String] = []
        var topics: [String] = []

        // Combine text for analysis
        let textToAnalyze = [
            parsed.title ?? "",
            parsed.metaDescription ?? "",
            String(parsed.bodyText.prefix(5000)) // Limit to first 5000 chars
        ].joined(separator: " ")

        // Extract keywords using NLTagger
        let tagger = NLTagger(tagSchemes: [.lexicalClass, .nameType])
        tagger.string = textToAnalyze

        // Extract nouns (potential keywords)
        tagger.enumerateTags(in: textToAnalyze.startIndex..<textToAnalyze.endIndex,
                            unit: .word,
                            scheme: .lexicalClass) { tag, range in
            if tag == .noun {
                let word = String(textToAnalyze[range]).lowercased()
                if word.count > 3 && !isCommonWord(word) {
                    keywords.append(word)
                }
            }
            return true
        }

        // Extract named entities
        tagger.enumerateTags(in: textToAnalyze.startIndex..<textToAnalyze.endIndex,
                            unit: .word,
                            scheme: .nameType) { tag, range in
            if let tag = tag {
                let entity = String(textToAnalyze[range])
                entities.append(entity)
            }
            return true
        }

        // Extract topics from URL domain
        topics.append(contentsOf: extractTopicsFromURL(url))

        // Get word frequency
        let wordFrequency = calculateWordFrequency(in: textToAnalyze)
        let topWords = Array(wordFrequency.sorted { $0.value > $1.value }.prefix(15).map { $0.key })
        keywords.append(contentsOf: topWords)

        return ContentAnalysis(
            keywords: Array(Set(keywords)),
            entities: Array(Set(entities)),
            topics: topics,
            language: detectLanguage(text: textToAnalyze)
        )
    }

    /// Generates tags from content analysis
    private func generateTags(from analysis: ContentAnalysis, url: URL) -> [Tag] {
        var tags: [Tag] = []

        // Create tags from keywords with medium confidence
        for keyword in analysis.keywords.prefix(10) {
            let category = categorizeKeyword(keyword)
            let confidence = 0.6
            tags.append(Tag(name: keyword, confidence: confidence, category: category))
        }

        // Create tags from entities with higher confidence
        for entity in analysis.entities.prefix(5) {
            let category = categorizeKeyword(entity.lowercased())
            let confidence = 0.8
            tags.append(Tag(name: entity.lowercased(), confidence: confidence, category: category))
        }

        // Create tags from topics with highest confidence
        for topic in analysis.topics {
            let category = categorizeKeyword(topic)
            let confidence = 0.9
            tags.append(Tag(name: topic, confidence: confidence, category: category))
        }

        // Add domain-based tag
        if let host = url.host {
            let domain = host.replacingOccurrences(of: "www.", with: "")
            tags.append(Tag(name: domain, confidence: 0.5, category: .general))
        }

        return tags
    }

    /// Extracts topics from URL structure
    private func extractTopicsFromURL(_ url: URL) -> [String] {
        var topics: [String] = []

        // Check domain for tech-related sites
        if let host = url.host?.lowercased() {
            if host.contains("github") || host.contains("gitlab") {
                topics.append("programming")
                topics.append("code")
            } else if host.contains("medium") || host.contains("blog") {
                topics.append("article")
            } else if host.contains("youtube") || host.contains("vimeo") {
                topics.append("video")
            } else if host.contains("stackoverflow") {
                topics.append("programming")
                topics.append("question")
            } else if host.contains("reddit") {
                topics.append("discussion")
            } else if host.contains("twitter") || host.contains("x.com") {
                topics.append("social")
            }
        }

        // Extract from path
        let pathComponents = url.pathComponents.filter { $0 != "/" }
        for component in pathComponents.prefix(2) {
            let cleaned = component.lowercased()
                .replacingOccurrences(of: "-", with: " ")
                .replacingOccurrences(of: "_", with: " ")
            if cleaned.count > 3 && !isCommonWord(cleaned) {
                topics.append(cleaned)
            }
        }

        return topics
    }

    /// Categorizes a keyword into a tag category
    private func categorizeKeyword(_ keyword: String) -> TagCategory {
        let lower = keyword.lowercased()

        // Technology keywords
        if ["programming", "code", "software", "tech", "computer", "algorithm", "data", "api", "development"].contains(where: { lower.contains($0) }) {
            return .technology
        }

        // Programming keywords
        if ["swift", "python", "java", "javascript", "rust", "go", "kotlin", "function", "class", "variable"].contains(where: { lower.contains($0) }) {
            return .programming
        }

        // Design keywords
        if ["design", "ui", "ux", "interface", "visual", "graphic", "layout", "color"].contains(where: { lower.contains($0) }) {
            return .design
        }

        // Business keywords
        if ["business", "marketing", "strategy", "management", "startup", "entrepreneur", "revenue"].contains(where: { lower.contains($0) }) {
            return .business
        }

        // Science keywords
        if ["science", "research", "study", "experiment", "biology", "physics", "chemistry"].contains(where: { lower.contains($0) }) {
            return .science
        }

        // News keywords
        if ["news", "breaking", "report", "journalist", "media", "press"].contains(where: { lower.contains($0) }) {
            return .news
        }

        // Education keywords
        if ["education", "learning", "tutorial", "course", "lesson", "teach", "student"].contains(where: { lower.contains($0) }) {
            return .education
        }

        return .general
    }

    /// Calculates word frequency in text
    private func calculateWordFrequency(in text: String) -> [String: Int] {
        let words = text
            .lowercased()
            .components(separatedBy: .whitespacesAndNewlines)
            .filter { $0.count > 3 && !isCommonWord($0) }

        var frequency: [String: Int] = [:]
        for word in words {
            frequency[word, default: 0] += 1
        }

        return frequency
    }

    /// Detects the language of text
    private func detectLanguage(text: String) -> String? {
        let recognizer = NLLanguageRecognizer()
        recognizer.processString(text)
        return recognizer.dominantLanguage?.rawValue
    }

    /// Checks if a word is a common word to filter out
    private func isCommonWord(_ word: String) -> Bool {
        let commonWords = Set([
            "this", "that", "with", "from", "have", "been", "were", "will",
            "your", "their", "which", "about", "could", "would", "should",
            "there", "where", "when", "what", "more", "most", "some", "than",
            "them", "these", "those", "very", "also", "into", "such", "through"
        ])
        return commonWords.contains(word.lowercased())
    }

    /// Removes duplicate tags, keeping the one with highest confidence
    private func removeDuplicates(_ tags: [Tag]) -> [Tag] {
        var seen: [String: Tag] = [:]

        for tag in tags {
            let key = tag.name.lowercased()
            if let existing = seen[key] {
                if tag.confidence > existing.confidence {
                    seen[key] = tag
                }
            } else {
                seen[key] = tag
            }
        }

        return Array(seen.values)
    }
}
