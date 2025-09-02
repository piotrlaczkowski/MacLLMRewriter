import Foundation

class OllamaService: ObservableObject {

    struct ChatMessage: Codable {
        let role: String
        let content: String
    }

    struct ChatRequest: Codable {
        let model: String
        let messages: [ChatMessage]
        let stream: Bool

        init(model: String, messages: [ChatMessage], stream: Bool = false) {
            self.model = model
            self.messages = messages
            self.stream = stream
        }
    }

    struct ChatResponse: Codable {
        let message: ChatMessage?
        let response: String?
        let done: Bool?
    }

    // Streaming response handler
    typealias StreamHandler = (String) -> Void

    // Streaming version for real-time text rewriting
    func rewriteTextStream(
        text: String,
        sourceLanguage: String,
        targetLanguage: String,
        tone: String,
        style: String,
        task: String,
        model: String,
        baseUrl: String,
        onUpdate: @escaping StreamHandler
    ) async throws {

        let systemPrompt = """
        You are a bilingual rewriting assistant. You:
        1) preserve meaning and intent,
        2) improve grammar and clarity,
        3) adapt tone and style as requested,
        4) translate if target language differs,
        5) keep basic formatting (paragraphs, lists) if present,
        6) never add invented facts or emojis,
        7) output ONLY the final text.

        If task=proofread, keep the original language.
        If task=shorten or elaborate, retain key facts and names.
        """

        let userPrompt = """
        Source Language: \(sourceLanguage == "auto" ? "auto-detect" : sourceLanguage)
        Target Language: \(targetLanguage)
        Tone: \(tone)
        Style: \(style)
        Task: \(task)

        Text:
        <<<
        \(text)
        >>>
        """

        let messages = [
            ChatMessage(role: "system", content: systemPrompt),
            ChatMessage(role: "user", content: userPrompt)
        ]

        let request = ChatRequest(model: model, messages: messages, stream: true)

        guard let url = URL(string: "\(baseUrl.trimmingCharacters(in: .whitespacesAndNewlines).trimmingCharacters(in: CharacterSet(charactersIn: "/")))/api/chat") else {
            throw OllamaError.invalidURL
        }

        var urlRequest = URLRequest(url: url)
        urlRequest.httpMethod = "POST"
        urlRequest.addValue("application/json", forHTTPHeaderField: "Content-Type")

        do {
            urlRequest.httpBody = try JSONEncoder().encode(request)
        } catch {
            throw OllamaError.encodingError(error)
        }

        // Use URLSession with async bytes for streaming
        let (bytes, response) = try await URLSession.shared.bytes(for: urlRequest)

        guard let httpResponse = response as? HTTPURLResponse else {
            throw OllamaError.invalidResponse
        }

        guard httpResponse.statusCode == 200 else {
            throw OllamaError.httpError(httpResponse.statusCode, "HTTP Error")
        }

        var accumulatedContent = ""

        for try await line in bytes.lines {
            if !line.isEmpty, let data = line.data(using: .utf8) {
                do {
                    let chatResponse = try JSONDecoder().decode(ChatResponse.self, from: data)

                    if let message = chatResponse.message {
                        accumulatedContent += message.content
                        await MainActor.run {
                            onUpdate(accumulatedContent)
                        }
                    } else if let response = chatResponse.response {
                        accumulatedContent += response
                        await MainActor.run {
                            onUpdate(accumulatedContent)
                        }
                    }

                    if chatResponse.done == true {
                        break
                    }
                } catch {
                    // Skip malformed JSON lines
                    continue
                }
            }
        }
    }

    func rewriteText(
        text: String,
        sourceLanguage: String,
        targetLanguage: String,
        tone: String,
        style: String,
        task: String,
        model: String,
        baseUrl: String
    ) async throws -> String {

        let systemPrompt = """
        You are a bilingual rewriting assistant. You:
        1) preserve meaning and intent,
        2) improve grammar and clarity,
        3) adapt tone and style as requested,
        4) translate if target language differs,
        5) keep basic formatting (paragraphs, lists) if present,
        6) never add invented facts or emojis,
        7) output ONLY the final text.

        If task=proofread, keep the original language.
        If task=shorten or elaborate, retain key facts and names.
        """

        let userPrompt = """
        Source Language: \(sourceLanguage == "auto" ? "auto-detect" : sourceLanguage)
        Target Language: \(targetLanguage)
        Tone: \(tone)
        Style: \(style)
        Task: \(task)

        Text:
        <<<
        \(text)
        >>>
        """

        let messages = [
            ChatMessage(role: "system", content: systemPrompt),
            ChatMessage(role: "user", content: userPrompt)
        ]

        let request = ChatRequest(model: model, messages: messages, stream: false)

        guard let url = URL(string: "\(baseUrl.trimmingCharacters(in: .whitespacesAndNewlines).trimmingCharacters(in: CharacterSet(charactersIn: "/")))/api/chat") else {
            throw OllamaError.invalidURL
        }

        var urlRequest = URLRequest(url: url)
        urlRequest.httpMethod = "POST"
        urlRequest.addValue("application/json", forHTTPHeaderField: "Content-Type")

        do {
            urlRequest.httpBody = try JSONEncoder().encode(request)
        } catch {
            throw OllamaError.encodingError(error)
        }

        do {
            let (data, response) = try await URLSession.shared.data(for: urlRequest)

            guard let httpResponse = response as? HTTPURLResponse else {
                throw OllamaError.invalidResponse
            }

            guard httpResponse.statusCode == 200 else {
                let errorMessage = String(data: data, encoding: .utf8) ?? "Unknown error"
                throw OllamaError.httpError(httpResponse.statusCode, errorMessage)
            }

            let chatResponse = try JSONDecoder().decode(ChatResponse.self, from: data)

            if let message = chatResponse.message {
                return message.content
            } else if let response = chatResponse.response {
                return response
            } else {
                throw OllamaError.emptyResponse
            }

        } catch let error as OllamaError {
            throw error
        } catch {
            throw OllamaError.networkError(error)
        }
    }

    func rewriteTextWithCustomPromptStream(
        text: String,
        customPrompt: String,
        model: String,
        baseUrl: String,
        onUpdate: @escaping StreamHandler
    ) async throws {

        let fullPrompt = """
        \(customPrompt)

        Text to process:
        <<<
        \(text)
        >>>
        """

        let messages = [
            ChatMessage(role: "user", content: fullPrompt)
        ]

        let request = ChatRequest(model: model, messages: messages, stream: true)

        guard let url = URL(string: "\(baseUrl.trimmingCharacters(in: .whitespacesAndNewlines).trimmingCharacters(in: CharacterSet(charactersIn: "/")))/api/chat") else {
            throw OllamaError.invalidURL
        }

        var urlRequest = URLRequest(url: url)
        urlRequest.httpMethod = "POST"
        urlRequest.addValue("application/json", forHTTPHeaderField: "Content-Type")

        do {
            urlRequest.httpBody = try JSONEncoder().encode(request)
        } catch {
            throw OllamaError.encodingError(error)
        }

        // Use URLSession with async bytes for streaming
        let (bytes, response) = try await URLSession.shared.bytes(for: urlRequest)

        guard let httpResponse = response as? HTTPURLResponse else {
            throw OllamaError.invalidResponse
        }

        guard httpResponse.statusCode == 200 else {
            throw OllamaError.httpError(httpResponse.statusCode, "HTTP Error")
        }

        var accumulatedContent = ""

        for try await line in bytes.lines {
            if !line.isEmpty, let data = line.data(using: .utf8) {
                do {
                    let chatResponse = try JSONDecoder().decode(ChatResponse.self, from: data)

                    if let message = chatResponse.message {
                        accumulatedContent += message.content
                        await MainActor.run {
                            onUpdate(accumulatedContent)
                        }
                    } else if let response = chatResponse.response {
                        accumulatedContent += response
                        await MainActor.run {
                            onUpdate(accumulatedContent)
                        }
                    }

                    if chatResponse.done == true {
                        break
                    }
                } catch {
                    // Skip malformed JSON lines
                    continue
                }
            }
        }
    }

    func rewriteTextWithCustomPrompt(
        text: String,
        customPrompt: String,
        model: String,
        baseUrl: String
    ) async throws -> String {

        let fullPrompt = """
        \(customPrompt)

        Text to process:
        <<<
        \(text)
        >>>
        """

        let messages = [
            ChatMessage(role: "user", content: fullPrompt)
        ]

        let request = ChatRequest(model: model, messages: messages, stream: false)

        guard let url = URL(string: "\(baseUrl.trimmingCharacters(in: .whitespacesAndNewlines).trimmingCharacters(in: CharacterSet(charactersIn: "/")))/api/chat") else {
            throw OllamaError.invalidURL
        }

        var urlRequest = URLRequest(url: url)
        urlRequest.httpMethod = "POST"
        urlRequest.addValue("application/json", forHTTPHeaderField: "Content-Type")

        do {
            urlRequest.httpBody = try JSONEncoder().encode(request)
        } catch {
            throw OllamaError.encodingError(error)
        }

        do {
            let (data, response) = try await URLSession.shared.data(for: urlRequest)

            guard let httpResponse = response as? HTTPURLResponse else {
                throw OllamaError.invalidResponse
            }

            guard httpResponse.statusCode == 200 else {
                let errorMessage = String(data: data, encoding: .utf8) ?? "Unknown error"
                throw OllamaError.httpError(httpResponse.statusCode, errorMessage)
            }

            let chatResponse = try JSONDecoder().decode(ChatResponse.self, from: data)

            if let message = chatResponse.message {
                return message.content
            } else if let response = chatResponse.response {
                return response
            } else {
                throw OllamaError.emptyResponse
            }

        } catch let error as OllamaError {
            throw error
        } catch {
            throw OllamaError.networkError(error)
        }
    }
}

enum OllamaError: LocalizedError {
    case invalidURL
    case encodingError(Error)
    case networkError(Error)
    case invalidResponse
    case httpError(Int, String)
    case emptyResponse

    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "Invalid Ollama URL"
        case .encodingError(let error):
            return "Encoding error: \(error.localizedDescription)"
        case .networkError(let error):
            return "Network error: \(error.localizedDescription)"
        case .invalidResponse:
            return "Invalid response from Ollama"
        case .httpError(let code, let message):
            return "HTTP \(code): \(message)"
        case .emptyResponse:
            return "Empty response from Ollama"
        }
    }
}
