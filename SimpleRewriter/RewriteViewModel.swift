import SwiftUI
import AppKit
import Combine

class RewriteViewModel: ObservableObject {
    @Published var targetLanguage = "French"
    @Published var sourceLanguage = "English"
    @Published var tone = "friendly professional"
    @Published var style = "business-casual"
    @Published var task = "rewrite_and_translate"
    @Published var model = "qwen2.5:latest"
    @Published var baseUrl = "http://127.0.0.1:11434"
    @Published var isLoading = false
    @Published var streamingOutput = ""
    @Published var isStreaming = false

    // Custom prompt settings
    @Published var useCustomPrompt = false
    @Published var customPrompt = ""
    @Published var customTone = ""
    @Published var customStyle = ""

    // Compatibility properties for ContentView
    @Published var writingStyle = "friendly professional"
    @Published var selectedModel = "qwen2.5:latest"
    @Published var isConnected = false

    var availableLanguages: [String: String] {
        return [
            "English": "🇺🇸",
            "French": "🇫🇷",
            "German": "🇩🇪",
            "Spanish": "🇪🇸",
            "Italian": "🇮🇹",
            "Polish": "🇵🇱",
            "Portuguese": "🇵🇹",
            "Dutch": "🇳🇱",
            "Swedish": "🇸🇪",
            "Norwegian": "🇳🇴"
        ]
    }

    var availableStyles: [String] {
        return ["friendly professional", "neutral", "friendly", "formal", "concise", "persuasive", "casual", "academic"]
    }

    @Published var availableModels: [String] = []

    private let ollamaService = OllamaService()

    let languages = ["French", "English", "Polish", "German", "Spanish", "Italian", "Portuguese", "Dutch", "Swedish", "Norwegian"]
    let tones = ["friendly professional", "neutral", "friendly", "formal", "concise", "persuasive", "casual", "academic"]
    let styles = ["business-casual", "executive", "academic", "casual", "creative", "technical"]
    let tasks = [
        "rewrite_and_translate": "Rewrite & Translate",
        "proofread": "Proofread Only",
        "translate_adapt": "Translate & Adapt",
        "shorten": "Make Shorter",
        "elaborate": "Make Longer",
        "simplify": "Simplify Language"
    ]

    init() {
        loadSettings()
        writingStyle = tone
        selectedModel = model

        // Set up property observers
        $writingStyle.sink { [weak self] newValue in
            self?.tone = newValue
        }.store(in: &cancellables)

        $selectedModel.sink { [weak self] newValue in
            self?.model = newValue
        }.store(in: &cancellables)

        fetchOllamaModels()
    }

    func fetchOllamaModels() {
        guard let url = URL(string: "\(baseUrl)/api/tags") else { return }
        let task = URLSession.shared.dataTask(with: url) { [weak self] data, response, error in
            guard let data = data, error == nil else { return }
            do {
                if let json = try JSONSerialization.jsonObject(with: data) as? [String: Any],
                   let models = json["models"] as? [[String: Any]] {
                    let names = models.compactMap { $0["name"] as? String }
                    DispatchQueue.main.async {
                        self?.availableModels = names
                        if let first = names.first, self?.selectedModel == "" || !(self?.availableModels.contains(self?.selectedModel ?? "") ?? false) {
                            self?.selectedModel = first
                        }
                    }
                }
            } catch {}
        }
        task.resume()
    }

    private var cancellables = Set<AnyCancellable>()

    func rewriteTextStream(_ inputText: String, onComplete: @escaping (String) -> Void) {
        Task { @MainActor in
            isStreaming = true
            isLoading = true
            streamingOutput = ""

            do {
                if useCustomPrompt && !customPrompt.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                    // Use custom prompt with streaming
                    try await ollamaService.rewriteTextWithCustomPromptStream(
                        text: inputText,
                        customPrompt: customPrompt,
                        model: selectedModel,
                        baseUrl: baseUrl
                    ) { [weak self] updatedText in
                        self?.streamingOutput = updatedText
                    }
                } else {
                    // Use standard prompt with streaming
                    try await ollamaService.rewriteTextStream(
                        text: inputText,
                        sourceLanguage: sourceLanguage,
                        targetLanguage: targetLanguage,
                        tone: useCustomPrompt && !customTone.isEmpty ? customTone : writingStyle,
                        style: useCustomPrompt && !customStyle.isEmpty ? customStyle : style,
                        task: task,
                        model: selectedModel,
                        baseUrl: baseUrl
                    ) { [weak self] updatedText in
                        self?.streamingOutput = updatedText
                    }
                }

                onComplete(streamingOutput)
            } catch {
                streamingOutput = "Error: \(error.localizedDescription)"
                onComplete(streamingOutput)
            }

            isStreaming = false
            isLoading = false
        }
    }

    func rewriteText(_ inputText: String) async -> String {
        do {
            if useCustomPrompt && !customPrompt.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                // Use custom prompt
                let result = try await ollamaService.rewriteTextWithCustomPrompt(
                    text: inputText,
                    customPrompt: customPrompt,
                    model: selectedModel,
                    baseUrl: baseUrl
                )
                return result
            } else {
                // Use standard prompt with settings
                let result = try await ollamaService.rewriteText(
                    text: inputText,
                    sourceLanguage: sourceLanguage,
                    targetLanguage: targetLanguage,
                    tone: useCustomPrompt && !customTone.isEmpty ? customTone : writingStyle,
                    style: useCustomPrompt && !customStyle.isEmpty ? customStyle : style,
                    task: task,
                    model: selectedModel,
                    baseUrl: baseUrl
                )
                return result
            }
        } catch {
            return "Error: \(error.localizedDescription)"
        }
    }

    func checkOllamaConnection() {
        Task { @MainActor in
            do {
                // Simple test to check if Ollama is accessible
                let url = URL(string: "\(baseUrl)/api/tags")!
                let (_, response) = try await URLSession.shared.data(from: url)

                if let httpResponse = response as? HTTPURLResponse,
                   httpResponse.statusCode == 200 {
                    isConnected = true
                } else {
                    isConnected = false
                }
            } catch {
                isConnected = false
            }
        }
    }

    func rewriteSelectedText() async {
        await MainActor.run {
            // Get selected text from the frontmost application
            guard let selectedText = getSelectedText(), !selectedText.isEmpty else {
                showAlert(title: "No Text Selected", message: "Please select some text first.")
                return
            }

            isLoading = true
        }

        do {
            let selectedText = getSelectedText() ?? ""
            let rewrittenText = try await ollamaService.rewriteText(
                text: selectedText,
                sourceLanguage: sourceLanguage,
                targetLanguage: targetLanguage,
                tone: tone,
                style: style,
                task: task,
                model: model,
                baseUrl: baseUrl
            )

            await MainActor.run {
                // Replace the selected text with the rewritten text
                replaceSelectedText(with: rewrittenText)
                saveSettings()
                isLoading = false
            }
        } catch {
            await MainActor.run {
                showAlert(title: "Rewrite Error", message: error.localizedDescription)
                isLoading = false
            }
        }
    }

    private func getSelectedText() -> String? {
        // Copy selected text to clipboard and read it
        let originalClipboard = NSPasteboard.general.string(forType: .string)

        // Send Cmd+C to copy selected text
        let source = CGEventSource(stateID: .hidSystemState)
        let cmdDown = CGEvent(keyboardEventSource: source, virtualKey: 0x37, keyDown: true) // Cmd key
        let cDown = CGEvent(keyboardEventSource: source, virtualKey: 0x08, keyDown: true) // C key
        let cUp = CGEvent(keyboardEventSource: source, virtualKey: 0x08, keyDown: false) // C key
        let cmdUp = CGEvent(keyboardEventSource: source, virtualKey: 0x37, keyDown: false) // Cmd key

        cmdDown?.flags = .maskCommand
        cDown?.flags = .maskCommand
        cUp?.flags = .maskCommand

        cmdDown?.post(tap: .cghidEventTap)
        cDown?.post(tap: .cghidEventTap)
        cUp?.post(tap: .cghidEventTap)
        cmdUp?.post(tap: .cghidEventTap)

        // Wait a bit for the copy operation to complete
        usleep(100000) // 100ms

        let selectedText = NSPasteboard.general.string(forType: .string)

        // Restore original clipboard if we didn't get new text
        if selectedText == originalClipboard {
            return nil
        }

        return selectedText
    }

    private func replaceSelectedText(with text: String) {
        // Put the rewritten text in clipboard
        NSPasteboard.general.clearContents()
        NSPasteboard.general.setString(text, forType: .string)

        // Send Cmd+V to paste the rewritten text
        let source = CGEventSource(stateID: .hidSystemState)
        let cmdDown = CGEvent(keyboardEventSource: source, virtualKey: 0x37, keyDown: true) // Cmd key
        let vDown = CGEvent(keyboardEventSource: source, virtualKey: 0x09, keyDown: true) // V key
        let vUp = CGEvent(keyboardEventSource: source, virtualKey: 0x09, keyDown: false) // V key
        let cmdUp = CGEvent(keyboardEventSource: source, virtualKey: 0x37, keyDown: false) // Cmd key

        cmdDown?.flags = .maskCommand
        vDown?.flags = .maskCommand
        vUp?.flags = .maskCommand

        cmdDown?.post(tap: .cghidEventTap)
        vDown?.post(tap: .cghidEventTap)
        vUp?.post(tap: .cghidEventTap)
        cmdUp?.post(tap: .cghidEventTap)
    }

    private func showAlert(title: String, message: String) {
        let alert = NSAlert()
        alert.messageText = title
        alert.informativeText = message
        alert.alertStyle = .warning
        alert.addButton(withTitle: "OK")
        alert.runModal()
    }

    private func saveSettings() {
        UserDefaults.standard.set(targetLanguage, forKey: "targetLanguage")
        UserDefaults.standard.set(sourceLanguage, forKey: "sourceLanguage")
        UserDefaults.standard.set(tone, forKey: "tone")
        UserDefaults.standard.set(style, forKey: "style")
        UserDefaults.standard.set(task, forKey: "task")
        UserDefaults.standard.set(model, forKey: "model")
        UserDefaults.standard.set(baseUrl, forKey: "baseUrl")

        // Keep compatibility properties in sync
        tone = writingStyle
        model = selectedModel
    }

    private func loadSettings() {
        targetLanguage = UserDefaults.standard.string(forKey: "targetLanguage") ?? "French"
        sourceLanguage = UserDefaults.standard.string(forKey: "sourceLanguage") ?? "English"
        tone = UserDefaults.standard.string(forKey: "tone") ?? "friendly professional"
        style = UserDefaults.standard.string(forKey: "style") ?? "business-casual"
        task = UserDefaults.standard.string(forKey: "task") ?? "rewrite_and_translate"
        model = UserDefaults.standard.string(forKey: "model") ?? "qwen2.5:latest"
        baseUrl = UserDefaults.standard.string(forKey: "baseUrl") ?? "http://127.0.0.1:11434"

        // Keep compatibility properties in sync
        writingStyle = tone
        selectedModel = model
    }
}
