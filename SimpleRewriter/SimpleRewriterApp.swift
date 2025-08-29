import SwiftUI

@main
struct SimpleRewriterApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) var appDelegate

    var body: some Scene {
        WindowGroup("Simple Rewriter") {
            ContentView()
                .frame(minWidth: 800, minHeight: 700)
                .onAppear {
                    // Register this window with the app delegate
                    appDelegate.registerMainWindow()
                }
        }
        .windowResizability(.contentSize)
        .handlesExternalEvents(matching: Set(arrayLiteral: "*"))

        MenuBarExtra("Simple Rewriter", systemImage: "pencil.circle") {
            VStack(spacing: 8) {
                Button("✨ Open Rewriter") {
                    appDelegate.openMainWindow()
                }
                .keyboardShortcut("o", modifiers: [.command, .shift])

                Divider()

                Button("❌ Quit") {
                    NSApplication.shared.terminate(nil)
                }
                .keyboardShortcut("q")
            }
            .padding(8)
        }
        .menuBarExtraStyle(.window)
    }
}

class AppDelegate: NSObject, NSApplicationDelegate {
    private var isMainWindowRegistered = false

    func applicationDidFinishLaunching(_ notification: Notification) {
        // Keep the app running when all windows are closed
        NSApp.setActivationPolicy(.regular)
    }

    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool {
        // Don't quit the app when the last window is closed - keep menu bar running
        return false
    }

    func registerMainWindow() {
        isMainWindowRegistered = true
    }

    func openMainWindow() {
        NSApp.activate(ignoringOtherApps: true)

        // First, try to find an existing visible window
        for window in NSApp.windows {
            if window.title == "Simple Rewriter" && window.isVisible && !window.isMiniaturized {
                window.makeKeyAndOrderFront(nil)
                window.center()
                return
            }
        }

        // Check for minimized windows
        for window in NSApp.windows {
            if window.title == "Simple Rewriter" && window.isMiniaturized {
                window.deminiaturize(nil)
                window.makeKeyAndOrderFront(nil)
                window.center()
                return
            }
        }

        // If no window exists or all are closed, create a new one
        // Use NSApplication's ability to create new documents
        DispatchQueue.main.async {
            // Method 1: Try using menu action
            if let menu = NSApp.mainMenu {
                self.findAndExecuteNewAction(in: menu)
            } else {
                // Method 2: Use AppleScript as fallback
                self.createNewWindowWithAppleScript()
            }
        }
    }

    private func findAndExecuteNewAction(in menu: NSMenu) {
        for item in menu.items {
            // Look for "New" menu item in File menu
            if item.title.lowercased().contains("file") || item.title.lowercased().contains("new") {
                if let submenu = item.submenu {
                    for subItem in submenu.items {
                        if subItem.title.lowercased().contains("new") && subItem.action != nil {
                            NSApp.sendAction(subItem.action!, to: subItem.target, from: subItem)
                            return
                        }
                    }
                }
            }

            // Also check submenus recursively
            if let submenu = item.submenu {
                findAndExecuteNewAction(in: submenu)
            }
        }

        // If menu method didn't work, fall back to AppleScript
        createNewWindowWithAppleScript()
    }

    private func createNewWindowWithAppleScript() {
        let script = """
        tell application "System Events"
            tell process "SimpleRewriter"
                set frontmost to true
                keystroke "n" using command down
            end tell
        end tell
        """

        let appleScript = NSAppleScript(source: script)
        var errorDict: NSDictionary?
        appleScript?.executeAndReturnError(&errorDict)

        if errorDict != nil {
            // Final fallback: manually trigger window creation
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                self.createWindowManually()
            }
        }
    }

    private func createWindowManually() {
        // Create a new window programmatically by posting a notification
        // that the SwiftUI WindowGroup can respond to
        NotificationCenter.default.post(
            name: NSNotification.Name("CreateNewWindow"),
            object: nil
        )

        // Alternative: Use URL scheme to trigger window creation
        if let url = URL(string: "simplerewriter://newwindow") {
            NSWorkspace.shared.open(url)
        }
    }

    // Handle external events for window creation
    func application(_ application: NSApplication, open urls: [URL]) {
        for url in urls {
            if url.scheme == "simplerewriter" && url.host == "newwindow" {
                // This will trigger the WindowGroup to create a new window
                DispatchQueue.main.async {
                    // Force window creation by activating the app
                    NSApp.activate(ignoringOtherApps: true)
                }
            }
        }
    }
}
