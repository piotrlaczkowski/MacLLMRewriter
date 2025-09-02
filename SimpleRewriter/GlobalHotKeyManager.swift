import AppKit
import Carbon
import UserNotifications

class GlobalHotKeyManager: ObservableObject {
    private var eventMonitor: Any?
    private var viewModel: RewriteViewModel?

    // Timer for periodic permission checks
    private var permissionCheckTimer: Timer?

    // Store permission states to avoid repeated prompts
    @Published var hasAccessibilityPermission = false
    @Published var hasNotificationPermission = false
    private let permissionsCheckedKey = "GlobalHotKeyManager_PermissionsChecked"
    private let accessibilityPermissionKey = "GlobalHotKeyManager_AccessibilityPermission"

    init() {
        checkStoredPermissions()
        setupGlobalHotKey()
        requestNotificationPermissions()

        // Monitor app activation to refresh permissions
        NotificationCenter.default.addObserver(
            forName: NSApplication.didBecomeActiveNotification,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            self?.refreshPermissionStatus()
        }

        // Set up periodic permission checking (every 3 seconds)
        permissionCheckTimer = Timer.scheduledTimer(withTimeInterval: 3.0, repeats: true) { [weak self] _ in
            self?.refreshPermissionStatus()
        }
    }

    func setViewModel(_ viewModel: RewriteViewModel) {
        self.viewModel = viewModel
    }

    private func checkStoredPermissions() {
        // Always check current accessibility status using improved method
        hasAccessibilityPermission = checkAccessibilityPermission()

        // Check if we've already verified permissions
        let permissionsChecked = UserDefaults.standard.bool(forKey: permissionsCheckedKey)

        if !hasAccessibilityPermission && !permissionsChecked {
            // First time and no permission - show prompt
            requestAccessibilityPermissions()
        } else if hasAccessibilityPermission {
            // We have permission, set up hotkeys and mark as checked
            setupGlobalHotKey()
            UserDefaults.standard.set(true, forKey: permissionsCheckedKey)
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

    // Method to refresh permission status (called when app becomes active)
    private func refreshPermissionStatus() {
        let previousAccessibility = hasAccessibilityPermission

        // Use a more reliable method to check accessibility permission
        hasAccessibilityPermission = checkAccessibilityPermission()

        // If accessibility was just enabled, set up hotkeys
        if !previousAccessibility && hasAccessibilityPermission {
            setupGlobalHotKey()
        }

        // Check notification permissions
        UNUserNotificationCenter.current().getNotificationSettings { [weak self] settings in
            DispatchQueue.main.async {
                self?.hasNotificationPermission = settings.authorizationStatus == .authorized
            }
        }
    }

    // More reliable accessibility permission check
    private func checkAccessibilityPermission() -> Bool {
        // First try the standard check
        let standardCheck = AXIsProcessTrustedWithOptions(nil)

        // If the standard check says we have permission, verify by trying to get running applications
        if standardCheck {
            // Try to access running applications as a secondary check
            let workspace = NSWorkspace.shared
            let runningApps = workspace.runningApplications
            return !runningApps.isEmpty
        }

        return false
    }

    // Method to manually check permissions (for settings)
    func recheckPermissions() {
        refreshPermissionStatus()
    }

    deinit {
        // Clean up timer
        permissionCheckTimer?.invalidate()
        permissionCheckTimer = nil

        // Clean up event monitor
        if let eventMonitor = eventMonitor {
            NSEvent.removeMonitor(eventMonitor)
        }

        // Clean up notification observer
        NotificationCenter.default.removeObserver(self)
    }
}
