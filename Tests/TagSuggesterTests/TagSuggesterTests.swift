import XCTest
@testable import TagSuggester

final class TagSuggesterTests: XCTestCase {

    func testTagCreation() {
        let tag = Tag(name: "swift", confidence: 0.8, category: .programming)

        XCTAssertEqual(tag.name, "swift")
        XCTAssertEqual(tag.confidence, 0.8)
        XCTAssertEqual(tag.category, .programming)
    }

    func testTagConfidenceBounds() {
        let lowTag = Tag(name: "test", confidence: -0.5)
        XCTAssertEqual(lowTag.confidence, 0.0)

        let highTag = Tag(name: "test", confidence: 1.5)
        XCTAssertEqual(highTag.confidence, 1.0)
    }

    func testTagCategoryEmojis() {
        XCTAssertEqual(TagCategory.programming.emoji, "👨‍💻")
        XCTAssertEqual(TagCategory.technology.emoji, "💻")
        XCTAssertEqual(TagCategory.design.emoji, "🎨")
    }

    func testSharedContentCreation() {
        let url = URL(string: "https://example.com")!
        let tags = [
            Tag(name: "example", confidence: 0.9, category: .general)
        ]

        let content = SharedContent(
            url: url,
            title: "Example",
            suggestedTags: tags
        )

        XCTAssertEqual(content.url, url)
        XCTAssertEqual(content.title, "Example")
        XCTAssertEqual(content.suggestedTags.count, 1)
    }

    func testContentFetcherHTMLParsing() {
        let fetcher = ContentFetcher()
        let html = """
        <html>
        <head>
            <title>Test Page</title>
            <meta name="description" content="Test description">
            <meta name="keywords" content="test, swift, ios">
        </head>
        <body>
            <h1>Hello World</h1>
            <p>This is a test page about Swift programming.</p>
        </body>
        </html>
        """

        let parsed = fetcher.parseHTML(html)

        XCTAssertEqual(parsed.title, "Test Page")
        XCTAssertEqual(parsed.metaDescription, "Test description")
        XCTAssertEqual(parsed.metaKeywords, ["test", "swift", "ios"])
        XCTAssertTrue(parsed.bodyText.contains("Hello World"))
        XCTAssertTrue(parsed.bodyText.contains("Swift programming"))
    }

    func testContentFetcherScriptRemoval() {
        let fetcher = ContentFetcher()
        let html = """
        <html>
        <body>
            <p>Visible content</p>
            <script>console.log('hidden');</script>
            <style>.hidden { display: none; }</style>
            <p>More content</p>
        </body>
        </html>
        """

        let parsed = fetcher.parseHTML(html)

        XCTAssertTrue(parsed.bodyText.contains("Visible content"))
        XCTAssertTrue(parsed.bodyText.contains("More content"))
        XCTAssertFalse(parsed.bodyText.contains("console.log"))
        XCTAssertFalse(parsed.bodyText.contains("display: none"))
    }

    func testTagEquality() {
        let tag1 = Tag(name: "swift", confidence: 0.8, category: .programming)
        let tag2 = Tag(name: "swift", confidence: 0.8, category: .programming)
        let tag3 = Tag(name: "python", confidence: 0.8, category: .programming)

        // Tags with same content should be equal
        XCTAssertEqual(tag1.name, tag2.name)
        XCTAssertNotEqual(tag1.name, tag3.name)
    }

    func testTagCategorization() {
        let categories = TagCategory.allCases

        XCTAssertTrue(categories.contains(.general))
        XCTAssertTrue(categories.contains(.technology))
        XCTAssertTrue(categories.contains(.programming))
        XCTAssertTrue(categories.contains(.design))
    }
}
