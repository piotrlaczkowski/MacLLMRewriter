import AppKit
import Carbon
import UserNotifications

class GlobalHotKeyManager: ObservableObject {
    private var eventMonitor: Any?
    private var viewModel: RewriteViewModel?

    // Store permission states to avoid repeated prompts
    @Published var hasAccessibilityPermission = false
    @Published var hasNotificationPermission = false
    private let permissionsCheckedKey = "GlobalHotKeyManager_PermissionsChecked"
    private let accessibilityPermissionKey = "GlobalHotKeyManager_AccessibilityPermission"

    init() {
        checkStoredPermissions()
        setupGlobalHotKey()
        requestNotificationPermissions()
    }

    func setViewModel(_ viewModel: RewriteViewModel) {
        self.viewModel = viewModel
    }

    private func checkStoredPermissions() {
        // Check if we've already verified permissions
        let permissionsChecked = UserDefaults.standard.bool(forKey: permissionsCheckedKey)

        if permissionsChecked {
            // Just silently check current accessibility status without prompting
            hasAccessibilityPermission = AXIsProcessTrustedWithOptions(nil)
        } else {
            // First time - check and potentially prompt
            requestAccessibilityPermissions()
        }
    }

    private func setupGlobalHotKey() {
        // Only set up if we have permission
        guard hasAccessibilityPermission else { return }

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
        UNUserNotificationCenter.current().getNotificationSettings { [weak self] settings in
            DispatchQueue.main.async {
                self?.hasNotificationPermission = settings.authorizationStatus == .authorized

                if settings.authorizationStatus == .notDetermined {
                    UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound]) { granted, error in
                        DispatchQueue.main.async {
                            self?.hasNotificationPermission = granted
                        }
                        if let error = error {
                            print("Notification permission error: \(error)")
                        }
                    }
                }
            }
        }
    }

    private func requestAccessibilityPermissions() {
        let currentlyTrusted = AXIsProcessTrustedWithOptions(nil)
        hasAccessibilityPermission = currentlyTrusted

        if !currentlyTrusted {
            // Only prompt if we haven't checked before
            let permissionsChecked = UserDefaults.standard.bool(forKey: permissionsCheckedKey)

            if !permissionsChecked {
                DispatchQueue.main.async { [weak self] in
                    let alert = NSAlert()
                    alert.messageText = "Accessibility Permission Required"
                    alert.informativeText = "Simple Rewriter needs accessibility permission to read and replace selected text globally. This permission is only requested once."
                    alert.alertStyle = .informational
                    alert.addButton(withTitle: "Grant Permission")
                    alert.addButton(withTitle: "Skip for Now")

                    let response = alert.runModal()

                    // Mark that we've shown the prompt
                    UserDefaults.standard.set(true, forKey: self?.permissionsCheckedKey ?? "")

                    if response == .alertFirstButtonReturn {
                        // Open accessibility settings with prompt
                        let options = [kAXTrustedCheckOptionPrompt.takeUnretainedValue(): true]
                        let accessibilityEnabled = AXIsProcessTrustedWithOptions(options as CFDictionary)
                        self?.hasAccessibilityPermission = accessibilityEnabled

                        if accessibilityEnabled {
                            self?.setupGlobalHotKey()
                        }
                    }
                }
            }
        } else {
            // We have permission, set up hotkeys
            setupGlobalHotKey()
            UserDefaults.standard.set(true, forKey: permissionsCheckedKey)
        }
    }

    // Method to manually check permissions (for settings)
    func recheckPermissions() {
        let wasAccessibilityEnabled = hasAccessibilityPermission
        hasAccessibilityPermission = AXIsProcessTrustedWithOptions(nil)

        // If accessibility was just enabled, set up hotkeys
        if !wasAccessibilityEnabled && hasAccessibilityPermission {
            setupGlobalHotKey()
        }

        UNUserNotificationCenter.current().getNotificationSettings { [weak self] settings in
            DispatchQueue.main.async {
                self?.hasNotificationPermission = settings.authorizationStatus == .authorized
            }
        }
    }

    deinit {
        if let eventMonitor = eventMonitor {
            NSEvent.removeMonitor(eventMonitor)
        }
    }
}
