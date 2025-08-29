import AppKit
import Carbon

class GlobalHotKeyManager: ObservableObject {
    private var eventMonitor: Any?
    private var viewModel: RewriteViewModel?

    init() {
        setupGlobalHotKey()
    }

    func setViewModel(_ viewModel: RewriteViewModel) {
        self.viewModel = viewModel
    }

    private func setupGlobalHotKey() {
        // Request accessibility permissions
        requestAccessibilityPermissions()

        // Monitor for global key events
        eventMonitor = NSEvent.addGlobalMonitorForEvents(matching: .keyDown) { [weak self] event in
            // Check for Cmd+Shift+R
            if event.modifierFlags.contains([.command, .shift]) && event.keyCode == 15 { // R key
                self?.handleHotKey()
            }
        }
    }

    private func handleHotKey() {
        DispatchQueue.main.async { [weak self] in
            self?.showQuickRewritePopup()
        }
    }

    private func showQuickRewritePopup() {
        // Show a nice notification that the rewrite is starting
        let notification = NSUserNotification()
        notification.title = "Simple Rewriter"
        notification.informativeText = "Rewriting selected text..."
        notification.soundName = NSUserNotificationDefaultSoundName

        NSUserNotificationCenter.default.deliver(notification)

        // Trigger the actual rewrite
        Task {
            await viewModel?.rewriteSelectedText()
        }
    }

    private func requestAccessibilityPermissions() {
        let options = [kAXTrustedCheckOptionPrompt.takeUnretainedValue(): true]
        let accessibilityEnabled = AXIsProcessTrustedWithOptions(options as CFDictionary)

        if !accessibilityEnabled {
            DispatchQueue.main.async {
                let alert = NSAlert()
                alert.messageText = "Accessibility Permission Required"
                alert.informativeText = "Simple Rewriter needs accessibility permission to read and replace selected text. Please grant permission in System Preferences > Security & Privacy > Accessibility."
                alert.alertStyle = .warning
                alert.addButton(withTitle: "Open System Preferences")
                alert.addButton(withTitle: "Cancel")

                if alert.runModal() == .alertFirstButtonReturn {
                    NSWorkspace.shared.open(URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility")!)
                }
            }
        }
    }

    deinit {
        if let eventMonitor = eventMonitor {
            NSEvent.removeMonitor(eventMonitor)
        }
    }
}
