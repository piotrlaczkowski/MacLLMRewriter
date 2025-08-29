import SwiftUI

struct ContentView: View {
    @StateObject private var viewModel = RewriteViewModel()
    @State private var inputText = ""
    @State private var outputText = ""
    @State private var isProcessing = false
    @State private var showSettings = false
    @State private var selectedTab = 0
    @State private var isHoveringRewrite = false
    @State private var showSuccess = false
    @State private var animateGradient = false

    var body: some View {
        ZStack {
            // Animated background gradient
            LinearGradient(
                colors: [
                    Color(.systemBlue).opacity(0.05),
                    Color(.systemPurple).opacity(0.03),
                    Color(.systemTeal).opacity(0.02)
                ],
                startPoint: animateGradient ? .topLeading : .bottomTrailing,
                endPoint: animateGradient ? .bottomTrailing : .topLeading
            )
            .ignoresSafeArea()
            .animation(.easeInOut(duration: 8).repeatForever(autoreverses: true), value: animateGradient)

            VStack(spacing: 0) {
                // Modern Header with glass effect
                headerView

                // Tab Selection with modern style
                tabSelectionView

                // Main Content with smooth transitions
                mainContentView

                // Settings Panel with slide animation
                if showSettings {
                    settingsView
                        .transition(.asymmetric(
                            insertion: .move(edge: .bottom).combined(with: .opacity),
                            removal: .move(edge: .bottom).combined(with: .opacity)
                        ))
                }
        }
        .animation(.spring(response: 0.6, dampingFraction: 0.8), value: showSettings)
        .animation(.spring(response: 0.5, dampingFraction: 0.7), value: selectedTab)
        .onReceive(NotificationCenter.default.publisher(for: NSNotification.Name("CreateNewWindow"))) { _ in
            // Handle window creation notification from menu bar
            NSApp.activate(ignoringOtherApps: true)

            // Reset the view state for new window
            inputText = ""
            outputText = ""
            isProcessing = false
            showSettings = false
            selectedTab = 0
            showSuccess = false
        }            // Success overlay
            if showSuccess {
                successOverlay
                    .transition(.scale.combined(with: .opacity))
                    .zIndex(1000)
            }
        }
        .onAppear {
            animateGradient = true
            viewModel.checkOllamaConnection()
        }
        // Add invisible buttons for keyboard shortcuts
        .background(
            Group {
                Button("") {
                    Task {
                        await performRewrite()
                    }
                }
                .keyboardShortcut(.return, modifiers: .command)
                .hidden()

                Button("") {
                    withAnimation(.spring(response: 0.4, dampingFraction: 0.6)) {
                        showSettings.toggle()
                    }
                }
                .keyboardShortcut(",", modifiers: .command)
                .hidden()

                Button("") {
                    if showSettings {
                        withAnimation(.spring(response: 0.4, dampingFraction: 0.6)) {
                            showSettings = false
                        }
                    }
                }
                .keyboardShortcut(.escape, modifiers: [])
                .hidden()
            }
        )
    }

    // MARK: - Header View
    private var headerView: some View {
        HStack(spacing: 16) {
            // App icon with glow effect
            ZStack {
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [.blue, .purple],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 50, height: 50)
                    .blur(radius: 8)
                    .opacity(0.3)

                Image(systemName: "pencil.circle.fill")
                    .font(.title)
                    .foregroundStyle(
                        LinearGradient(
                            colors: [.blue, .purple],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .background(
                        Circle()
                            .fill(.ultraThinMaterial)
                            .frame(width: 40, height: 40)
                    )
            }

            VStack(alignment: .leading, spacing: 4) {
                Text("Simple Rewriter")
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundStyle(
                        LinearGradient(
                            colors: [.primary, .blue],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )

                Text("AI-powered text enhancement")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }

            Spacer()

            // Connection status indicator
            connectionStatusView

            // Settings button with hover effect
            Button(action: {
                withAnimation(.spring(response: 0.4, dampingFraction: 0.6)) {
                    showSettings.toggle()
                }
            }) {
                Image(systemName: showSettings ? "gearshape.fill" : "gearshape")
                    .font(.title2)
                    .foregroundColor(showSettings ? .blue : .secondary)
                    .background(
                        Circle()
                            .fill(.ultraThinMaterial)
                            .frame(width: 36, height: 36)
                            .opacity(showSettings ? 1 : 0)
                    )
                    .scaleEffect(showSettings ? 1.1 : 1.0)
            }
            .buttonStyle(PlainButtonStyle())
            .help("Settings ⌘,")
        }
        .padding(.horizontal, 24)
        .padding(.vertical, 20)
        .background(.ultraThinMaterial)
        .overlay(
            Rectangle()
                .frame(height: 1)
                .foregroundColor(.secondary.opacity(0.3)),
            alignment: .bottom
        )
    }

    // MARK: - Connection Status
    private var connectionStatusView: some View {
        HStack(spacing: 6) {
            Circle()
                .fill(viewModel.isConnected ? .green : .red)
                .frame(width: 8, height: 8)
                .scaleEffect(viewModel.isConnected ? 1.0 : 0.8)
                .animation(.easeInOut(duration: 1).repeatForever(autoreverses: true), value: viewModel.isConnected)

            Text(viewModel.isConnected ? "Connected" : "Offline")
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 6)
        .background(.ultraThinMaterial, in: Capsule())
    }

    // MARK: - Tab Selection
    private var tabSelectionView: some View {
        HStack(spacing: 0) {
            ForEach(0..<2) { index in
                Button(action: {
                    withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
                        selectedTab = index
                    }
                }) {
                    HStack(spacing: 8) {
                        Image(systemName: index == 0 ? "doc.text" : "bolt.fill")
                            .font(.system(size: 16, weight: .medium))

                        Text(index == 0 ? "Text Input" : "Quick Actions")
                            .font(.system(size: 15, weight: .medium))
                    }
                    .foregroundColor(selectedTab == index ? .white : .secondary)
                    .padding(.horizontal, 20)
                    .padding(.vertical, 12)
                    .background(
                        Capsule()
                            .fill(selectedTab == index ?
                                LinearGradient(colors: [.blue, .purple], startPoint: .leading, endPoint: .trailing) :
                                LinearGradient(colors: [.clear], startPoint: .leading, endPoint: .trailing)
                            )
                            .scaleEffect(selectedTab == index ? 1.0 : 0.9)
                    )
                }
                .buttonStyle(PlainButtonStyle())
            }
        }
        .padding(6)
        .background(.ultraThinMaterial, in: Capsule())
        .padding(.horizontal, 24)
        .padding(.bottom, 20)
    }

    // MARK: - Main Content
    private var mainContentView: some View {
        Group {
            if selectedTab == 0 {
                modernTextInputView
                    .transition(.asymmetric(
                        insertion: .move(edge: .trailing).combined(with: .opacity),
                        removal: .move(edge: .leading).combined(with: .opacity)
                    ))
            } else {
                modernQuickActionsView
                    .transition(.asymmetric(
                        insertion: .move(edge: .trailing).combined(with: .opacity),
                        removal: .move(edge: .leading).combined(with: .opacity)
                    ))
            }
        }
    }

    // MARK: - Modern Text Input View
    private var modernTextInputView: some View {
        HSplitView {
            // Input Side with modern styling
            VStack(alignment: .leading, spacing: 20) {
                // Input Header
                HStack {
                    Label("Input Text", systemImage: "square.and.pencil")
                        .font(.headline)
                        .fontWeight(.semibold)
                        .foregroundStyle(
                            LinearGradient(colors: [.primary, .blue], startPoint: .leading, endPoint: .trailing)
                        )

                    Spacer()

                    // Word count
                    if !inputText.isEmpty {
                        Text("\(inputText.split(separator: " ").count) words")
                            .font(.caption)
                            .foregroundColor(.secondary)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(.ultraThinMaterial, in: Capsule())
                    }
                }

                // Modern Text Editor
                ZStack(alignment: .topLeading) {
                    RoundedRectangle(cornerRadius: 16)
                        .fill(.ultraThinMaterial)
                        .overlay(
                            RoundedRectangle(cornerRadius: 16)
                                .strokeBorder(
                                    LinearGradient(
                                        colors: [.blue.opacity(0.3), .purple.opacity(0.2)],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    ),
                                    lineWidth: 1
                                )
                        )
                        .shadow(color: .black.opacity(0.05), radius: 10, x: 0, y: 5)

                    TextEditor(text: $inputText)
                        .font(.system(.body, design: .default))
                        .scrollContentBackground(.hidden)
                        .background(.clear)
                        .padding(16)
                        .onChange(of: inputText) { _ in
                            if !outputText.isEmpty {
                                withAnimation(.easeOut(duration: 0.3)) {
                                    outputText = ""
                                }
                            }
                        }

                    if inputText.isEmpty {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Enter your text here...")
                                .foregroundColor(.secondary)
                                .font(.body)

                            Text("⌘V to paste • ⌘⏎ to rewrite")
                                .foregroundColor(.secondary.opacity(0.7))
                                .font(.caption)
                        }
                        .padding(20)
                        .allowsHitTesting(false)
                    }
                }
                .frame(minHeight: 200)

                // Modern Action Buttons
                actionButtonsView
            }
            .padding(24)

            // Output Side with modern styling
            outputSideView
        }
    }

    // MARK: - Action Buttons
    private var actionButtonsView: some View {
        HStack(spacing: 12) {
            // Paste Button
            Button(action: {
                withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                    inputText = NSPasteboard.general.string(forType: .string) ?? ""
                }
            }) {
                HStack(spacing: 8) {
                    Image(systemName: "doc.on.clipboard")
                    Text("Paste")
                }
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(.secondary)
                .padding(.horizontal, 16)
                .padding(.vertical, 10)
                .background(.ultraThinMaterial, in: Capsule())
            }
            .buttonStyle(PlainButtonStyle())
            .help("Paste from clipboard ⌘V")

            // Clear Button
            Button(action: {
                withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                    inputText = ""
                    outputText = ""
                }
            }) {
                HStack(spacing: 8) {
                    Image(systemName: "trash")
                    Text("Clear")
                }
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(.red.opacity(0.8))
                .padding(.horizontal, 16)
                .padding(.vertical, 10)
                .background(.ultraThinMaterial, in: Capsule())
            }
            .buttonStyle(PlainButtonStyle())
            .disabled(inputText.isEmpty)
            .opacity(inputText.isEmpty ? 0.5 : 1.0)

            Spacer()

            // Magic Rewrite Button
            rewriteButton
        }
    }

    // MARK: - Rewrite Button
    private var rewriteButton: some View {
        Button(action: {
            Task {
                await performRewrite()
            }
        }) {
            HStack(spacing: 10) {
                if isProcessing {
                    ProgressView()
                        .scaleEffect(0.8)
                        .progressViewStyle(CircularProgressViewStyle(tint: .white))
                } else {
                    Image(systemName: "sparkles")
                        .font(.system(size: 16, weight: .semibold))
                }

                Text(isProcessing ? "Rewriting..." : "Rewrite")
                    .font(.system(size: 15, weight: .semibold))
            }
            .foregroundColor(.white)
            .padding(.horizontal, 24)
            .padding(.vertical, 12)
            .background(
                LinearGradient(
                    colors: isHoveringRewrite && !isProcessing
                        ? [.blue.opacity(0.9), .purple.opacity(0.9)]
                        : [.blue, .purple],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                ),
                in: Capsule()
            )
            .scaleEffect(isHoveringRewrite && !isProcessing ? 1.05 : 1.0)
            .shadow(
                color: .blue.opacity(0.3),
                radius: isHoveringRewrite ? 15 : 8,
                x: 0,
                y: isHoveringRewrite ? 8 : 4
            )
        }
        .buttonStyle(PlainButtonStyle())
        .disabled(inputText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || isProcessing)
        .opacity(inputText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? 0.5 : 1.0)
        .onHover { hovering in
            withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
                isHoveringRewrite = hovering
            }
        }
        .help("Rewrite text ⌘⏎")
    }

    // MARK: - Output Side View
    private var outputSideView: some View {
        VStack(alignment: .leading, spacing: 20) {
            HStack {
                Label("Enhanced Text", systemImage: "sparkles")
                    .font(.headline)
                    .fontWeight(.semibold)
                    .foregroundStyle(
                        LinearGradient(colors: [.primary, .purple], startPoint: .leading, endPoint: .trailing)
                    )

                Spacer()

                if !outputText.isEmpty {
                    Button(action: {
                        copyToClipboard(outputText)
                        showSuccessAnimation()
                    }) {
                        HStack(spacing: 6) {
                            Image(systemName: "doc.on.doc")
                            Text("Copy")
                        }
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(.blue)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(.blue.opacity(0.1), in: Capsule())
                    }
                    .buttonStyle(PlainButtonStyle())
                }
            }

            ZStack(alignment: .topLeading) {
                RoundedRectangle(cornerRadius: 16)
                    .fill(.ultraThinMaterial)
                    .overlay(
                        RoundedRectangle(cornerRadius: 16)
                            .strokeBorder(
                                LinearGradient(
                                    colors: [.purple.opacity(0.3), .blue.opacity(0.2)],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                ),
                                lineWidth: 1
                            )
                    )
                    .shadow(color: .black.opacity(0.05), radius: 10, x: 0, y: 5)

                ScrollView {
                    if !outputText.isEmpty {
                        Text(outputText)
                            .font(.system(.body, design: .default))
                            .foregroundColor(.primary)
                            .frame(maxWidth: .infinity, alignment: .topLeading)
                            .padding(16)
                            .textSelection(.enabled)
                    } else if isProcessing {
                        VStack(spacing: 16) {
                            ProgressView()
                                .progressViewStyle(CircularProgressViewStyle(tint: .blue))
                                .scaleEffect(1.2)

                            Text("AI is enhancing your text...")
                                .foregroundColor(.secondary)
                                .font(.body)
                        }
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                        .padding(40)
                    } else {
                        VStack(spacing: 12) {
                            Image(systemName: "sparkles.rectangle.stack")
                                .font(.system(size: 32))
                                .foregroundStyle(
                                    LinearGradient(
                                        colors: [.blue, .purple],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                )
                                .opacity(0.6)

                            Text("Enhanced text will appear here")
                                .foregroundColor(.secondary)
                                .font(.body)
                        }
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                        .padding(40)
                    }
                }
            }
            .frame(minHeight: 200)
        }
        .padding(24)
    }

    // MARK: - Quick Actions View
    private var modernQuickActionsView: some View {
        VStack(spacing: 32) {
            VStack(spacing: 20) {
                ZStack {
                    Circle()
                        .fill(
                            LinearGradient(
                                colors: [.blue.opacity(0.2), .purple.opacity(0.2)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: 80, height: 80)
                        .scaleEffect(animateGradient ? 1.1 : 1.0)
                        .animation(.easeInOut(duration: 2).repeatForever(autoreverses: true), value: animateGradient)

                    Image(systemName: "hand.point.up.left.fill")
                        .font(.system(size: 32, weight: .medium))
                        .foregroundStyle(
                            LinearGradient(
                                colors: [.blue, .purple],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                }

                VStack(spacing: 12) {
                    Text("Global Text Enhancement")
                        .font(.title2)
                        .fontWeight(.bold)
                        .multilineTextAlignment(.center)

                    Text("Select text anywhere on your Mac, then use keyboard shortcuts for instant AI-powered rewriting")
                        .font(.body)
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                        .lineLimit(3)
                }
            }
            .padding(.horizontal, 40)
            .padding(.vertical, 32)
            .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 20))

            // Keyboard Shortcuts Section
            VStack(spacing: 20) {
                HStack {
                    Image(systemName: "keyboard")
                        .font(.title3)
                        .foregroundColor(.blue)
                    Text("Keyboard Shortcuts")
                        .font(.headline)
                        .fontWeight(.semibold)
                    Spacer()
                }

                VStack(spacing: 12) {
                    shortcutRow(
                        icon: "arrow.up.forward.app",
                        title: "Open Rewriter",
                        shortcut: "⌘⇧O",
                        description: "Open the main rewriter window"
                    )

                    shortcutRow(
                        icon: "return",
                        title: "Rewrite Text",
                        shortcut: "⌘⏎",
                        description: "Process the input text"
                    )

                    shortcutRow(
                        icon: "doc.on.clipboard",
                        title: "Paste Content",
                        shortcut: "⌘V",
                        description: "Paste text into input area"
                    )

                    shortcutRow(
                        icon: "gearshape",
                        title: "Settings",
                        shortcut: "⌘,",
                        description: "Open settings panel"
                    )

                    shortcutRow(
                        icon: "escape",
                        title: "Close/Cancel",
                        shortcut: "⎋",
                        description: "Close dialogs or cancel actions"
                    )
                }
                .padding(20)
                .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 16))
            }

            Spacer()
        }
        .padding(.horizontal, 32)
        .padding(.vertical, 24)
    }

    // MARK: - Shortcut Row Helper
    private func shortcutRow(icon: String, title: String, shortcut: String, description: String) -> some View {
        HStack(spacing: 16) {
            // Icon
            Image(systemName: icon)
                .font(.system(size: 18, weight: .medium))
                .foregroundColor(.blue)
                .frame(width: 24, height: 24)

            // Title and description
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.body)
                    .fontWeight(.medium)
                Text(description)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }

            Spacer()

            // Shortcut keys
            HStack(spacing: 4) {
                ForEach(shortcut.map(String.init), id: \.self) { key in
                    Text(key)
                        .font(.system(size: 12, weight: .medium, design: .monospaced))
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(.quaternary, in: RoundedRectangle(cornerRadius: 6))
                        .foregroundColor(.primary)
                }
            }
        }
        .padding(.vertical, 8)
    }

    // MARK: - Settings View
    private var settingsView: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                // Header
                HStack {
                    Label("Settings", systemImage: "gearshape.fill")
                        .font(.title2)
                        .fontWeight(.bold)
                        .foregroundStyle(
                            LinearGradient(
                                colors: [.blue, .purple],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )

                    Spacer()

                    Button("Done") {
                        withAnimation(.spring(response: 0.4, dampingFraction: 0.6)) {
                            showSettings = false
                        }
                    }
                    .buttonStyle(.borderedProminent)
                }

                // AI Model Section
                VStack(alignment: .leading, spacing: 16) {
                    HStack {
                        Image(systemName: "cpu.fill")
                            .foregroundColor(.blue)
                        Text("AI Model")
                            .font(.headline)
                            .fontWeight(.semibold)
                    }

                    VStack(alignment: .leading, spacing: 12) {
                        Text("Selected Model")
                            .font(.subheadline)
                            .foregroundColor(.secondary)

                        Picker("Model", selection: $viewModel.selectedModel) {
                            ForEach(viewModel.availableModels, id: \.self) { model in
                                HStack {
                                    Image(systemName: "brain")
                                    Text(model)
                                }
                                .tag(model)
                            }
                        }
                        .pickerStyle(.menu)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    }

                    // Connection Status
                    HStack {
                        Circle()
                            .fill(viewModel.isConnected ? .green : .red)
                            .frame(width: 8, height: 8)
                            .scaleEffect(viewModel.isConnected ? 1.0 : 0.8)
                            .animation(.easeInOut(duration: 1).repeatForever(autoreverses: true), value: viewModel.isConnected)

                        Text(viewModel.isConnected ? "Connected to Ollama" : "Ollama Offline")
                            .font(.caption)
                            .foregroundColor(viewModel.isConnected ? .green : .red)

                        Spacer()

                        Button("Test Connection") {
                            Task {
                                await MainActor.run {
                                    viewModel.checkOllamaConnection()
                                }
                            }
                        }
                        .buttonStyle(.bordered)
                        .font(.caption)
                    }
                }
                .padding(16)
                .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 12))

                // Language Settings Section
                VStack(alignment: .leading, spacing: 16) {
                    HStack {
                        Image(systemName: "globe")
                            .foregroundColor(.green)
                        Text("Language Settings")
                            .font(.headline)
                            .fontWeight(.semibold)
                    }

                    HStack(spacing: 16) {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("From")
                                .font(.subheadline)
                                .foregroundColor(.secondary)

                            Picker("Source Language", selection: $viewModel.sourceLanguage) {
                                ForEach(Array(viewModel.availableLanguages.keys.sorted()), id: \.self) { language in
                                    HStack {
                                        Text(viewModel.availableLanguages[language] ?? "")
                                        Text(language)
                                    }
                                    .tag(language)
                                }
                            }
                            .pickerStyle(.menu)
                        }

                        Image(systemName: "arrow.right")
                            .foregroundColor(.secondary)
                            .font(.title3)

                        VStack(alignment: .leading, spacing: 8) {
                            Text("To")
                                .font(.subheadline)
                                .foregroundColor(.secondary)

                            Picker("Target Language", selection: $viewModel.targetLanguage) {
                                ForEach(Array(viewModel.availableLanguages.keys.sorted()), id: \.self) { language in
                                    HStack {
                                        Text(viewModel.availableLanguages[language] ?? "")
                                        Text(language)
                                    }
                                    .tag(language)
                                }
                            }
                            .pickerStyle(.menu)
                        }
                    }
                }
                .padding(16)
                .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 12))

                // Writing Style Section
                VStack(alignment: .leading, spacing: 16) {
                    HStack {
                        Image(systemName: "pencil.and.outline")
                            .foregroundColor(.purple)
                        Text("Writing Style")
                            .font(.headline)
                            .fontWeight(.semibold)
                    }

                    VStack(alignment: .leading, spacing: 12) {
                        Text("Tone")
                            .font(.subheadline)
                            .foregroundColor(.secondary)

                        LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 3), spacing: 8) {
                            ForEach(viewModel.availableStyles, id: \.self) { style in
                                Button(action: {
                                    viewModel.writingStyle = style
                                    viewModel.tone = style
                                }) {
                                    Text(style.capitalized)
                                        .font(.caption)
                                        .padding(.horizontal, 12)
                                        .padding(.vertical, 6)
                                        .background(
                                            RoundedRectangle(cornerRadius: 8)
                                                .fill(viewModel.writingStyle == style ? .blue.opacity(0.2) : .clear)
                                                .overlay(
                                                    RoundedRectangle(cornerRadius: 8)
                                                        .stroke(viewModel.writingStyle == style ? .blue : .secondary.opacity(0.3), lineWidth: 1)
                                                )
                                        )
                                        .foregroundColor(viewModel.writingStyle == style ? .blue : .primary)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }

                    VStack(alignment: .leading, spacing: 12) {
                        Text("Format Style")
                            .font(.subheadline)
                            .foregroundColor(.secondary)

                        Picker("Style", selection: $viewModel.style) {
                            ForEach(viewModel.styles, id: \.self) { style in
                                Text(style.capitalized)
                                    .tag(style)
                            }
                        }
                        .pickerStyle(.menu)
                    }
                }
                .padding(16)
                .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 12))

                // Custom Prompt Section
                VStack(alignment: .leading, spacing: 16) {
                    HStack {
                        Image(systemName: "text.badge.plus")
                            .foregroundColor(.indigo)
                        Text("Custom Prompt")
                            .font(.headline)
                            .fontWeight(.semibold)

                        Spacer()

                        Toggle("", isOn: $viewModel.useCustomPrompt)
                            .toggleStyle(SwitchToggleStyle(tint: .indigo))
                    }

                    if viewModel.useCustomPrompt {
                        VStack(alignment: .leading, spacing: 16) {
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Custom AI Instructions")
                                    .font(.subheadline)
                                    .foregroundColor(.secondary)

                                Text("Write your own prompt to completely control how the AI processes text. This overrides all other settings.")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                                    .fixedSize(horizontal: false, vertical: true)

                                TextField("Enter your custom prompt here...", text: $viewModel.customPrompt, axis: .vertical)
                                    .textFieldStyle(.roundedBorder)
                                    .lineLimit(3...8)
                                    .font(.body)
                            }

                            HStack(spacing: 16) {
                                VStack(alignment: .leading, spacing: 8) {
                                    Text("Custom Tone (Optional)")
                                        .font(.subheadline)
                                        .foregroundColor(.secondary)

                                    TextField("e.g., enthusiastic, professional", text: $viewModel.customTone)
                                        .textFieldStyle(.roundedBorder)
                                        .font(.body)
                                }

                                VStack(alignment: .leading, spacing: 8) {
                                    Text("Custom Style (Optional)")
                                        .font(.subheadline)
                                        .foregroundColor(.secondary)

                                    TextField("e.g., technical, creative", text: $viewModel.customStyle)
                                        .textFieldStyle(.roundedBorder)
                                        .font(.body)
                                }
                            }

                            // Quick template buttons
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Quick Templates")
                                    .font(.subheadline)
                                    .foregroundColor(.secondary)

                                LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 2), spacing: 8) {
                                    Button("📝 Summarize") {
                                        viewModel.customPrompt = "Summarize the following text into key points, keeping the most important information:"
                                    }
                                    .buttonStyle(TemplateButtonStyle())

                                    Button("🎯 Simplify") {
                                        viewModel.customPrompt = "Rewrite this text in simple, easy-to-understand language suitable for a general audience:"
                                    }
                                    .buttonStyle(TemplateButtonStyle())

                                    Button("💼 Formalize") {
                                        viewModel.customPrompt = "Rewrite this text in a formal, professional business tone suitable for corporate communication:"
                                    }
                                    .buttonStyle(TemplateButtonStyle())

                                    Button("✨ Enhance") {
                                        viewModel.customPrompt = "Enhance this text by improving clarity, flow, and impact while preserving the original meaning:"
                                    }
                                    .buttonStyle(TemplateButtonStyle())
                                }
                            }
                        }
                        .transition(.opacity.combined(with: .move(edge: .top)))
                    }
                }
                .padding(16)
                .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 12))
                .animation(.spring(response: 0.4, dampingFraction: 0.7), value: viewModel.useCustomPrompt)

                // Task Selection Section
                VStack(alignment: .leading, spacing: 16) {
                    HStack {
                        Image(systemName: "list.bullet.clipboard")
                            .foregroundColor(.orange)
                        Text("Task Type")
                            .font(.headline)
                            .fontWeight(.semibold)
                    }

                    VStack(alignment: .leading, spacing: 8) {
                        ForEach(Array(viewModel.tasks.keys), id: \.self) { taskKey in
                            Button(action: {
                                viewModel.task = taskKey
                            }) {
                                HStack {
                                    Image(systemName: viewModel.task == taskKey ? "checkmark.circle.fill" : "circle")
                                        .foregroundColor(viewModel.task == taskKey ? .blue : .secondary)

                                    Text(viewModel.tasks[taskKey] ?? taskKey)
                                        .font(.body)

                                    Spacer()
                                }
                                .padding(.vertical, 8)
                                .padding(.horizontal, 12)
                                .background(
                                    RoundedRectangle(cornerRadius: 8)
                                        .fill(viewModel.task == taskKey ? .blue.opacity(0.1) : .clear)
                                )
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
                .padding(16)
                .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 12))

                // Advanced Settings Section
                VStack(alignment: .leading, spacing: 16) {
                    HStack {
                        Image(systemName: "slider.horizontal.3")
                            .foregroundColor(.red)
                        Text("Advanced")
                            .font(.headline)
                            .fontWeight(.semibold)
                    }

                    VStack(alignment: .leading, spacing: 12) {
                        Text("Ollama Server URL")
                            .font(.subheadline)
                            .foregroundColor(.secondary)

                        TextField("Server URL", text: $viewModel.baseUrl)
                            .textFieldStyle(.roundedBorder)
                            .font(.body.monospaced())
                    }
                }
                .padding(16)
                .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 12))
            }
            .padding(.horizontal, 24)
            .padding(.vertical, 20)
        }
        .background(.regularMaterial)
        .onChange(of: viewModel.writingStyle) { newValue in
            viewModel.tone = newValue
        }
        .onChange(of: viewModel.selectedModel) { newValue in
            viewModel.model = newValue
        }
    }

    // MARK: - Success Overlay
    private var successOverlay: some View {
        VStack(spacing: 16) {
            Image(systemName: "checkmark.circle.fill")
                .font(.system(size: 48))
                .foregroundColor(.green)
                .scaleEffect(showSuccess ? 1.2 : 0.8)

            Text("Copied to Clipboard!")
                .font(.headline)
                .fontWeight(.semibold)
        }
        .padding(32)
        .background(.ultraThickMaterial, in: RoundedRectangle(cornerRadius: 20))
        .shadow(color: .black.opacity(0.2), radius: 20, x: 0, y: 10)
    }

    // MARK: - Helper Functions
    private func performRewrite() async {
        guard !inputText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return }

        isProcessing = true
        outputText = ""

        // Use the actual ViewModel rewrite method
        let result = await viewModel.rewriteText(inputText)

        DispatchQueue.main.async {
            self.outputText = result
            self.isProcessing = false

            // Show success animation
            self.showSuccessAnimation()
        }
    }

    private func copyToClipboard(_ text: String) {
        NSPasteboard.general.clearContents()
        NSPasteboard.general.setString(text, forType: .string)
    }

    private func showSuccessAnimation() {
        withAnimation(.spring(response: 0.4, dampingFraction: 0.6)) {
            showSuccess = true
        }

        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
            withAnimation(.spring(response: 0.4, dampingFraction: 0.6)) {
                showSuccess = false
            }
        }
    }
}

// MARK: - Template Button Style
struct TemplateButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.caption)
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(
                RoundedRectangle(cornerRadius: 8)
                    .fill(configuration.isPressed ? .indigo.opacity(0.3) : .indigo.opacity(0.1))
                    .overlay(
                        RoundedRectangle(cornerRadius: 8)
                            .stroke(.indigo.opacity(0.3), lineWidth: 1)
                    )
            )
            .foregroundColor(.indigo)
            .scaleEffect(configuration.isPressed ? 0.95 : 1.0)
            .animation(.easeInOut(duration: 0.1), value: configuration.isPressed)
    }
}
