import SwiftUI

@main
struct SimpleRewriterApp: App {
    @StateObject private var menuBarManager = MenuBarManager()

    var body: some Scene {
        WindowGroup("Simple Rewriter") {
            ContentView()
                .frame(minWidth: 800, minHeight: 700)
        }
        .windowResizability(.contentSize)
        .handlesExternalEvents(matching: Set(arrayLiteral: "main"))
        .commands {
            CommandGroup(replacing: .newItem) {
                Button("Open Simple Rewriter") {
                    openMainWindow()
                }
                .keyboardShortcut("o", modifiers: [.command, .shift])
            }
        }

        MenuBarExtra("Simple Rewriter", systemImage: "pencil.circle") {
            VStack(spacing: 8) {
                // Main window toggle
                Button("✨ Open Rewriter") {
                    openMainWindow()
                }
                .keyboardShortcut("o", modifiers: [.command, .shift])

                Divider()

                // Quick rewrite actions with new shortcuts
                Button("🔄 Quick Rewrite") {
                    // This will be handled by global hotkey
                }
                .keyboardShortcut("r", modifiers: [.command, .shift])

                Button("🇺🇸→🇫🇷 English to French") {
                    Task {
                        await menuBarManager.quickRewriteEnglishToFrench()
                    }
                }
                .keyboardShortcut("f", modifiers: [.command, .shift])

                Button("🇫🇷→🇺🇸 French to English") {
                    Task {
                        await menuBarManager.quickRewriteFrenchToEnglish()
                    }
                }
                .keyboardShortcut("e", modifiers: [.command, .shift])

                Divider()

                // Settings and quit
                Button("⚙️ Settings") {
                    openMainWindow()
                    // Focus on settings tab
                }
                .keyboardShortcut(",")

                Button("❌ Quit") {
                    NSApplication.shared.terminate(nil)
                }
                .keyboardShortcut("q")
            }
            .padding(8)
        }
        .menuBarExtraStyle(.window)
    }
    
    private func openMainWindow() {
        NSApp.activate(ignoringOtherApps: true)
        
        // If window exists, bring it to front
        if let window = NSApp.windows.first(where: { $0.title == "Simple Rewriter" }) {
            window.makeKeyAndOrderFront(nil)
    
    private func openMainWindow() {
        NSApp.activate(ignoringOtherApps: true)
        
        // If window exists, bring it to front
        if let window = NSApp.windows.first(where: { $0.title == "Simple Rewriter" }) {
            window.makeKeyAndOrderFront(nil)
            window.center()
        } else {
            // Create new window if none exists
            if let url = URL(string: "simplewriter://main") {
                NSWorkspace.shared.open(url)
            }
        }
    }
}
