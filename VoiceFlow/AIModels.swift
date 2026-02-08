import Foundation

// MARK: - Request Models

struct AIRequest: Codable {
    let model: String
    let messages: [Message]
    let maxTokens: Int
    let temperature: Double?
    
    enum CodingKeys: String, CodingKey {
        case model
        case messages
        case maxTokens = "max_tokens"
        case temperature
    }
    
    init(model: String = APIConfiguration.anthropicModel,
         messages: [Message],
         maxTokens: Int = APIConfiguration.maxTokens,
         temperature: Double? = 0.7) {
        self.model = model
        self.messages = messages
        self.maxTokens = maxTokens
        self.temperature = temperature
    }
}

struct Message: Codable {
    let role: String
    let content: String
}

// MARK: - Response Models

struct AIResponse: Codable {
    let id: String
    let type: String
    let role: String
    let content: [ContentBlock]
    let model: String
    let stopReason: String?
    let usage: Usage
    
    enum CodingKeys: String, CodingKey {
        case id, type, role, content, model
        case stopReason = "stop_reason"
        case usage
    }
}

struct ContentBlock: Codable {
    let type: String
    let text: String
}

struct Usage: Codable {
    let inputTokens: Int
    let outputTokens: Int
    
    enum CodingKeys: String, CodingKey {
        case inputTokens = "input_tokens"
        case outputTokens = "output_tokens"
    }
}

// MARK: - Error Models

enum AIError: LocalizedError {
    case noAPIKey
    case invalidURL
    case networkError(Error)
    case invalidResponse
    case apiError(String)
    case decodingError(Error)
    case rateLimitExceeded
    case unauthorized
    
    var errorDescription: String? {
        switch self {
        case .noAPIKey:
            return "API key not found. Please add your Anthropic API key."
        case .invalidURL:
            return "Invalid API URL"
        case .networkError(let error):
            return "Network error: \(error.localizedDescription)"
        case .invalidResponse:
            return "Invalid response from API"
        case .apiError(let message):
            return "API error: \(message)"
        case .decodingError(let error):
            return "Failed to decode response: \(error.localizedDescription)"
        case .rateLimitExceeded:
            return "Rate limit exceeded. Please try again later."
        case .unauthorized:
            return "Unauthorized. Please check your API key."
        }
    }
    
    var recoverySuggestion: String? {
        switch self {
        case .noAPIKey:
            return "Go to Settings and add your Anthropic API key from console.anthropic.com"
        case .networkError:
            return "Check your internet connection and try again"
        case .unauthorized:
            return "Verify your API key is correct in Settings"
        case .rateLimitExceeded:
            return "Wait a moment before trying again"
        default:
            return "Please try again or contact support"
        }
    }
}



//
//  AIModels.swift
//  VoiceFlow
//
//  Created by Saleena Tiwari on 08.02.26.
//

