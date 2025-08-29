import SwiftUI

@main
struct SimpleRewriterApp: App {
    var body: some Scene {
        WindowGroup("Simple Rewriter") {
            ContentView()
                .frame(minWidth: 800, minHeight: 700)
        }
        .windowResizability(.contentSize)

        MenuBarExtra("Simple Rewriter", systemImage: "pencil.circle") {
            VStack(spacing: 8) {
                Button("✨ Open Rewriter") {
                    openMainWindow()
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

    private func openMainWindow() {
        NSApp.activate(ignoringOtherApps: true)

        if let window = NSApp.windows.first(where: { $0.title == "Simple Rewriter" }) {
            window.makeKeyAndOrderFront(nil)
            window.center()
        }
    }
}
