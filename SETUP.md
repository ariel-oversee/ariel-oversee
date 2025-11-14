# Setup Instructions

This document provides step-by-step instructions for setting up the Tag Suggester iOS project.

## Prerequisites

- macOS 13.0 or later
- Xcode 15.0 or later
- iOS 16.0+ device or simulator
- Apple Developer account (for device testing)

## Project Setup

### 1. Create Xcode Project

Since this project uses Swift Package Manager for shared code, you'll need to create an Xcode project:

1. Open Xcode
2. Create a new project (File > New > Project)
3. Choose "iOS" > "App"
4. Configure the project:
   - **Product Name**: TagSuggester
   - **Team**: Select your development team
   - **Organization Identifier**: com.yourcompany (or your preferred identifier)
   - **Interface**: SwiftUI
   - **Language**: Swift
   - **Storage**: None
   - **Testing**: Include if desired

5. Save the project in this repository directory

### 2. Replace Generated Files

After creating the Xcode project, replace these files with the ones in this repository:

- `App/TagSuggesterApp.swift` → Replace the generated App file
- `App/ContentView.swift` → Replace the generated ContentView
- `App/Info.plist` → Use the provided Info.plist
- `App/Assets.xcassets` → Use the provided assets

### 3. Add Swift Package

1. In Xcode, go to File > Add Packages...
2. Click the "Add Local..." button
3. Navigate to this repository's root directory
4. Select the `Package.swift` file
5. Click "Add Package"
6. Select "TagSuggester" library and add it to your app target

### 4. Add Share Extension Target

1. In Xcode, go to File > New > Target
2. Choose "iOS" > "Share Extension"
3. Configure the extension:
   - **Product Name**: ShareExtension
   - **Team**: Same as main app
   - **Language**: Swift
4. Click "Finish"
5. When prompted about activating the scheme, click "Activate"

### 5. Configure Share Extension

1. Delete the generated `ShareViewController.swift` in the ShareExtension group
2. Add the `ShareExtension/ShareViewController.swift` from this repository
3. Replace the generated `Info.plist` with `ShareExtension/Info.plist` from this repository
4. Add the TagSuggester Swift package to the ShareExtension target:
   - Select the project in the Project Navigator
   - Select the ShareExtension target
   - Go to "Frameworks and Libraries"
   - Click "+" and add the TagSuggester library

### 6. Configure App Groups

App Groups allow the main app and share extension to share data:

1. Select the project in the Project Navigator
2. Select the main app target
3. Go to "Signing & Capabilities"
4. Click "+ Capability" and add "App Groups"
5. Click "+" under App Groups and create: `group.com.tagsuggester.shared`
   (Replace `com.tagsuggester` with your organization identifier)
6. Repeat steps 2-5 for the ShareExtension target
7. Make sure both targets use the **same** App Group identifier

### 7. Update Bundle Identifiers

1. Main app: `com.yourcompany.TagSuggester`
2. Share extension: `com.yourcompany.TagSuggester.ShareExtension`

(Replace `com.yourcompany` with your organization identifier)

### 8. Update Code References

If you used a different App Group identifier, update these files:

- `App/TagSuggesterApp.swift` line 15
- `ShareExtension/ShareViewController.swift` line 73

Replace `"group.com.tagsuggester.shared"` with your App Group identifier.

## Building and Running

### Build the Project

1. Select the main app scheme in Xcode
2. Choose a simulator or device
3. Press Cmd+B to build

### Run the Main App

1. Press Cmd+R to run
2. The app will launch showing an empty state with instructions

### Test the Share Extension

1. Run the app once to install it
2. Open Safari on the simulator/device
3. Navigate to any webpage
4. Tap the Share button
5. Scroll down and tap "Edit Actions..."
6. Enable "Tag Suggester"
7. Go back and tap "Tag Suggester"
8. The extension will analyze the page and suggest tags

## Troubleshooting

### Share Extension Not Appearing

- Make sure you've enabled it in the Share Sheet settings
- Rebuild and reinstall the app
- Try restarting the device/simulator

### App Group Not Working

- Verify both targets have the same App Group identifier
- Check that App Groups capability is properly configured
- Make sure you're signed in with a valid Apple Developer account

### Build Errors

- Clean build folder (Cmd+Shift+K)
- Delete derived data
- Restart Xcode
- Make sure all package dependencies are resolved

### Network Issues

- The extension needs network access to fetch webpage content
- Test on a device with active internet connection
- Check that you're not blocking network access in Settings

## Project Structure

```
TagSuggester/
├── App/                           # Main iOS application
│   ├── TagSuggesterApp.swift     # App entry point
│   ├── ContentView.swift          # Main UI
│   ├── Info.plist                 # App configuration
│   └── Assets.xcassets/           # App assets
├── ShareExtension/                # Share extension
│   ├── ShareViewController.swift  # Extension UI and logic
│   └── Info.plist                 # Extension configuration
├── Sources/                       # Shared Swift package
│   └── TagSuggester/
│       ├── Models/                # Data models
│       │   ├── Tag.swift
│       │   └── SharedContent.swift
│       └── Services/              # Business logic
│           ├── ContentFetcher.swift
│           └── TagSuggestionService.swift
├── Package.swift                  # SPM configuration
└── README.md                      # Project overview
```

## Next Steps

- Customize the tag categorization algorithm
- Add your own tag suggestion rules
- Customize the UI theme and colors
- Add tests for the tag suggestion logic
- Implement tag management features
- Add search and filtering capabilities

## Support

For issues or questions, please refer to the README.md or open an issue in the repository.
