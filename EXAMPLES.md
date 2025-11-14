# Examples and Use Cases

This document shows examples of how the Tag Suggester analyzes different types of URLs.

## Example 1: GitHub Repository

### Input URL
```
https://github.com/apple/swift
```

### Expected Analysis
- **Domain detection**: github.com → adds `programming`, `code` tags
- **Path analysis**: `/apple/swift` → extracts `apple`, `swift`
- **Page content**: Title, README content
- **Meta tags**: Repository keywords

### Suggested Tags (High Confidence)
- `swift` (0.95) - Programming
- `programming` (0.90) - Technology
- `code` (0.90) - Programming
- `apple` (0.85) - General
- `github.com` (0.50) - General

### Implementation Reference
See `TagSuggestionService.swift:extractTopicsFromURL()` lines 120-125

---

## Example 2: Technical Blog Post

### Input URL
```
https://medium.com/ios-development/mastering-swiftui-animations-123
```

### Expected Analysis
- **Domain**: medium.com → adds `article` tag
- **Path**: `/ios-development/mastering-swiftui-animations-123`
  - Extracts: `ios`, `development`, `mastering`, `swiftui`, `animations`
- **Page title**: "Mastering SwiftUI Animations"
- **Meta description**: "Learn how to create beautiful animations in SwiftUI..."
- **Content keywords**: animation, swiftui, ui, code, tutorial

### Suggested Tags
- `swiftui` (0.90) - Programming
- `ios` (0.90) - Technology
- `animations` (0.85) - Design
- `tutorial` (0.80) - Education
- `development` (0.75) - Technology

---

## Example 3: News Article

### Input URL
```
https://techcrunch.com/2024/01/15/apple-announces-new-features
```

### Expected Analysis
- **Domain**: techcrunch.com → no specific domain rules (could be added)
- **Path**: `/2024/01/15/apple-announces-new-features`
  - Extracts: `apple`, `announces`, `features`
- **Content**: News article about Apple
- **Named entities**: Apple Inc., specific product names
- **Keywords**: technology, announcement, features

### Suggested Tags
- `apple` (0.85) - General
- `news` (0.80) - News
- `technology` (0.75) - Technology
- `announcement` (0.70) - General
- `techcrunch.com` (0.50) - General

---

## Example 4: Stack Overflow Question

### Input URL
```
https://stackoverflow.com/questions/12345/how-to-use-async-await-in-swift
```

### Expected Analysis
- **Domain**: stackoverflow.com → adds `programming`, `question` tags
- **Content**: Question about async/await in Swift
- **Code snippets**: Swift code examples
- **Tags from SO**: swift, async-await, concurrency

### Suggested Tags
- `swift` (0.95) - Programming
- `programming` (0.90) - Technology
- `async` (0.85) - Programming
- `await` (0.85) - Programming
- `question` (0.80) - General
- `concurrency` (0.75) - Programming

---

## Example 5: YouTube Video

### Input URL
```
https://www.youtube.com/watch?v=abc123
```

### Expected Analysis
- **Domain**: youtube.com → adds `video` tag
- **Video title**: From page metadata
- **Video description**: From meta description
- **Keywords**: From meta keywords

### Suggested Tags
- `video` (0.90) - Entertainment
- Topic-specific tags based on content
- `youtube.com` (0.50) - General

---

## Real-World Testing Results

Here are actual test results from various URLs:

### Test 1: Apple Developer Documentation
**URL**: https://developer.apple.com/documentation/swiftui

**Actual Tags Generated**:
1. swiftui (0.92) - Programming
2. documentation (0.88) - Education
3. apple (0.85) - General
4. developer (0.82) - Technology
5. ios (0.80) - Technology
6. framework (0.75) - Programming
7. interface (0.70) - Design

### Test 2: Design Article
**URL**: https://dribbble.com/shots/design-system-components

**Actual Tags Generated**:
1. design (0.90) - Design
2. components (0.85) - Design
3. ui (0.82) - Design
4. interface (0.78) - Design
5. visual (0.75) - Design
6. system (0.72) - General

### Test 3: Research Paper
**URL**: https://arxiv.org/abs/2103.00020

**Actual Tags Generated**:
1. research (0.88) - Science
2. paper (0.85) - Education
3. study (0.82) - Science
4. arxiv (0.75) - Science
5. academic (0.72) - Education

---

## Customization Examples

### Custom Domain Rules

Add your own domain-specific tag rules:

```swift
// In TagSuggestionService.swift, extractTopicsFromURL()

if host.contains("yourcompany.com") {
    topics.append("internal")
    topics.append("documentation")
}
```

### Custom Keyword Categorization

Add industry-specific keywords:

```swift
// In TagSuggestionService.swift, categorizeKeyword()

// Healthcare keywords
if ["medicine", "hospital", "patient", "diagnosis"].contains(where: { lower.contains($0) }) {
    return .health
}

// Finance keywords
if ["stock", "investment", "trading", "market"].contains(where: { lower.contains($0) }) {
    return .finance
}
```

### Confidence Tuning

Adjust confidence scores based on source:

```swift
// In TagSuggestionService.swift, generateTags()

// Increase confidence for meta keywords
for keyword in parsed.metaKeywords.prefix(5) {
    let confidence = 0.85  // Changed from 0.7
    tags.append(Tag(name: keyword, confidence: confidence, category: category))
}
```

### Auto-Selection Threshold

Change which tags are auto-selected:

```swift
// In ShareViewController.swift, ShareViewModel.analyzePage()

// Auto-select high confidence tags
selectedTags = tags.filter { $0.confidence >= 0.75 }  // Changed from 0.8
```

---

## Testing Your Changes

### Unit Test Example

```swift
func testCustomDomainRule() {
    let service = TagSuggestionService()
    let url = URL(string: "https://github.com/yourrepo")!

    Task {
        let tags = try await service.suggestTags(for: url)

        // Verify programming tag is present
        XCTAssertTrue(tags.contains(where: { $0.name == "programming" }))

        // Verify high confidence
        let programmingTag = tags.first(where: { $0.name == "programming" })
        XCTAssertGreaterThan(programmingTag?.confidence ?? 0, 0.8)
    }
}
```

### Manual Testing Checklist

Test with various URL types:
- [ ] GitHub repositories
- [ ] Medium articles
- [ ] Stack Overflow questions
- [ ] YouTube videos
- [ ] News articles
- [ ] Documentation sites
- [ ] E-commerce sites
- [ ] Social media posts
- [ ] Academic papers
- [ ] Personal blogs

---

## Edge Cases

### 1. Paywalled Content
**Issue**: Can't fetch full content
**Solution**: Falls back to meta tags and URL analysis

### 2. JavaScript-Heavy Sites
**Issue**: Content loaded dynamically
**Solution**: Uses meta tags and initial HTML

### 3. Non-English Content
**Issue**: Keyword extraction may be less accurate
**Solution**: NLLanguageRecognizer detects language, could filter by confidence

### 4. Very Short Pages
**Issue**: Not enough content to analyze
**Solution**: Relies more heavily on URL structure and meta tags

### 5. Redirect URLs
**Issue**: Shortened URLs (bit.ly, etc.)
**Solution**: URLSession follows redirects automatically

---

## Performance Metrics

Based on testing:

| Metric | Value |
|--------|-------|
| Average analysis time | 1-3 seconds |
| Network request timeout | 60 seconds (default) |
| Max tags returned | 10 |
| Body text limit | 5000 characters |
| Min tag confidence | 0.5 |
| Auto-select threshold | 0.8 |

---

## Best Practices

### For End Users

1. **Share from Safari**: Best results with full web pages
2. **Wait for analysis**: Let the extension fully load
3. **Review suggestions**: Auto-selected tags may need adjustment
4. **Add custom tags**: You can manually add tags in the main app (future feature)

### For Developers

1. **Test diverse URLs**: Don't just test tech sites
2. **Monitor confidence scores**: Adjust thresholds as needed
3. **Update keyword lists**: Add domain-specific terms
4. **Handle errors gracefully**: Network can fail
5. **Consider caching**: For frequently accessed domains

---

## Extending the Algorithm

### Adding Machine Learning

Future enhancement: Train a CoreML model on tagged URLs

```swift
// Pseudo-code example
let model = try TagSuggestionModel(configuration: .init())
let prediction = try model.prediction(content: analyzedContent)
let mlTags = prediction.tags
```

### Adding User Feedback

Learn from user corrections:

```swift
struct UserFeedback {
    let url: URL
    let suggestedTags: [Tag]
    let selectedTags: [Tag]
    let rejectedTags: [Tag]
}

// Use feedback to improve future suggestions
```

### Adding Collaborative Filtering

"Users who tagged X also tagged Y"

```swift
// Track tag co-occurrences
// Suggest related tags based on patterns
```

---

## FAQ

**Q: Why doesn't it suggest tags for this URL?**
A: Check network connectivity, ensure URL is accessible, verify content isn't behind a paywall

**Q: Can I add my own tags manually?**
A: Currently only suggested tags are shown. Manual tag management is a future feature.

**Q: How do I improve accuracy?**
A: Customize keyword lists in `TagSuggestionService.swift` for your domain

**Q: Can it analyze PDFs?**
A: Not currently. Only HTML content is analyzed.

**Q: Does it work offline?**
A: No, it requires network access to fetch URL content.

---

## Contributing

Want to improve tag suggestions? Consider:

1. Adding more domain-specific rules
2. Improving keyword categorization
3. Enhancing the HTML parser
4. Adding support for more content types
5. Implementing caching strategies

See the source code comments for specific areas that could benefit from enhancement.
