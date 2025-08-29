

<p align="center">
	<img src="imgs/screen1.png" alt="Simple Rewriter Screenshot 1" width="600"/>
	<br/>
	<img src="imgs/screen2.png" alt="Simple Rewriter Screenshot 2" width="600"/>
</p>

# Simple Rewriter - macOS Menu Bar App


A native macOS menu bar application for rewriting and translating text using Ollama, with global keyboard shortcuts for seamless integration across all applications.

## Features

- 🎨 **Modern, Beautiful Interface**: Clean, intuitive design with organized sections and visual cues
- 📱 **Menu Bar Integration**: Lives in your menu bar for easy access with quick language toggles
- ⌨️ **Global Keyboard Shortcut**: Press <kbd>⌘⇧R</kbd> to rewrite selected text instantly in any application
- 🌍 **Multi-Language Support**: 10+ languages with flag icons for easy identification
- ✨ **Smart Defaults**: English → French with "Friendly Professional" tone out of the box
- 🎯 **Multiple Writing Styles**: From casual to academic, with expanded tone options
- 🔄 **Quick Language Switching**: One-click language direction changes from menu bar
- 🤖 **Ollama Integration**: Uses local Ollama API for privacy and speed
- 🔄 **Seamless Text Replacement**: Automatically replaces selected text with enhanced version
- 💾 **Persistent Settings**: Remembers all your preferences
- 📱 **Collapsible Advanced Settings**: Clean interface that hides complexity when not needed
- 🔔 **Visual Feedback**: Notifications and progress indicators for better user experience

## Requirements

- macOS 13.0 or later
- Xcode 15.0 or later (for building)
- [Ollama](https://ollama.ai) installed and running locally

## Setup Instructions

### 1. Install Ollama

```bash
# Install Ollama
curl -fsSL https://ollama.ai/install.sh | sh

# Pull the default model (or your preferred model)
ollama pull qwen2.5:latest
```

### 2. Build the App

#### Option A: Using Xcode (Recommended)
1. Open `SimpleRewriter.xcodeproj` in Xcode
2. Select **SimpleRewriter** scheme
3. Build and run the project (<kbd>⌘R</kbd>)

#### Option B: Using Command Line
```bash
# Build the project
xcodebuild -project SimpleRewriter.xcodeproj -scheme SimpleRewriter -configuration Release build

# The app will be built to:
# build/Release/SimpleRewriter.app
```

### 3. Grant Permissions

When you first run the app, you'll need to grant accessibility permissions:

1. The app will prompt you to open System Settings
2. Go to **System Settings** > **Privacy & Security** > **Accessibility**
3. Click the lock icon and enter your password
4. Add **Simple Rewriter** to the list and enable it

## How to Use

### ⚡ Quick Start
1. **Launch the app** – it appears in your menu bar with a text cursor icon
2. **Select any text** in any application (Gmail, Slack, Word, etc.)
3. **Press <kbd>⌘⇧R</kbd>** to rewrite the selected text instantly
4. **Text is automatically replaced** with the enhanced version

### 🎛️ Menu Bar Options
**Right-click the menu bar icon** for quick access to:
- **Rewrite Selected Text** (<kbd>⌘⇧R</kbd>) – Instant rewrite with current settings
- **English → French** – Quick language toggle and rewrite
- **French → English** – Reverse language toggle and rewrite
- **Open Settings...** (<kbd>⌘,</kbd>) – Full configuration interface

### ⚙️ Configuration Interface
**Click the menu bar icon** or press <kbd>⌘,</kbd> to open the modern settings window:

#### 🌍 Languages Section
- **From**: Source language (auto-detect or specific language)
- **To**: Target language with flag icons for easy identification
- **Quick visual language switching** with arrow indicator

#### ✍️ Writing Style Section
- **Tone**: Choose from 8 options including "Friendly Professional" (default)
- **Style**: Business-casual, executive, academic, casual, creative, or technical
- **Task**: Segmented picker for rewrite type (translate, proofread, shorten, etc.)

#### 🔧 Advanced Settings (Collapsible)
- **AI Model**: Specify which Ollama model to use
- **Server URL**: Configure Ollama server location
- **Clean interface**: Advanced options hidden by default

#### 📋 Usage Instructions
- Built-in help section with numbered steps
- Keyboard shortcut reminder
- Automatic settings persistence note

## Project Structure

```
SimpleRewriter/
├── SimpleRewriterApp.swift      # Main app entry point
├── ContentView.swift            # Settings UI
├── MenuBarManager.swift         # Menu bar integration
├── GlobalHotKeyManager.swift    # Global keyboard shortcuts
├── RewriteViewModel.swift       # Business logic and text processing
├── OllamaService.swift          # Ollama API integration
├── Info.plist                   # App configuration
├── SimpleRewriter.entitlements  # Security permissions
└── Assets.xcassets/             # App icons and assets
```

## Key Components

### GlobalHotKeyManager
- Registers <kbd>⌘⇧R</kbd> as a global hotkey
- Handles accessibility permissions
- Triggers text rewriting when hotkey is pressed

### RewriteViewModel
- Manages app state and user preferences
- Handles text selection and replacement
- Coordinates with OllamaService for rewriting

### OllamaService
- Communicates with local Ollama API
- Formats prompts for different rewriting tasks
- Handles error cases and network issues

### MenuBarManager
- Creates and manages the menu bar icon
- Provides access to settings window
- Handles app lifecycle

## Troubleshooting

### App doesn't respond to keyboard shortcut
- Check that accessibility permissions are granted
- Restart the app after granting permissions

### "No text selected" error
- Make sure text is actually selected before pressing <kbd>⌘⇧R</kbd>
- Some applications may not support text selection detection

### Connection errors to Ollama
- Ensure Ollama is running: `ollama serve`
- Check that the model is available: `ollama list`
- Verify the base URL in settings

### Build errors
- Ensure you have Xcode 15.0 or later
- Try cleaning the build folder: Product > Clean Build Folder
- Run `xcodebuild -runFirstLaunch` if you see plugin errors

## Development

To modify or extend the app:

1. Clone the repository
2. Open `SimpleRewriter.xcodeproj` in Xcode
3. Make your changes
4. Build and test

### Adding New Languages
Edit the `languages` array in `RewriteViewModel.swift`

### Adding New Tones/Styles
Edit the `tones` and `styles` arrays in `RewriteViewModel.swift`

### Customizing Hotkeys
Modify the key codes in `GlobalHotKeyManager.swift`

## Privacy & Security

- All text processing happens locally via Ollama
- No data is sent to external servers
- The app requires accessibility permissions to read/write text
- Text is temporarily copied to clipboard during processing

## License

This project is open source. Feel free to modify and distribute.

## Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Submit a pull request

## Support

For issues or questions:
1. Check the troubleshooting section above
2. Ensure Ollama is properly installed and running
3. Verify accessibility permissions are granted

---

+## 📸 Screenshots
+
+<p align="center">
+  <img src="imgs/screen1.png" alt="Simple Rewriter Screenshot 1" width="600"/>
+  <br/>
+  <img src="imgs/screen2.png" alt="Simple Rewriter Screenshot 2" width="600"/>
+</p>

---

## 🚀 GitHub Actions: CI/CD Workflows

This repository uses GitHub Actions for automated testing, building, and releasing the app.

### Testing Workflow

Runs on every push and pull request to ensure code quality:

```yaml
name: Test
on: [push, pull_request]
jobs:
	test:
		runs-on: macos-latest
		steps:
			- uses: actions/checkout@v4
			- name: Set up Xcode
				uses: maxim-lobanov/setup-xcode@v1
				with:
					xcode-version: '15.0'
			- name: Run tests
				run: xcodebuild test -project SimpleRewriter.xcodeproj -scheme SimpleRewriter -destination 'platform=macOS'
```

### Build & Release Workflow

Builds the app and creates a release on GitHub when a new tag is pushed:

```yaml
name: Build & Release
on:
	push:
		tags:
			- 'v*.*.*'
jobs:
	build:
		runs-on: macos-latest
		steps:
			- uses: actions/checkout@v4
			- name: Set up Xcode
				uses: maxim-lobanov/setup-xcode@v1
				with:
					xcode-version: '15.0'
			- name: Build app
				run: xcodebuild -project SimpleRewriter.xcodeproj -scheme SimpleRewriter -configuration Release build
			- name: Archive app
				run: |
					mkdir -p dist
					cp -R build/Release/SimpleRewriter.app dist/
			- name: Upload artifact
				uses: actions/upload-artifact@v4
				with:
					name: SimpleRewriter.app
					path: dist/SimpleRewriter.app
	release:
		needs: build
		runs-on: ubuntu-latest
		steps:
			- uses: actions/download-artifact@v4
				with:
					name: SimpleRewriter.app
					path: dist/
			- name: Create GitHub Release
				uses: softprops/action-gh-release@v2
				with:
					files: dist/SimpleRewriter.app/**
```

---

## 📬 Contact & Links

- [Ollama Documentation](https://ollama.ai)
- [GitHub Issues](../../issues)

---
