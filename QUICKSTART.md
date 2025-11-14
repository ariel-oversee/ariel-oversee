# Quick Start Guide

Get the Tag Suggester app running in under 10 minutes!

## Prerequisites Check

Before starting, ensure you have:
- ✅ macOS 13.0+
- ✅ Xcode 15.0+
- ✅ Apple Developer account (free or paid)

## Step 1: Open in Xcode (2 minutes)

Since this project doesn't include an `.xcodeproj` file, you'll need to create one:

### Option A: Create Project from Template

1. Open Xcode
2. File → New → Project
3. Choose **iOS** → **App**
4. Fill in:
   - Product Name: `TagSuggester`
   - Team: Your team
   - Organization Identifier: `com.yourname` (change this!)
   - Interface: **SwiftUI**
   - Language: **Swift**
5. Save in a **temporary location** (not this repo yet)

### Option B: Let Xcode Auto-Generate

1. Open Xcode
2. File → Open
3. Select this repository's folder
4. Xcode will offer to create a project - click **Create**

## Step 2: Add Source Files (3 minutes)

### Replace App Files

1. Delete the auto-generated `ContentView.swift` and app file
2. Drag these files from Finder to Xcode's **Project Navigator**:
   - `App/TagSuggesterApp.swift`
   - `App/ContentView.swift`
   - `App/Info.plist`
3. Replace the `Assets.xcassets` folder

### Add Swift Package

1. File → Add Packages...
2. Click **Add Local**
3. Select this repository's `Package.swift`
4. Add the **TagSuggester** library to your target

## Step 3: Add Share Extension (2 minutes)

1. File → New → Target
2. Choose **iOS** → **Share Extension**
3. Name it: `ShareExtension`
4. Language: **Swift**
5. Click **Finish** → **Activate**

6. Delete the auto-generated `ShareViewController.swift`
7. Add `ShareExtension/ShareViewController.swift` from this repo
8. Replace `Info.plist` with `ShareExtension/Info.plist` from this repo

9. Link the package to Share Extension:
   - Select project → ShareExtension target
   - **Frameworks and Libraries** → **+**
   - Add **TagSuggester** library

## Step 4: Configure App Groups (1 minute)

### Main App Target:
1. Select project → **TagSuggester** target
2. **Signing & Capabilities** tab
3. **+ Capability** → **App Groups**
4. **+** → Create: `group.com.yourname.tagsuggester.shared`
   (Replace `yourname` with your identifier!)

### Share Extension Target:
1. Select **ShareExtension** target
2. Repeat steps 2-4 above
3. **Use the exact same group identifier!**

## Step 5: Update Code (1 minute)

If you used a custom App Group identifier (not `group.com.tagsuggester.shared`):

**Update these 2 locations:**

1. `App/TagSuggesterApp.swift` line 15:
   ```swift
   if let groupDefaults = UserDefaults(suiteName: "YOUR_GROUP_ID_HERE") {
   ```

2. `ShareExtension/ShareViewController.swift` line 73:
   ```swift
   if let groupDefaults = UserDefaults(suiteName: "YOUR_GROUP_ID_HERE") {
   ```

Replace with your actual App Group identifier.

## Step 6: Build & Run! (1 minute)

1. Select the **TagSuggester** scheme
2. Choose **iPhone simulator** (or device)
3. Press **⌘R** to run

You should see the app with setup instructions!

## Step 7: Test Share Extension

1. Keep the app running
2. Open **Safari** on the same simulator
3. Navigate to any website (e.g., https://github.com)
4. Tap the **Share** button
5. Scroll and tap **Edit Actions...**
6. Enable **Tag Suggester** ✅
7. Go back, tap **Tag Suggester**
8. Watch the magic happen! ✨

## Troubleshooting

### "Tag Suggester" doesn't appear in Share Sheet
- Run the main app at least once
- Try toggling it off/on in Edit Actions
- Restart the simulator

### "No such module 'TagSuggester'"
- Make sure you added the package to **both targets**
- Clean build folder (⌘⇧K)
- Restart Xcode

### App Group error
- Verify both targets use the **same** group identifier
- Check you're signed in with Apple ID in Xcode
- Try a different group name

### Build fails
- Clean build folder (⌘⇧K)
- Delete derived data
- Restart Xcode
- Check you're using Xcode 15.0+

## Next Steps

Once everything works:

1. ⭐ **Customize Categories**: Edit `TagCategory` in `Sources/TagSuggester/Models/Tag.swift`
2. 🎨 **Update UI**: Modify views in `App/ContentView.swift`
3. 🧠 **Improve Algorithm**: Enhance `TagSuggestionService.swift`
4. 🧪 **Add Tests**: Check `Tests/TagSuggesterTests/`

## Common Use Cases

### Adding a New Tag Category

1. Open `Sources/TagSuggester/Models/Tag.swift`
2. Add to `TagCategory` enum:
   ```swift
   case music
   ```
3. Add display name:
   ```swift
   case .music: return "🎵"
   ```
4. Update categorization in `TagSuggestionService.swift`

### Changing Confidence Thresholds

Edit `ShareExtension/ShareViewController.swift` line 285:
```swift
selectedTags = tags.filter { $0.confidence >= 0.8 }  // Change 0.8 to your threshold
```

### Adding Custom Domain Rules

Edit `TagSuggestionService.swift` in `extractTopicsFromURL()`:
```swift
if host.contains("yoursite") {
    topics.append("custom-tag")
}
```

## Getting Help

- 📖 See [SETUP.md](SETUP.md) for detailed setup
- 🏗️ See [ARCHITECTURE.md](ARCHITECTURE.md) for technical details
- 📋 Check [README.md](README.md) for project overview

## Success! 🎉

Your share extension is now ready to suggest tags for any URL you share!

Try sharing:
- GitHub repos
- News articles
- Blog posts
- Stack Overflow questions
- YouTube videos

The algorithm will analyze the content and suggest relevant tags automatically.
