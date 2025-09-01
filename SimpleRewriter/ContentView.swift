import SwiftUI

struct ContentView: View {
    @StateObject private var viewModel = RewriteViewModel()
    @State private var selectedTab: Int = 0
    @State private var inputText: String = ""
    @State private var outputText: String = ""
    @State private var selectedTone: String = "Formal"
    @State private var selectedLanguage: String = "English"
    @State private var showQuickSettings: Bool = true

    private let tones = ["Formal", "Casual", "Professional", "Friendly", "Concise"]
    private let languages = ["English", "Spanish", "French", "German", "Italian"]

    var body: some View {
        VStack(spacing: 0) {
            // Quick Settings Bar
            if showQuickSettings {
                quickSettingsBar
            }

            // Main Content
            mainContentView
        }
        .background(
            LinearGradient(
                gradient: Gradient(colors: [Color.blue.opacity(0.1), Color.purple.opacity(0.1)]),
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        )
        .onAppear {
            viewModel.checkOllamaConnection()
            viewModel.fetchOllamaModels()
        }
    }

    private var quickSettingsBar: some View {
        HStack(spacing: 12) {
            // Connection Status
            HStack(spacing: 6) {
                Circle()
                    .fill(viewModel.isConnected ? Color.green : Color.red)
                    .frame(width: 8, height: 8)
                Text(viewModel.isConnected ? "Connected" : "Disconnected")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }

            Spacer()

            // Quick Model Selection
            if !viewModel.availableModels.isEmpty {
                Menu {
                    ForEach(viewModel.availableModels, id: \.self) { model in
                        Button(model) {
                            viewModel.selectedModel = model
                        }
                    }
                } label: {
                    HStack {
                        Text("Model: \(viewModel.selectedModel)")
                            .font(.caption)
                        Image(systemName: "chevron.down")
                            .font(.caption2)
                    }
                    .foregroundColor(.blue)
                }
            }

            Spacer()

            // Quick Tone & Language
            Menu {
                ForEach(tones, id: \.self) { tone in
                    Button(tone) {
                        selectedTone = tone
                    }
                }
            } label: {
                HStack {
                    Text("Tone: \(selectedTone)")
                        .font(.caption)
                    Image(systemName: "chevron.down")
                        .font(.caption2)
                }
                .foregroundColor(.blue)
            }

            Menu {
                ForEach(languages, id: \.self) { language in
                    Button(language) {
                        selectedLanguage = language
                    }
                }
            } label: {
                HStack {
                    Text("Lang: \(selectedLanguage)")
                        .font(.caption)
                    Image(systemName: "chevron.down")
                        .font(.caption2)
                }
                .foregroundColor(.blue)
            }

            // Toggle Settings Visibility
            Button(action: {
                withAnimation {
                    showQuickSettings.toggle()
                }
            }) {
                Image(systemName: "gear")
                    .font(.caption)
                    .foregroundColor(.blue)
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 8)
        .background(Color(NSColor.controlBackgroundColor))
        .overlay(
            Rectangle()
                .stroke(Color.gray.opacity(0.3), lineWidth: 1)
        )
    }

    private var mainContentView: some View {
        TabView(selection: $selectedTab) {
            // Rewrite Tab
            VStack(spacing: 16) {
                // Input Section
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Text("Input Text")
                            .font(.headline)
                        Spacer()
                        Button("Paste") {
                            inputText = NSPasteboard.general.string(forType: .string) ?? ""
                        }
                        .buttonStyle(.bordered)
                    }

                    TextEditor(text: $inputText)
                        .frame(minHeight: 120)
                        .overlay(
                            RoundedRectangle(cornerRadius: 8)
                                .stroke(Color.gray.opacity(0.3), lineWidth: 1)
                        )
                        .background(Color(NSColor.textBackgroundColor))
                        .cornerRadius(8)
                }

                // Rewrite Button
                Button(action: {
                    Task {
                        await performRewrite()
                    }
                }) {
                    HStack {
                        if viewModel.isLoading {
                            ProgressView()
                                .scaleEffect(0.8)
                        } else {
                            Image(systemName: "arrow.triangle.2.circlepath")
                        }
                        Text(viewModel.isLoading ? "Rewriting..." : "Rewrite Text")
                    }
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.blue)
                    .foregroundColor(.white)
                    .cornerRadius(8)
                }
                .disabled(inputText.isEmpty || viewModel.isLoading || !viewModel.isConnected)

                // Output Section
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Text("Rewritten Text")
                            .font(.headline)
                        Spacer()
                        if !outputText.isEmpty {
                            Button("Copy") {
                                NSPasteboard.general.clearContents()
                                NSPasteboard.general.setString(outputText, forType: .string)
                            }
                            .buttonStyle(.bordered)
                        }
                    }

                    ScrollView {
                        Text(outputText.isEmpty ? "Rewritten text will appear here..." : outputText)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding()
                            .background(Color(NSColor.textBackgroundColor))
                            .cornerRadius(8)
                            .overlay(
                                RoundedRectangle(cornerRadius: 8)
                                    .stroke(Color.gray.opacity(0.3), lineWidth: 1)
                            )
                    }
                    .frame(minHeight: 120)
                }

                Spacer()
            }
            .padding()
            .tabItem {
                Label("Rewrite", systemImage: "pencil.circle")
            }
            .tag(0)

            // Settings Tab
            VStack(alignment: .leading, spacing: 20) {
                Text("Settings")
                    .font(.largeTitle)
                    .fontWeight(.bold)

                // Ollama Configuration
                GroupBox("Ollama Configuration") {
                    VStack(alignment: .leading, spacing: 12) {
                        HStack {
                            Text("Server URL:")
                            TextField("http://localhost:11434", text: $viewModel.baseUrl)
                                .textFieldStyle(.roundedBorder)
                        }

                        HStack {
                            Text("Model:")
                            if viewModel.availableModels.isEmpty {
                                Text("No models available")
                                    .foregroundColor(.secondary)
                            } else {
                                Picker("Model", selection: $viewModel.selectedModel) {
                                    ForEach(viewModel.availableModels, id: \.self) { model in
                                        Text(model).tag(model)
                                    }
                                }
                                .pickerStyle(.menu)
                            }
                            Spacer()
                        }

                        HStack {
                            Button("Test Connection") {
                                viewModel.checkOllamaConnection()
                                viewModel.fetchOllamaModels()
                            }
                            .buttonStyle(.bordered)

                            Button("Refresh Models") {
                                viewModel.fetchOllamaModels()
                            }
                            .buttonStyle(.bordered)

                            Spacer()

                            // Connection Status
                            HStack {
                                Circle()
                                    .fill(viewModel.isConnected ? Color.green : Color.red)
                                    .frame(width: 12, height: 12)
                                Text(viewModel.isConnected ? "Connected" : "Disconnected")
                                    .font(.caption)
                            }
                        }
                    }
                    .padding()
                }

                // Rewrite Preferences
                GroupBox("Rewrite Preferences") {
                    VStack(alignment: .leading, spacing: 12) {
                        HStack {
                            Text("Default Tone:")
                            Picker("Tone", selection: $selectedTone) {
                                ForEach(tones, id: \.self) { tone in
                                    Text(tone).tag(tone)
                                }
                            }
                            .pickerStyle(.menu)
                            Spacer()
                        }

                        HStack {
                            Text("Default Language:")
                            Picker("Language", selection: $selectedLanguage) {
                                ForEach(languages, id: \.self) { language in
                                    Text(language).tag(language)
                                }
                            }
                            .pickerStyle(.menu)
                            Spacer()
                        }
                    }
                    .padding()
                }

                // Global Shortcuts
                GroupBox("Global Shortcuts") {
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Text("Quick Rewrite:")
                            Text("⌘⇧R")
                                .font(.system(.body, design: .monospaced))
                                .padding(.horizontal, 8)
                                .padding(.vertical, 4)
                                .background(Color.gray.opacity(0.2))
                                .cornerRadius(4)
                            Spacer()
                        }
                        Text("Select text in any app and press ⌘⇧R to rewrite")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                    .padding()
                }

                Spacer()
            }
            .padding()
            .tabItem {
                Label("Settings", systemImage: "gear")
            }
            .tag(1)
        }
    }

    private func performRewrite() async {
        guard !inputText.isEmpty else { return }

        let prompt = createPrompt(text: inputText, tone: selectedTone, language: selectedLanguage)

        do {
            let result = await viewModel.rewriteText(prompt)
            await MainActor.run {
                outputText = result
            }
        } catch {
            await MainActor.run {
                outputText = "Error: \(error.localizedDescription)"
            }
        }
    }

    private func createPrompt(text: String, tone: String, language: String) -> String {
        return "Please rewrite the following text with a \(tone.lowercased()) tone in \(language). Keep the meaning intact but improve clarity and flow:\n\n\(text)"
    }
}

#Preview {
    ContentView()
}
