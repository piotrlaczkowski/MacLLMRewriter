import SwiftUI
import AppKit

class MenuBarManager: NSObject, ObservableObject {
    private var statusItem: NSStatusItem?
    private var viewModel: RewriteViewModel?
    private var globalHotKeyManager: GlobalHotKeyManager?

    override init() {
        super.init()
        setupMenuBar()
        setupGlobalHotKey()
    }

    func setViewModel(_ viewModel: RewriteViewModel) {
        self.viewModel = viewModel
        self.globalHotKeyManager?.setViewModel(viewModel)
    }

    func quickRewriteEnglishToFrench() async {
        guard let viewModel = viewModel else { return }
        viewModel.targetLanguage = "French"
        await viewModel.rewriteSelectedText()
    }

    func quickRewriteFrenchToEnglish() async {
        guard let viewModel = viewModel else { return }
        viewModel.targetLanguage = "English"
        await viewModel.rewriteSelectedText()
    }

    private func setupMenuBar() {
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)

        if let button = statusItem?.button {
            button.image = NSImage(systemSymbolName: "text.cursor", accessibilityDescription: "Simple Rewriter")
            button.action = #selector(menuBarButtonClicked)
            button.target = self
        }

        let menu = NSMenu()

        // Open main window
        let openItem = NSMenuItem(title: "Open Rewriter", action: #selector(openSettings), keyEquivalent: "o")
        menu.addItem(openItem)

        menu.addItem(NSMenuItem.separator())

        // Quick language toggles
        let englishToFrench = NSMenuItem(title: "🇺🇸→🇫🇷 English to French", action: #selector(setEnglishToFrench), keyEquivalent: "f")
        menu.addItem(englishToFrench)

        let frenchToEnglish = NSMenuItem(title: "🇫🇷→🇺🇸 French to English", action: #selector(setFrenchToEnglish), keyEquivalent: "e")
        menu.addItem(frenchToEnglish)

        menu.addItem(NSMenuItem.separator())

        // Quick rewrite option
        let rewriteItem = NSMenuItem(title: "Rewrite Selected Text (⌘⇧R)", action: #selector(quickRewrite), keyEquivalent: "r")
        rewriteItem.keyEquivalentModifierMask = [.command, .shift]
        menu.addItem(rewriteItem)

        menu.addItem(NSMenuItem.separator())
        menu.addItem(NSMenuItem(title: "Quit Simple Rewriter", action: #selector(quit), keyEquivalent: "q"))

        statusItem?.menu = menu
    }

    private func setupGlobalHotKey() {
        globalHotKeyManager = GlobalHotKeyManager()
    }

    @objc private func menuBarButtonClicked() {
        openSettings()
    }

    @objc private func quickRewrite() {
        Task {
            await viewModel?.rewriteSelectedText()
        }
    }

    @objc private func setEnglishToFrench() {
        viewModel?.sourceLanguage = "English"
        viewModel?.targetLanguage = "French"
        Task {
            await viewModel?.rewriteSelectedText()
        }
    }

    @objc private func setFrenchToEnglish() {
        viewModel?.sourceLanguage = "French"
        viewModel?.targetLanguage = "English"
        Task {
            await viewModel?.rewriteSelectedText()
        }
    }

    @objc private func openSettings() {
        NSApp.activate(ignoringOtherApps: true)

        // Try to find existing window
        if let window = NSApp.windows.first(where: { $0.title == "Simple Rewriter" }) {
            window.makeKeyAndOrderFront(nil)
        } else {
            // Create new window by opening a URL (this will trigger the WindowGroup)
            if let url = URL(string: "simplerewriter://main") {
                NSWorkspace.shared.open(url)
            } else {
                // Fallback: just activate the app, which should open the main window
                NSApp.unhide(nil)

                // If still no windows, the WindowGroup should create one automatically
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                    if let window = NSApp.windows.first {
                        window.makeKeyAndOrderFront(nil)
                    }
                }
            }
        }
    }

    @objc private func quit() {
        NSApplication.shared.terminate(nil)
    }
}
