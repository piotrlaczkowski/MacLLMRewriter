import SwiftUI

@main
struct SimpleRewriterApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) var appDelegate
    @State private var isMenuBarVisible = true

    var body: some Scene {
        WindowGroup("Simple Rewriter") {
            ContentView()
                .frame(minWidth: 800, minHeight: 700)
                .onAppear {
                    appDelegate.registerMainWindow()
                }
        }
        .windowResizability(.contentSize)
        .handlesExternalEvents(matching: Set(arrayLiteral: "*"))
        .commands {
            CommandGroup(replacing: .newItem) {
                Button("New Window") {
                    appDelegate.openMainWindow()
                }
                .keyboardShortcut("n", modifiers: [.command])
            }
        }

        MenuBarExtra("SimpleRewriter", systemImage: "pencil.circle") {
            MenuBarContentView(appDelegate: appDelegate)
        }
        .menuBarExtraStyle(.window)
    }
}

struct MenuBarContentView: View {
    let appDelegate: AppDelegate
    @State private var isConnected = false

    var body: some View {
        VStack(spacing: 12) {
            // Header
            HStack {
                Image(systemName: "pencil.circle.fill")
                    .foregroundColor(.blue)
                    .font(.title2)

                VStack(alignment: .leading, spacing: 2) {
                    Text("SimpleRewriter")
                        .font(.headline)
                        .fontWeight(.semibold)

                    HStack(spacing: 4) {
                        Circle()
                            .fill(isConnected ? .green : .red)
                            .frame(width: 6, height: 6)

                        Text(isConnected ? "Connected" : "Disconnected")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }

                Spacer()
            }
            .padding(.horizontal, 12)
            .padding(.top, 8)

            Divider()

            // Actions
            VStack(spacing: 8) {
                Button(action: {
                    appDelegate.openMainWindow()
                }) {
                    HStack {
                        Image(systemName: "app.badge")
                            .foregroundColor(.blue)
                            .frame(width: 16)

                        Text("Open Rewriter")
                            .font(.system(size: 13, weight: .medium))

                        Spacer()

                        Text("⌘⇧O")
                            .font(.system(size: 11, design: .monospaced))
                            .foregroundColor(.secondary)
                    }
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(Color.blue.opacity(0.1))
                    .cornerRadius(6)
                }
                .buttonStyle(.plain)
                .keyboardShortcut("o", modifiers: [.command, .shift])

                Button(action: {
                    // Quick rewrite action for global hotkey
                    appDelegate.performQuickRewrite()
                }) {
                    HStack {
                        Image(systemName: "wand.and.stars")
                            .foregroundColor(.purple)
                            .frame(width: 16)

                        Text("Quick Rewrite")
                            .font(.system(size: 13, weight: .medium))

                        Spacer()

                        Text("⌘⇧R")
                            .font(.system(size: 11, design: .monospaced))
                            .foregroundColor(.secondary)
                    }
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(Color.purple.opacity(0.1))
                    .cornerRadius(6)
                }
                .buttonStyle(.plain)

                Button(action: {
                    appDelegate.openPreferences()
                }) {
                    HStack {
                        Image(systemName: "gearshape")
                            .foregroundColor(.gray)
                            .frame(width: 16)

                        Text("Preferences")
                            .font(.system(size: 13, weight: .medium))

                        Spacer()

                        Text("⌘,")
                            .font(.system(size: 11, design: .monospaced))
                            .foregroundColor(.secondary)
                    }
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(Color.gray.opacity(0.1))
                    .cornerRadius(6)
                }
                .buttonStyle(.plain)
                .keyboardShortcut(",", modifiers: [.command])
            }
            .padding(.horizontal, 8)

            Divider()

            // Footer
            HStack {
                Spacer()

                Button("Quit SimpleRewriter") {
                    NSApplication.shared.terminate(nil)
                }
                .font(.system(size: 12))
                .foregroundColor(.red)
                .keyboardShortcut("q", modifiers: [.command])

                Spacer()
            }
            .padding(.horizontal, 12)
            .padding(.bottom, 8)
        }
        .frame(width: 250)
        .background(.regularMaterial)
        .onAppear {
            checkConnectionStatus()
        }
    }

    private func checkConnectionStatus() {
        // Check Ollama connection status
        Task {
            let url = URL(string: "http://localhost:11434/api/tags")!
            do {
                let (_, response) = try await URLSession.shared.data(from: url)
                await MainActor.run {
                    isConnected = (response as? HTTPURLResponse)?.statusCode == 200
                }
            } catch {
                await MainActor.run {
                    isConnected = false
                }
            }
        }
    }
}

class AppDelegate: NSObject, NSApplicationDelegate {
    private var isMainWindowRegistered = false
    private var mainWindow: NSWindow?

    func applicationDidFinishLaunching(_ notification: Notification) {
        // Set as accessory app (menu bar only) since LSUIElement is true
        NSApp.setActivationPolicy(.accessory)

        // Hide dock icon completely
        NSApp.setActivationPolicy(.accessory)

        // Setup global hotkeys
        setupGlobalHotkeys()
    }

    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool {
        // Don't quit the app when the last window is closed - keep menu bar running
        return false
    }

    func registerMainWindow() {
        isMainWindowRegistered = true

        // Find and store reference to main window
        DispatchQueue.main.async {
            for window in NSApp.windows {
                if window.title == "Simple Rewriter" {
                    self.mainWindow = window
                    break
                }
            }
        }
    }

    func openMainWindow() {
        NSApp.setActivationPolicy(.regular)
        NSApp.activate(ignoringOtherApps: true)

        // First, try to find an existing window
        if let existingWindow = mainWindow, !existingWindow.isZoomed {
            existingWindow.makeKeyAndOrderFront(nil)
            existingWindow.center()
            return
        }

        // Look for any existing window with our title
        for window in NSApp.windows {
            if window.title == "Simple Rewriter" {
                if window.isMiniaturized {
                    window.deminiaturize(nil)
                }
                window.makeKeyAndOrderFront(nil)
                window.center()
                self.mainWindow = window
                return
            }
        }

        // If no window exists, trigger creation of a new one
        createNewWindow()
    }

    private func createNewWindow() {
        // Post notification that ContentView can listen to
        NotificationCenter.default.post(
            name: NSNotification.Name("CreateNewWindow"),
            object: nil
        )

        // Alternative approach: Use URL scheme
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
            if let url = URL(string: "simplerewriter://newwindow") {
                NSWorkspace.shared.open(url)
            }
        }
    }

    func performQuickRewrite() {
        // This will be implemented to work with the GlobalHotKeyManager
        // For now, just open the main window
        openMainWindow()
    }

    func openPreferences() {
        // Open main window and switch to preferences tab
        openMainWindow()

        // Post notification to switch to preferences tab
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
            NotificationCenter.default.post(
                name: NSNotification.Name("SwitchToPreferences"),
                object: nil
            )
        }
    }

    private func setupGlobalHotkeys() {
        // This will integrate with the existing GlobalHotKeyManager
        // For now, register basic system events
    }

    // Handle external events for window creation
    func application(_ application: NSApplication, open urls: [URL]) {
        for url in urls {
            if url.scheme == "simplerewriter" && url.host == "newwindow" {
                DispatchQueue.main.async {
                    self.openMainWindow()
                }
            }
        }
    }

    // Handle window events
    func applicationDidHide(_ notification: Notification) {
        // Switch back to accessory mode when hidden
        NSApp.setActivationPolicy(.accessory)
    }

    func applicationWillBecomeActive(_ notification: Notification) {
        // Make sure we're in regular mode when becoming active
        if mainWindow?.isVisible == true {
            NSApp.setActivationPolicy(.regular)
        }
    }
}
