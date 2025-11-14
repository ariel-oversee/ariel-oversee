# iOS Share Sheet Tag Suggester

An iOS share sheet extension that accepts URLs and provides intelligent tag suggestions based on the content.

## Features

- 📱 Share Extension integration
- 🔗 URL content fetching and parsing
- 🏷️ Intelligent tag suggestions based on content analysis
- ✨ SwiftUI interface
- 🔄 Seamless integration with iOS share sheet

## Architecture

- **Main App**: Hosts the share extension and displays saved tags
- **Share Extension**: Handles shared URLs and provides tag suggestions
- **Shared Models**: Common data structures for tags and content
- **Content Analyzer**: Analyzes webpage content to suggest relevant tags

## Requirements

- iOS 16.0+
- Xcode 15.0+
- Swift 5.9+

## Project Structure

```
├── App/                    # Main iOS application
│   ├── ContentView.swift
│   └── TagSuggesterApp.swift
├── ShareExtension/         # Share extension target
│   ├── ShareViewController.swift
│   └── Info.plist
├── Sources/                # Shared code
│   └── TagSuggester/
│       ├── Models/
│       ├── Services/
│       └── Utilities/
└── Package.swift
```

## Setup

1. Open the Xcode project
2. Configure your development team
3. Build and run the main app
4. Test the share extension by sharing a URL from Safari

## Usage

1. Open Safari or any app with a URL
2. Tap the Share button
3. Select "Tag Suggester"
4. View suggested tags based on the content
5. Select tags to save

## License

MIT
