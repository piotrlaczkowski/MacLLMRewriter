import SwiftUI

struct ContentView: View {
    @StateObject private var viewModel = RewriteViewModel()
    @StateObject private var hotKeyManager = GlobalHotKeyManager()
    @State private var selectedTab: Int = 0
    @State private var inputText: String = ""
    @State private var outputText: String = ""
    @State private var showQuickSettings: Bool = true
    @State private var isCompactMode: Bool = false
    @State private var isHovering: Bool = false
    @State private var animateRewrite: Bool = false

    // Use the same options as the ViewModel for consistency
    private var tones: [String] {
        return viewModel.tones
    }

    private var languages: [String] {
        return Array(viewModel.availableLanguages.keys).sorted()
    }

    var body: some View {
        GeometryReader { geometry in
            ZStack {
                // Modern background with glassmorphism effect
                modernBackground

                VStack(spacing: 0) {
                    // Modern header with quick settings
                    modernHeader(for: geometry.size)

                    // Main content area
                    modernMainContent(for: geometry.size)

                    // Modern footer with status
                    modernFooter
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 16)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .onAppear {
                setupApp()
            }
            .onChange(of: geometry.size) { newSize in
                withAnimation(.easeInOut(duration: 0.3)) {
                    isCompactMode = newSize.width < 800
                }
            }
        }
    }

    // MARK: - Modern UI Components

    private var modernBackground: some View {
        ZStack {
            // Base gradient
            LinearGradient(
                gradient: Gradient(colors: [
                    Color(red: 0.96, green: 0.97, blue: 1.0),
                    Color(red: 0.94, green: 0.96, blue: 1.0)
                ]),
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )

            // Glassmorphism overlay
            Rectangle()
                .fill(.ultraThinMaterial)
                .opacity(0.8)
        }
        .ignoresSafeArea()
    }

    private func modernHeader(for size: CGSize) -> some View {
        VStack(spacing: 16) {
            // App title and connection status
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("SimpleRewriter")
                        .font(.system(size: 24, weight: .bold, design: .rounded))
                        .foregroundStyle(.primary)

                    Text("AI-Powered Text Enhancement")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundStyle(.secondary)
                }

                Spacer()

                modernConnectionStatus
            }

            // Modern quick settings
            if showQuickSettings {
                modernQuickSettings(for: size)
            }
        }
        .padding(.bottom, 20)
    }

    private var modernConnectionStatus: some View {
        HStack(spacing: 8) {
            Circle()
                .fill(viewModel.isConnected ? .green : .red)
                .frame(width: 8, height: 8)
                .scaleEffect(viewModel.isConnected ? 1.0 : 0.8)
                .animation(.easeInOut(duration: 1.0).repeatForever(autoreverses: true), value: viewModel.isConnected)

            Text(viewModel.isConnected ? "Connected" : "Disconnected")
                .font(.system(size: 11, weight: .medium))
                .foregroundStyle(viewModel.isConnected ? .green : .red)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 6)
        .background(.regularMaterial, in: Capsule())
    }

    private func modernQuickSettings(for size: CGSize) -> some View {
        let isCompact = size.width < 800

        return Group {
            if isCompact {
                modernCompactSettings
            } else {
                modernStandardSettings
            }
        }
        .padding(16)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 16))
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(.tertiary, lineWidth: 1)
        )
    }

    private var modernCompactSettings: some View {
        VStack(spacing: 12) {
            HStack {
                Text("Quick Settings")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(.primary)

                Spacer()

                modernSettingsToggle
            }

            HStack(spacing: 8) {
                if !viewModel.availableModels.isEmpty {
                    modernModelPicker(compact: true)
                }
                modernTonePicker(compact: true)
                modernLanguagePicker(compact: true)
            }
        }
    }

    private var modernStandardSettings: some View {
        HStack(spacing: 20) {
            Text("Quick Settings")
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(.primary)

            if !viewModel.availableModels.isEmpty {
                modernModelPicker(compact: false)
            }

            modernTonePicker(compact: false)
            modernLanguagePicker(compact: false)

            Spacer()

            modernSettingsToggle
        }
    }

    private var modernSettingsToggle: some View {
        Button(action: {
            withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                showQuickSettings.toggle()
            }
        }) {
            Image(systemName: showQuickSettings ? "chevron.up" : "chevron.down")
                .font(.system(size: 12, weight: .semibold))
                .foregroundStyle(.secondary)
                .frame(width: 24, height: 24)
                .background(.quaternary, in: Circle())
                .rotationEffect(.degrees(showQuickSettings ? 0 : 180))
        }
        .buttonStyle(.plain)
        .animation(.spring(response: 0.3, dampingFraction: 0.8), value: showQuickSettings)
    }

    // MARK: - Modern Picker Components

    private func modernModelPicker(compact: Bool) -> some View {
        ModernPicker(
            title: "Model",
            selection: Binding(
                get: { viewModel.selectedModel },
                set: { viewModel.selectedModel = $0 }
            ),
            options: viewModel.availableModels,
            icon: "cpu",
            compact: compact
        )
    }

    private func modernTonePicker(compact: Bool) -> some View {
        ModernPicker(
            title: "Tone",
            selection: Binding(
                get: { viewModel.selectedTone },
                set: { viewModel.selectedTone = $0 }
            ),
            options: tones,
            icon: "waveform",
            compact: compact
        )
    }

    private func modernLanguagePicker(compact: Bool) -> some View {
        ModernPicker(
            title: "Language",
            selection: Binding(
                get: { viewModel.selectedLanguage },
                set: { viewModel.selectedLanguage = $0 }
            ),
            options: languages,
            icon: "globe",
            compact: compact
        )
    }

    // MARK: - Modern Main Content

    private func modernMainContent(for size: CGSize) -> some View {
        TabView(selection: $selectedTab) {
            modernRewriteTab(for: size)
                .tabItem {
                    Label("Rewrite", systemImage: "pencil.and.outline")
                }
                .tag(0)

            modernSettingsTab
                .tabItem {
                    Label("Settings", systemImage: "gearshape")
                }
                .tag(1)
        }
        .frame(maxHeight: .infinity)
    }

    private func modernRewriteTab(for size: CGSize) -> some View {
        let isCompact = size.width < 800

        return Group {
            if isCompact {
                modernVerticalLayout
            } else {
                modernHorizontalLayout
            }
        }
        .padding(.top, 20)
    }

    private var modernVerticalLayout: some View {
        ScrollView {
            VStack(spacing: 24) {
                modernInputSection
                modernRewriteButton
                modernOutputSection
            }
        }
    }

    private var modernHorizontalLayout: some View {
        HStack(spacing: 24) {
            VStack(spacing: 20) {
                modernInputSection
                modernRewriteButton
            }

            modernOutputSection
        }
    }

    private var modernInputSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Label("Input Text", systemImage: "square.and.pencil")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(.primary)

                Spacer()

                Text("\(inputText.count) characters")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(.secondary)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(.quaternary, in: Capsule())
            }

            ZStack(alignment: .topLeading) {
                RoundedRectangle(cornerRadius: 12)
                    .fill(.regularMaterial)
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(.tertiary, lineWidth: 1)
                    )

                TextEditor(text: $inputText)
                    .font(.system(size: 14, design: .monospaced))
                    .padding(16)
                    .background(.clear)
                    .scrollContentBackground(.hidden)

                if inputText.isEmpty {
                    Text("Enter your text here to rewrite...")
                        .font(.system(size: 14))
                        .foregroundStyle(.tertiary)
                        .padding(.horizontal, 20)
                        .padding(.vertical, 20)
                        .allowsHitTesting(false)
                }
            }
            .frame(minHeight: 120)
        }
    }

    private var modernRewriteButton: some View {
        Button(action: performRewrite) {
            HStack(spacing: 8) {
                if viewModel.isRewriting {
                    ProgressView()
                        .scaleEffect(0.8)
                        .progressViewStyle(CircularProgressViewStyle(tint: .white))
                } else {
                    Image(systemName: "wand.and.stars")
                        .font(.system(size: 16, weight: .semibold))
                }

                Text(viewModel.isRewriting ? "Rewriting..." : "Rewrite Text")
                    .font(.system(size: 16, weight: .semibold))
            }
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity)
            .frame(height: 48)
            .background(
                Group {
                    if viewModel.isRewriting {
                        LinearGradient(
                            gradient: Gradient(colors: [.orange, .red]),
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    } else {
                        LinearGradient(
                            gradient: Gradient(colors: [.blue, .purple]),
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    }
                },
                in: RoundedRectangle(cornerRadius: 12)
            )
            .scaleEffect(animateRewrite ? 0.95 : 1.0)
            .animation(.easeInOut(duration: 0.1), value: animateRewrite)
        }
        .buttonStyle(.plain)
        .disabled(inputText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || viewModel.isRewriting)
        .onLongPressGesture(minimumDuration: 0) {
            // On press
            withAnimation(.easeInOut(duration: 0.1)) {
                animateRewrite = true
            }
        } onPressingChanged: { pressing in
            if !pressing {
                withAnimation(.easeInOut(duration: 0.1)) {
                    animateRewrite = false
                }
            }
        }
    }

    private var modernOutputSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Label("Rewritten Text", systemImage: "sparkles")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(.primary)

                Spacer()

                if !outputText.isEmpty {
                    HStack(spacing: 8) {
                        modernCopyButton
                        modernClearButton
                    }
                }
            }

            ZStack(alignment: .topLeading) {
                RoundedRectangle(cornerRadius: 12)
                    .fill(.regularMaterial)
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(.tertiary, lineWidth: 1)
                    )

                ScrollView {
                    Text(outputText.isEmpty ? "Rewritten text will appear here..." : outputText)
                        .font(.system(size: 14, design: .monospaced))
                        .foregroundStyle(outputText.isEmpty ? .tertiary : .primary)
                        .frame(maxWidth: .infinity, alignment: .topLeading)
                        .padding(16)
                        .textSelection(.enabled)
                }
            }
            .frame(minHeight: 120)
        }
    }

    private var modernCopyButton: some View {
        Button(action: {
            NSPasteboard.general.clearContents()
            NSPasteboard.general.setString(outputText, forType: .string)
        }) {
            Image(systemName: "doc.on.doc")
                .font(.system(size: 12, weight: .medium))
                .foregroundStyle(.blue)
                .frame(width: 28, height: 28)
                .background(.blue.opacity(0.1), in: Circle())
        }
        .buttonStyle(.plain)
    }

    private var modernClearButton: some View {
        Button(action: {
            withAnimation(.easeInOut(duration: 0.2)) {
                outputText = ""
            }
        }) {
            Image(systemName: "trash")
                .font(.system(size: 12, weight: .medium))
                .foregroundStyle(.red)
                .frame(width: 28, height: 28)
                .background(.red.opacity(0.1), in: Circle())
        }
        .buttonStyle(.plain)
    }

    // MARK: - Modern Settings Tab

    private var modernSettingsTab: some View {
        ScrollView {
            VStack(spacing: 24) {
                modernConnectionSection
                modernModelSection
                modernPreferencesSection
                modernHotkeySection
            }
            .padding(.top, 20)
        }
    }

    private var modernConnectionSection: some View {
        ModernSettingsSection(title: "Connection", icon: "network") {
            VStack(spacing: 16) {
                HStack {
                    Text("Ollama Status")
                        .font(.system(size: 14, weight: .medium))

                    Spacer()

                    modernConnectionStatus
                }

                HStack {
                    Text("Base URL")
                        .font(.system(size: 14, weight: .medium))

                    Spacer()

                    TextField("http://localhost:11434", text: Binding(
                        get: { viewModel.baseURL },
                        set: { viewModel.baseURL = $0 }
                    ))
                    .textFieldStyle(.roundedBorder)
                    .frame(maxWidth: 300)
                }

                ModernButton(
                    title: "Test Connection",
                    icon: "arrow.clockwise",
                    action: {
                        viewModel.checkOllamaConnection()
                        viewModel.fetchOllamaModels()
                    }
                )
            }
        }
    }

    private var modernModelSection: some View {
        ModernSettingsSection(title: "Models", icon: "cpu") {
            VStack(spacing: 16) {
                HStack {
                    Text("Available Models")
                        .font(.system(size: 14, weight: .medium))

                    Spacer()

                    Text("\(viewModel.availableModels.count) models")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundStyle(.secondary)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(.quaternary, in: Capsule())
                }

                if viewModel.availableModels.isEmpty {
                    Text("No models available. Make sure Ollama is running and has models installed.")
                        .font(.system(size: 12))
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                        .padding(.vertical, 8)
                } else {
                    ForEach(viewModel.availableModels, id: \.self) { model in
                        HStack {
                            Image(systemName: "cube")
                                .foregroundStyle(.blue)
                                .frame(width: 16)

                            Text(model)
                                .font(.system(size: 13, design: .monospaced))

                            Spacer()

                            if model == viewModel.selectedModel {
                                Image(systemName: "checkmark.circle.fill")
                                    .foregroundStyle(.green)
                            }
                        }
                        .padding(.vertical, 4)
                    }
                }

                ModernButton(
                    title: "Refresh Models",
                    icon: "arrow.clockwise",
                    action: { viewModel.fetchOllamaModels() }
                )
            }
        }
    }

    private var modernPreferencesSection: some View {
        ModernSettingsSection(title: "Preferences", icon: "slider.horizontal.3") {
            VStack(spacing: 16) {
                HStack {
                    Text("Default Tone")
                        .font(.system(size: 14, weight: .medium))

                    Spacer()

                    Picker("Tone", selection: Binding(
                        get: { viewModel.selectedTone },
                        set: { viewModel.selectedTone = $0 }
                    )) {
                        ForEach(tones, id: \.self) { tone in
                            Text(tone).tag(tone)
                        }
                    }
                    .pickerStyle(.menu)
                    .frame(maxWidth: 200)
                }

                HStack {
                    Text("Default Language")
                        .font(.system(size: 14, weight: .medium))

                    Spacer()

                    Picker("Language", selection: Binding(
                        get: { viewModel.selectedLanguage },
                        set: { viewModel.selectedLanguage = $0 }
                    )) {
                        ForEach(languages, id: \.self) { language in
                            Text(language).tag(language)
                        }
                    }
                    .pickerStyle(.menu)
                    .frame(maxWidth: 200)
                }
            }
        }
    }

    private var modernHotkeySection: some View {
        ModernSettingsSection(title: "Global Hotkey", icon: "command") {
            VStack(spacing: 16) {
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Quick Rewrite")
                            .font(.system(size: 14, weight: .medium))
                        Text("Rewrite selected text anywhere on your Mac")
                            .font(.system(size: 12))
                            .foregroundStyle(.secondary)
                    }

                    Spacer()

                    HStack(spacing: 4) {
                        ModernKeyButton("⌘")
                        Text("+")
                            .foregroundStyle(.secondary)
                        ModernKeyButton("⇧")
                        Text("+")
                            .foregroundStyle(.secondary)
                        ModernKeyButton("R")
                    }
                }

                Text("Select any text and press Cmd+Shift+R to rewrite it instantly.")
                    .font(.system(size: 12))
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.leading)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
    }

    private var modernFooter: some View {
        HStack {
            Text("SimpleRewriter v1.0")
                .font(.system(size: 11, weight: .medium))
                .foregroundStyle(.tertiary)

            Spacer()

            if viewModel.isRewriting {
                HStack(spacing: 6) {
                    ProgressView()
                        .scaleEffect(0.6)
                        .progressViewStyle(CircularProgressViewStyle(tint: .blue))

                    Text("Processing...")
                        .font(.system(size: 11, weight: .medium))
                        .foregroundStyle(.blue)
                }
            }
        }
        .padding(.top, 16)
    }

    // MARK: - Helper Functions

    private func setupApp() {
        viewModel.checkOllamaConnection()
        viewModel.fetchOllamaModels()
        hotKeyManager.setViewModel(viewModel)
    }

    private func performRewrite() {
        guard !inputText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return }

        Task {
            let result = await viewModel.rewriteText(inputText)
            await MainActor.run {
                outputText = result
            }
        }
    }
}

// MARK: - Supporting Components

struct ModernPicker: View {
    let title: String
    @Binding var selection: String
    let options: [String]
    let icon: String
    let compact: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: compact ? 4 : 6) {
            if !compact {
                Label(title, systemImage: icon)
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(.secondary)
            }

            Menu {
                ForEach(options, id: \.self) { option in
                    Button(option) {
                        selection = option
                    }
                }
            } label: {
                HStack(spacing: 8) {
                    if compact {
                        Image(systemName: icon)
                            .font(.system(size: 12, weight: .medium))
                            .foregroundStyle(.blue)
                            .frame(width: 16)
                    }

                    Text(compact ? (selection.count > 8 ? String(selection.prefix(8)) + "..." : selection) : selection)
                        .font(.system(size: compact ? 11 : 13, weight: .medium))
                        .foregroundStyle(.primary)

                    Image(systemName: "chevron.down")
                        .font(.system(size: 8, weight: .semibold))
                        .foregroundStyle(.secondary)
                }
                .padding(.horizontal, compact ? 8 : 12)
                .padding(.vertical, compact ? 6 : 8)
                .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 8))
                .overlay(
                    RoundedRectangle(cornerRadius: 8)
                        .stroke(.tertiary, lineWidth: 1)
                )
            }
            .buttonStyle(.plain)
        }
    }
}

struct ModernSettingsSection<Content: View>: View {
    let title: String
    let icon: String
    @ViewBuilder let content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack(spacing: 8) {
                Image(systemName: icon)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(.blue)
                    .frame(width: 20)

                Text(title)
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundStyle(.primary)
            }

            content
        }
        .padding(20)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 16))
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(.tertiary, lineWidth: 1)
        )
    }
}

struct ModernButton: View {
    let title: String
    let icon: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                Image(systemName: icon)
                    .font(.system(size: 14, weight: .semibold))

                Text(title)
                    .font(.system(size: 14, weight: .semibold))
            }
            .foregroundStyle(.blue)
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
            .background(.blue.opacity(0.1), in: RoundedRectangle(cornerRadius: 8))
        }
        .buttonStyle(.plain)
    }
}

struct ModernKeyButton: View {
    let key: String

    var body: some View {
        Text(key)
            .font(.system(size: 12, weight: .bold, design: .monospaced))
            .foregroundStyle(.primary)
            .frame(width: 24, height: 24)
            .background(.quaternary, in: RoundedRectangle(cornerRadius: 4))
            .overlay(
                RoundedRectangle(cornerRadius: 4)
                    .stroke(.tertiary, lineWidth: 1)
            )
    }
}
