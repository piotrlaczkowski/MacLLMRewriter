import AppKit
import Carbon
import UserNotifications

class GlobalHotKeyManager: ObservableObject {
    private var eventMonitor: Any?
    private var viewModel: RewriteViewModel?

    init() {
        setupGlobalHotKey()
        requestNotificationPermissions()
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
        // Show a modern notification
        let content = UNMutableNotificationContent()
        content.title = "Simple Rewriter"
        content.body = "Rewriting selected text..."
        content.sound = UNNotificationSound.default

        let request = UNNotificationRequest(identifier: "rewrite-start", content: content, trigger: nil)
        UNUserNotificationCenter.current().add(request)

        // Trigger the actual rewrite
        Task {
            await viewModel?.rewriteSelectedText()
        }
    }

    private func requestNotificationPermissions() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound]) { granted, error in
            if let error = error {
                print("Notification permission error: \(error)")
            }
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
