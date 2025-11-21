# ExpensiveNotes

A practice iOS note-taking app with markdown support and RevenueCat integration for in-app purchases.

## Features

- **Markdown Support**: Create notes with full markdown syntax including:
  - Headings (H1, H2, H3)
  - Bold and italic text
  - Bullet and numbered lists
  - Interactive checkboxes
  - Clickable links
  - Code blocks and inline code
  - Blockquotes

- **Live Preview**: Toggle between edit and preview modes with the eye/pencil button

- **Search**: Search across note titles and content

- **Adaptive Layout**: Two-panel NavigationSplitView that adapts to iPhone and iPad

- **Freemium Model**:
  - Create 2 notes for free
  - Paywall appears on 3rd note
  - RevenueCat integration for subscription/purchase management
  - PRO badge for subscribed users

## Technologies Used

- **SwiftUI**: Modern declarative UI framework
- **SwiftData**: Local persistence (no account required)
- **RevenueCat**: Subscription and in-app purchase management

## Setup

### 1. Configure RevenueCat API Key

Create a `Config.swift` file in the `ExpensiveNotes` directory:

```bash
cp ExpensiveNotes/Config.swift.example ExpensiveNotes/Config.swift
```

Then edit `Config.swift` and add your RevenueCat API key:

```swift
enum Config {
    static let revenueCatAPIKey = "your_revenuecat_api_key_here"
}
```

**Note**: `Config.swift` is gitignored to keep your API key secure.

### 2. Build and Run

```bash
xcodebuild -scheme ExpensiveNotes -destination 'platform=iOS Simulator,name=iPhone 16 Pro' build
```

Or simply run the project in Xcode (Cmd+R).

## Project Structure

```
ExpensiveNotes/
├── Note.swift                  # Data model
├── NoteListView.swift          # List of notes with search
├── NoteEditorView.swift        # Markdown editor with preview
├── PaywallView.swift           # Subscription purchase screen
├── SubscriptionManager.swift   # RevenueCat integration
├── ContentView.swift           # Root navigation view
├── ExpensiveNotesApp.swift     # App entry point
└── Config.swift                # API keys (gitignored)
```

## Design

- **Color Theme**: Gold (#FFD700) throughout the app
- **Logo**: Custom SVG logo in assets
- **Typography**: System fonts with markdown-appropriate styling

## Notes

- This is a practice project for learning iOS development and RevenueCat integration
- Notes are stored locally on-device only (no cloud sync)
- Subscription status is checked on app launch, when app becomes active, and every 5 minutes
