import Foundation

/// Service for fetching and parsing web content
public class ContentFetcher {

    public init() {}

    /// Fetches content from a URL
    public func fetchContent(from url: URL) async throws -> String {
        let (data, response) = try await URLSession.shared.data(from: url)

        guard let httpResponse = response as? HTTPURLResponse,
              (200...299).contains(httpResponse.statusCode) else {
            throw ContentFetcherError.invalidResponse
        }

        // Try to detect encoding from response
        let encoding = detectEncoding(from: httpResponse, data: data)

        guard let content = String(data: data, encoding: encoding) else {
            throw ContentFetcherError.unableToDecodeContent
        }

        return content
    }

    /// Parses HTML content and extracts relevant information
    public func parseHTML(_ html: String) -> ParsedContent {
        var title: String?
        var bodyText = ""
        var metaDescription: String?
        var metaKeywords: [String] = []

        // Extract title
        if let titleRange = html.range(of: "<title>(.*?)</title>", options: .regularExpression) {
            let titleMatch = String(html[titleRange])
            title = titleMatch
                .replacingOccurrences(of: "<title>", with: "")
                .replacingOccurrences(of: "</title>", with: "")
                .trimmingCharacters(in: .whitespacesAndNewlines)
        }

        // Extract meta description
        if let descRange = html.range(of: "<meta[^>]*name=\"description\"[^>]*content=\"([^\"]*)\"", options: .regularExpression) {
            let descMatch = String(html[descRange])
            if let contentRange = descMatch.range(of: "content=\"([^\"]*)\"", options: .regularExpression) {
                metaDescription = String(descMatch[contentRange])
                    .replacingOccurrences(of: "content=\"", with: "")
                    .replacingOccurrences(of: "\"", with: "")
            }
        }

        // Extract meta keywords
        if let keywordsRange = html.range(of: "<meta[^>]*name=\"keywords\"[^>]*content=\"([^\"]*)\"", options: .regularExpression) {
            let keywordsMatch = String(html[keywordsRange])
            if let contentRange = keywordsMatch.range(of: "content=\"([^\"]*)\"", options: .regularExpression) {
                let keywordsString = String(keywordsMatch[contentRange])
                    .replacingOccurrences(of: "content=\"", with: "")
                    .replacingOccurrences(of: "\"", with: "")
                metaKeywords = keywordsString.components(separatedBy: ",").map { $0.trimmingCharacters(in: .whitespaces) }
            }
        }

        // Remove script and style tags
        var cleanHTML = html
        cleanHTML = cleanHTML.replacingOccurrences(of: "<script[^>]*>[\\s\\S]*?</script>", with: "", options: .regularExpression)
        cleanHTML = cleanHTML.replacingOccurrences(of: "<style[^>]*>[\\s\\S]*?</style>", with: "", options: .regularExpression)

        // Remove HTML tags to get plain text
        cleanHTML = cleanHTML.replacingOccurrences(of: "<[^>]+>", with: " ", options: .regularExpression)

        // Clean up whitespace
        cleanHTML = cleanHTML.replacingOccurrences(of: "\\s+", with: " ", options: .regularExpression)
        bodyText = cleanHTML.trimmingCharacters(in: .whitespacesAndNewlines)

        return ParsedContent(
            title: title,
            bodyText: bodyText,
            metaDescription: metaDescription,
            metaKeywords: metaKeywords
        )
    }

    private func detectEncoding(from response: HTTPURLResponse, data: Data) -> String.Encoding {
        // Check Content-Type header
        if let contentType = response.value(forHTTPHeaderField: "Content-Type"),
           let charsetRange = contentType.range(of: "charset=([^;]+)", options: .regularExpression) {
            let charset = String(contentType[charsetRange])
                .replacingOccurrences(of: "charset=", with: "")
                .trimmingCharacters(in: .whitespaces)

            if charset.lowercased().contains("utf-8") {
                return .utf8
            }
        }

        // Default to UTF-8
        return .utf8
    }
}

/// Parsed HTML content
public struct ParsedContent {
    public let title: String?
    public let bodyText: String
    public let metaDescription: String?
    public let metaKeywords: [String]

    public init(title: String?, bodyText: String, metaDescription: String?, metaKeywords: [String]) {
        self.title = title
        self.bodyText = bodyText
        self.metaDescription = metaDescription
        self.metaKeywords = metaKeywords
    }
}

/// Errors that can occur during content fetching
public enum ContentFetcherError: LocalizedError {
    case invalidResponse
    case unableToDecodeContent

    public var errorDescription: String? {
        switch self {
        case .invalidResponse:
            return "Invalid response from server"
        case .unableToDecodeContent:
            return "Unable to decode content"
        }
    }
}
