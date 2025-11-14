# Architecture Documentation

## Overview

Tag Suggester is an iOS application that provides intelligent tag suggestions for URLs shared via the iOS share sheet. The architecture follows clean code principles with separation of concerns across multiple layers.

## System Architecture

```
┌─────────────────────────────────────────────────┐
│                  iOS Share Sheet                 │
└──────────────────┬──────────────────────────────┘
                   │ URL
                   ▼
┌─────────────────────────────────────────────────┐
│            Share Extension Target                │
│  ┌─────────────────────────────────────────┐   │
│  │      ShareViewController                 │   │
│  │  • Receives shared URL                   │   │
│  │  • Coordinates UI and services           │   │
│  └──────────────┬───────────────────────────┘   │
│                 │                                │
│  ┌──────────────▼───────────────────────────┐   │
│  │         ShareViewModel                    │   │
│  │  • Manages state                          │   │
│  │  • Orchestrates analysis                  │   │
│  │  • Handles tag selection                  │   │
│  └──────────────┬───────────────────────────┘   │
└─────────────────┼───────────────────────────────┘
                  │
                  │ Uses
                  ▼
┌─────────────────────────────────────────────────┐
│          TagSuggester Package (Shared)          │
│                                                  │
│  ┌────────────────────────────────────────┐    │
│  │     TagSuggestionService                │    │
│  │  • Main orchestration service           │    │
│  │  • Combines multiple analysis methods   │    │
│  └────────┬────────────────────────────────┘    │
│           │                                      │
│           │ Uses                                 │
│           ▼                                      │
│  ┌────────────────────────────────────────┐    │
│  │       ContentFetcher                    │    │
│  │  • HTTP requests                        │    │
│  │  • HTML parsing                         │    │
│  │  • Encoding detection                   │    │
│  └─────────────────────────────────────────┘    │
│                                                  │
│  ┌────────────────────────────────────────┐    │
│  │          Models                         │    │
│  │  • Tag                                  │    │
│  │  • SharedContent                        │    │
│  │  • ContentAnalysis                      │    │
│  └─────────────────────────────────────────┘    │
└──────────────────┬───────────────────────────────┘
                   │ Stores
                   ▼
┌─────────────────────────────────────────────────┐
│              App Group Container                 │
│  • Shared UserDefaults                          │
│  • group.com.tagsuggester.shared                │
└──────────────────┬───────────────────────────────┘
                   │ Reads
                   ▼
┌─────────────────────────────────────────────────┐
│                Main App Target                   │
│  ┌─────────────────────────────────────────┐   │
│  │      TagSuggesterApp                     │   │
│  │  • App lifecycle                         │   │
│  │  • Environment setup                     │   │
│  └──────────────┬───────────────────────────┘   │
│                 │                                │
│  ┌──────────────▼───────────────────────────┐   │
│  │      SharedContentStore                   │   │
│  │  • ObservableObject                       │   │
│  │  • Manages saved content                  │   │
│  │  • Syncs with App Group storage           │   │
│  └──────────────┬───────────────────────────┘   │
│                 │                                │
│  ┌──────────────▼───────────────────────────┐   │
│  │          ContentView                      │   │
│  │  • Main UI                                │   │
│  │  • Lists saved URLs and tags              │   │
│  │  • Detail views                           │   │
│  └───────────────────────────────────────────┘   │
└─────────────────────────────────────────────────┘
```

## Core Components

### 1. Share Extension

**Purpose**: Handles URLs shared from other apps and provides the tag suggestion interface.

**Components**:

- **ShareViewController**: UIKit view controller that hosts the SwiftUI interface
  - Extracts URLs from NSExtensionItem
  - Manages extension lifecycle
  - Handles save/cancel actions

- **ShareView**: SwiftUI interface for the extension
  - Displays loading state
  - Shows suggested tags
  - Allows tag selection
  - Error handling

- **ShareViewModel**: Business logic layer
  - Fetches and analyzes content
  - Manages tag suggestions
  - Handles tag selection state
  - Auto-selects high-confidence tags

### 2. TagSuggester Package

**Purpose**: Shared business logic used by both the main app and share extension.

**Services**:

- **TagSuggestionService**
  - Main entry point for tag analysis
  - Combines multiple analysis techniques:
    - Natural Language Processing (NLP)
    - URL structure analysis
    - Meta tag extraction
    - Keyword frequency analysis
  - Categorizes and ranks tags
  - Returns top suggestions

- **ContentFetcher**
  - Makes HTTP requests to fetch webpage content
  - Handles different character encodings
  - Parses HTML to extract:
    - Page title
    - Meta description
    - Meta keywords
    - Body text
  - Removes script/style tags
  - Cleans whitespace

**Models**:

- **Tag**
  ```swift
  struct Tag {
      let id: UUID
      let name: String
      let confidence: Double  // 0.0 to 1.0
      let category: TagCategory
  }
  ```

- **TagCategory**
  - Enum with categories: general, technology, programming, design, etc.
  - Each category has an emoji and display name

- **SharedContent**
  ```swift
  struct SharedContent {
      let url: URL
      let title: String?
      let text: String?
      let suggestedTags: [Tag]
      let timestamp: Date
  }
  ```

- **ContentAnalysis**
  - Intermediate data structure
  - Contains keywords, entities, topics, language

### 3. Main App

**Purpose**: Displays saved URLs with their tags and provides management features.

**Components**:

- **TagSuggesterApp**: App entry point
  - Creates SharedContentStore
  - Sets up environment

- **SharedContentStore**: ObservableObject
  - Manages saved content list
  - Syncs with App Group UserDefaults
  - Provides CRUD operations

- **ContentView**: Main UI
  - Empty state with instructions
  - List of saved URLs
  - Detail view for each item
  - Swipe to delete

- **UI Components**:
  - TagChip: Visual representation of tags
  - FlowLayout: Custom layout for wrapping tags
  - ContentItemRow: List row component
  - ContentDetailView: Full-screen detail view

## Data Flow

### 1. Sharing a URL

```
User shares URL in Safari
        ↓
iOS presents Share Sheet
        ↓
User selects "Tag Suggester"
        ↓
ShareViewController receives NSExtensionItem
        ↓
Extracts URL from extension item
        ↓
ShareViewModel.analyzePage() called
        ↓
TagSuggestionService.suggestTags(url)
        ↓
ContentFetcher.fetchContent(url)
        ↓
HTTP request to fetch HTML
        ↓
ContentFetcher.parseHTML(html)
        ↓
Extract title, meta tags, body text
        ↓
TagSuggestionService.analyzeContent()
        ↓
NLTagger extracts nouns and entities
        ↓
Calculate word frequency
        ↓
Extract topics from URL
        ↓
TagSuggestionService.generateTags()
        ↓
Categorize keywords
        ↓
Assign confidence scores
        ↓
Remove duplicates
        ↓
Sort by confidence
        ↓
Return top 10 tags
        ↓
ShareViewModel updates UI
        ↓
User selects tags
        ↓
ShareViewController.saveContent()
        ↓
Encode SharedContent to JSON
        ↓
Save to App Group UserDefaults
        ↓
Extension dismisses
        ↓
Main app reloads data
        ↓
Display in ContentView
```

### 2. Tag Analysis Algorithm

The tag suggestion algorithm uses multiple techniques:

**1. Natural Language Processing**
- Uses Apple's NLTagger framework
- Extracts nouns (potential keywords)
- Identifies named entities (people, places, organizations)
- Detects language

**2. Meta Tag Extraction**
- Parses `<meta name="keywords">` tags
- Extracts `<meta name="description">` content
- Gets page title from `<title>` tag

**3. URL Structure Analysis**
- Analyzes domain (github.com → programming)
- Extracts path components
- Maps known domains to categories

**4. Keyword Frequency**
- Counts word occurrences in body text
- Filters common words
- Ranks by frequency

**5. Confidence Scoring**
- Topics from URL: 0.9 (highest)
- Named entities: 0.8
- Meta keywords: 0.7
- Extracted keywords: 0.6
- Domain tag: 0.5

**6. Categorization**
- Keyword matching against category dictionaries
- Programming terms → programming category
- Tech terms → technology category
- Design terms → design category
- etc.

## Technology Stack

- **Language**: Swift 5.9+
- **UI Framework**: SwiftUI
- **Minimum iOS**: 16.0
- **Package Manager**: Swift Package Manager
- **NLP**: Apple's Natural Language framework
- **Networking**: URLSession
- **Storage**: UserDefaults with App Groups
- **Extension**: Share Extension

## Design Patterns

### MVVM (Model-View-ViewModel)
- Models: Tag, SharedContent, etc.
- Views: SwiftUI views (ContentView, ShareView, etc.)
- ViewModels: ShareViewModel, SharedContentStore

### Service Layer
- Services handle business logic
- Services are stateless and reusable
- Services can be injected for testing

### Repository Pattern
- SharedContentStore acts as repository
- Abstracts storage implementation
- Provides clean API for data access

### Observer Pattern
- ObservableObject and @Published for state management
- SwiftUI automatically observes changes
- Reactive UI updates

## Data Persistence

### App Groups
- Identifier: `group.com.tagsuggester.shared`
- Allows data sharing between app and extension
- Required for share extensions to save data

### Storage Format
- JSON encoding of SharedContent array
- Stored in UserDefaults with key "savedContent"
- Automatically synced between targets

### Data Model
```json
[
  {
    "url": "https://example.com/article",
    "title": "Sample Article",
    "text": null,
    "suggestedTags": [
      {
        "id": "uuid",
        "name": "programming",
        "confidence": 0.9,
        "category": "programming"
      }
    ],
    "timestamp": "2025-01-01T12:00:00Z"
  }
]
```

## Security Considerations

### Network Security
- Uses HTTPS by default
- Validates HTTP response codes
- Handles encoding safely

### Data Privacy
- All processing happens on-device
- No data sent to external servers
- User controls what gets saved

### Extension Security
- Share extension runs in isolated sandbox
- Limited access to system resources
- App Groups for controlled data sharing

## Performance Optimizations

### Content Analysis
- Limits body text to first 5000 characters
- Returns only top 10 tags
- Removes duplicate tags efficiently

### Network
- Single HTTP request per URL
- Async/await for non-blocking operations
- Timeout handling (URLSession default)

### UI
- Lazy loading in lists
- Efficient SwiftUI updates
- Custom layout for tag wrapping

## Testing Strategy

### Unit Tests
- Test tag suggestion algorithm
- Test content parsing
- Test keyword extraction
- Test categorization logic

### Integration Tests
- Test data flow between components
- Test App Group storage
- Test extension lifecycle

### UI Tests
- Test main app navigation
- Test share extension flow
- Test tag selection

## Future Enhancements

### Algorithmic Improvements
- Machine learning model for tag suggestion
- User feedback learning
- Context-aware categorization
- Multi-language support

### Features
- Tag editing and management
- Tag search and filtering
- Tag statistics and analytics
- Export capabilities
- iCloud sync
- Tag hierarchies/relationships

### Performance
- Cache frequently accessed content
- Background processing
- Batch operations
- Optimized HTML parsing

### UX
- Dark mode optimization
- Accessibility improvements
- Keyboard shortcuts
- Widget support
- Siri shortcuts
