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
            
            // Success overlay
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
                .foregroundColor(.separator.opacity(0.3)),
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
            .padding(24)

            // Output Side with modern styling
            outputSideView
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
                Group {
                    if isHoveringRewrite && !isProcessing {
                        LinearGradient(
                            colors: [.blue.opacity(0.9), .purple.opacity(0.9)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    } else {
                        LinearGradient(
                            colors: [.blue, .purple],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    }
                },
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
            // Output Header
            HStack {
                Label("Enhanced Text", systemImage: "sparkles")
                    .font(.headline)
                    .fontWeight(.semibold)
                    .foregroundStyle(
                        LinearGradient(colors: [.primary, .purple], startPoint: .leading, endPoint: .trailing)
                    )
                
                Spacer()
                
                // Copy Button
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
                    .help("Copy to clipboard ⌘C")
                }
            }

            // Modern Output Display
            outputDisplayView

            // Quick Language Actions with modern design
            quickLanguageActions
        }
        .padding(24)
    }
    
    // MARK: - Output Display
    private var outputDisplayView: some View {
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
                        
                        Text("Enter text and click Rewrite to begin")
                            .foregroundColor(.secondary.opacity(0.7))
                            .font(.caption)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .padding(40)
                }
            }
        }
        .frame(minHeight: 200)
    }
    
    // MARK: - Quick Language Actions
    private var quickLanguageActions: some View {
        HStack(spacing: 12) {
            Button(action: {
                viewModel.targetLanguage = "French"
                Task { await performRewrite() }
            }) {
                HStack(spacing: 8) {
                    Text("🇺🇸")
                    Image(systemName: "arrow.right")
                        .font(.caption)
                    Text("🇫🇷")
                    Text("French")
                }
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(.secondary)
                .padding(.horizontal, 16)
                .padding(.vertical, 10)
                .background(.ultraThinMaterial, in: Capsule())
            }
            .buttonStyle(PlainButtonStyle())
            .disabled(inputText.isEmpty || isProcessing)
            .opacity(inputText.isEmpty || isProcessing ? 0.5 : 1.0)

            Button(action: {
                viewModel.targetLanguage = "English"
                Task { await performRewrite() }
            }) {
                HStack(spacing: 8) {
                    Text("🇫🇷")
                    Image(systemName: "arrow.right")
                        .font(.caption)
                    Text("🇺🇸")
                    Text("English")
                }
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(.secondary)
                .padding(.horizontal, 16)
                .padding(.vertical, 10)
                .background(.ultraThinMaterial, in: Capsule())
            }
            .buttonStyle(PlainButtonStyle())
            .disabled(inputText.isEmpty || isProcessing)
            .opacity(inputText.isEmpty || isProcessing ? 0.5 : 1.0)

            Spacer()

            // Replace Input Button
            if !outputText.isEmpty && !isProcessing {
                Button(action: {
                    withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
                        inputText = outputText
                        outputText = ""
                    }
                }) {
                    HStack(spacing: 8) {
                        Image(systemName: "arrow.up.circle")
                        Text("Use as Input")
                    }
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(.green)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 10)
                    .background(.green.opacity(0.1), in: Capsule())
                }
                .buttonStyle(PlainButtonStyle())
                .help("Use output as new input")
            }
        }
    }
    
    // MARK: - Modern Quick Actions View
    private var modernQuickActionsView: some View {
        VStack(spacing: 32) {
            // Hero Section
            VStack(spacing: 20) {
                // Animated icon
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
            .overlay(
                RoundedRectangle(cornerRadius: 20)
                    .strokeBorder(
                        LinearGradient(
                            colors: [.blue.opacity(0.3), .purple.opacity(0.2)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: 1
                    )
            )

            // Keyboard Shortcuts Section
            keyboardShortcutsView

            // Quick Language Actions
            quickActionsButtons

            Spacer()
        }
        .padding(.horizontal, 32)
        .padding(.vertical, 24)
    }
    
    // MARK: - Keyboard Shortcuts
    private var keyboardShortcutsView: some View {
        VStack(spacing: 20) {
            Text("Keyboard Shortcuts")
                .font(.headline)
                .fontWeight(.semibold)

            VStack(spacing: 16) {
                // Primary shortcut
                shortcutRow(
                    keys: "⌘ ⇧ R",
                    description: "Rewrite selected text with current settings",
                    isPrimary: true
                )
                
                // Secondary shortcuts
                shortcutRow(
                    keys: "⌘ ⇧ F",
                    description: "English → French translation",
                    isPrimary: false
                )
                
                shortcutRow(
                    keys: "⌘ ⇧ E",
                    description: "French → English translation",
                    isPrimary: false
                )
                
                shortcutRow(
                    keys: "⌘ ⇧ O",
                    description: "Open Simple Rewriter window",
                    isPrimary: false
                )
            }
        }
    }
    
    // MARK: - Quick Actions Buttons
    private var quickActionsButtons: some View {
        VStack(spacing: 16) {
            Text("Quick Actions")
                .font(.headline)
                .fontWeight(.semibold)

            HStack(spacing: 16) {
                // English to French
                quickActionButton(
                    flag1: "🇺🇸",
                    flag2: "🇫🇷",
                    language: "French",
                    action: {
                        Task {
                            viewModel.sourceLanguage = "English"
                            viewModel.targetLanguage = "French"
                            await viewModel.rewriteSelectedText()
                            showSuccessAnimation()
                        }
                    }
                )

                // French to English
                quickActionButton(
                    flag1: "🇫🇷",
                    flag2: "🇺🇸",
                    language: "English",
                    action: {
                        Task {
                            viewModel.sourceLanguage = "French"
                            viewModel.targetLanguage = "English"
                            await viewModel.rewriteSelectedText()
                            showSuccessAnimation()
                        }
                    }
                )
            }
        }
    }
    
    // MARK: - Shortcut Row
    private func shortcutRow(keys: String, description: String, isPrimary: Bool) -> some View {
        HStack(spacing: 16) {
            // Keyboard shortcut display
            Text(keys)
                .font(.system(.body, design: .monospaced))
                .fontWeight(.semibold)
                .foregroundColor(isPrimary ? .white : .primary)
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .background(
                    isPrimary ? 
                        LinearGradient(colors: [.blue, .purple], startPoint: .leading, endPoint: .trailing) :
                        LinearGradient(colors: [Color(.systemGray5)], startPoint: .leading, endPoint: .trailing),
                    in: Capsule()
                )
                .overlay(
                    Capsule()
                        .strokeBorder(.secondary.opacity(0.2), lineWidth: 1)
                )

            Text(description)
                .font(.body)
                .foregroundColor(.secondary)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 12))
    }
    
    // MARK: - Quick Action Button
    private func quickActionButton(flag1: String, flag2: String, language: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            VStack(spacing: 12) {
                HStack(spacing: 8) {
                    Text(flag1)
                        .font(.title2)
                    
                    Image(systemName: "arrow.right")
                        .font(.title3)
                        .foregroundColor(.secondary)
                    
                    Text(flag2)
                        .font(.title2)
                }
                
                Text("to \(language)")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 20)
            .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 16))
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .strokeBorder(.secondary.opacity(0.2), lineWidth: 1)
            )
        }
        .buttonStyle(PlainButtonStyle())
        .disabled(!viewModel.isConnected)
        .opacity(viewModel.isConnected ? 1.0 : 0.5)
    }

    // MARK: - Settings View
    private var settingsView: some View {
        VStack(alignment: .leading, spacing: 24) {
            // Settings Header
            HStack {
                Label("Settings", systemImage: "gearshape.fill")
                    .font(.headline)
                    .fontWeight(.semibold)
                    .foregroundStyle(
                        LinearGradient(colors: [.primary, .blue], startPoint: .leading, endPoint: .trailing)
                    )
                
                Spacer()
                
                Button("Done") {
                    withAnimation(.spring(response: 0.4, dampingFraction: 0.6)) {
                        showSettings = false
                    }
                }
                .buttonStyle(.borderedProminent)
            }

            // AI Model Settings
            VStack(alignment: .leading, spacing: 16) {
                Text("AI Model")
                    .font(.subheadline)
                    .fontWeight(.medium)
                    .foregroundColor(.secondary)

                HStack {
                    Picker("Model", selection: $viewModel.selectedModel) {
                        ForEach(viewModel.availableModels, id: \.self) { model in
                            Text(model).tag(model)
                        }
                    }
                    .pickerStyle(MenuPickerStyle())
                    .frame(width: 200)
                    
                    Spacer()
                    
                    Button("Refresh Models") {
                        viewModel.checkOllamaConnection()
                    }
                    .buttonStyle(.bordered)
                }
            }
            .padding(20)
            .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 16))

            // Language Settings
            VStack(alignment: .leading, spacing: 16) {
                Text("Default Languages")
                    .font(.subheadline)
                    .fontWeight(.medium)
                    .foregroundColor(.secondary)

                HStack(spacing: 20) {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Source Language")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        
                        Picker("Source", selection: $viewModel.sourceLanguage) {
                            Text("Auto-detect").tag("Auto")
                            Text("English").tag("English")
                            Text("French").tag("French")
                            Text("Spanish").tag("Spanish")
                            Text("German").tag("German")
                        }
                        .pickerStyle(MenuPickerStyle())
                        .frame(width: 140)
                    }
                    
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Target Language")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        
                        Picker("Target", selection: $viewModel.targetLanguage) {
                            Text("English").tag("English")
                            Text("French").tag("French")
                            Text("Spanish").tag("Spanish")
                            Text("German").tag("German")
                        }
                        .pickerStyle(MenuPickerStyle())
                        .frame(width: 140)
                    }
                }
            }
            .padding(20)
            .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 16))

            // Connection Status
            VStack(alignment: .leading, spacing: 16) {
                Text("Connection")
                    .font(.subheadline)
                    .fontWeight(.medium)
                    .foregroundColor(.secondary)

                HStack {
                    connectionStatusView
                    
                    Spacer()
                    
                    Button("Test Connection") {
                        viewModel.checkOllamaConnection()
                    }
                    .buttonStyle(.bordered)
                }
            }
            .padding(20)
            .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 16))
        }
        .padding(.horizontal, 24)
        .padding(.vertical, 20)
        .background(.regularMaterial)
        .overlay(
            Rectangle()
                .frame(height: 1)
                .foregroundColor(.separator.opacity(0.3)),
            alignment: .top
        )
    }
    
    // MARK: - Success Overlay
    private var successOverlay: some View {
        VStack(spacing: 16) {
            Image(systemName: "checkmark.circle.fill")
                .font(.system(size: 48))
                .foregroundColor(.green)
                .scaleEffect(showSuccess ? 1.2 : 0.8)
                .animation(.spring(response: 0.4, dampingFraction: 0.6), value: showSuccess)
            
            Text("Copied to Clipboard!")
                .font(.headline)
                .fontWeight(.semibold)
                .foregroundColor(.primary)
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

        do {
            let result = await viewModel.rewriteText(inputText)
            outputText = result
        } catch {
            outputText = "Error: \(error.localizedDescription)"
        }

        isProcessing = false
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
