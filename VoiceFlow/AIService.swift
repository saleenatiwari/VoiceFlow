import Foundation

class AIService {
    static let shared = AIService()
    
    private init() {}
    
    // Send message to AI
    func sendMessage(prompt: String) async throws -> String {
        // Check for API key
        guard let apiKey = APIKeyManager.shared.getAPIKey() else {
            throw AIError.noAPIKey
        }
        
        // Check URL
        guard let url = APIConfiguration.Endpoint.messages.url else {
            throw AIError.invalidURL
        }
        
        // Create request
        let messages = [
            Message(role: "user", content: prompt)
        ]
        
        let aiRequest = AIRequest(messages: messages)
        
        // Encode request
        let encoder = JSONEncoder()
        encoder.keyEncodingStrategy = .convertToSnakeCase
        guard let requestBody = try? encoder.encode(aiRequest) else {
            throw AIError.invalidResponse
        }
        
        // Set headers
        let headers = [
            "x-api-key": apiKey,
            "anthropic-version": APIConfiguration.apiVersion,
            "content-type": "application/json"
        ]
        
        // Make request
        do {
            let response = try await NetworkManager.shared.makeRequest(
                url: url,
                method: "POST",
                headers: headers,
                body: requestBody,
                responseType: AIResponse.self
            )
            
            // Extract text from response
            guard let firstContent = response.content.first else {
                throw AIError.invalidResponse
            }
            
            return firstContent.text
            
        } catch let error as AIError {
            throw error
        } catch {
            throw AIError.networkError(error)
        }
    }
    
    // Format transcript with AI
    func formatTranscript(_ transcript: String, as format: ContentFormat) async throws -> String {
        let prompt = generatePrompt(for: format, transcript: transcript)
        return try await sendMessage(prompt: prompt)
    }
    
    // Generate prompt based on format
    private func generatePrompt(for format: ContentFormat, transcript: String) -> String {
        let basePrompt = "Here is a transcript from a voice recording:\n\n\(transcript)\n\n"
        
        switch format {
        case .summary:
            return basePrompt + "Please provide a concise summary of the main points in this transcript."
            
        case .journalEntry:
            return basePrompt + "Please transform this transcript into a well-formatted journal entry with proper grammar, paragraphs, and a reflective tone."
            
        case .email:
            return basePrompt + "Please transform this transcript into a professional email with proper formatting, subject line, and closing."
            
        case .socialMediaPost:
            return basePrompt + "Please transform this transcript into an engaging social media post (keep it under 280 characters if possible)."
            
        case .bulletPoints:
            return basePrompt + "Please extract the key points from this transcript and present them as clear bullet points."
            
        case .actionItems:
            return basePrompt + "Please identify and list all action items, tasks, or to-dos mentioned in this transcript."
        }
    }
}

// MARK: - Content Formats

enum ContentFormat: String, CaseIterable {
    case summary = "Summary"
    case journalEntry = "Journal Entry"
    case email = "Email"
    case socialMediaPost = "Social Post"
    case bulletPoints = "Bullet Points"
    case actionItems = "Action Items"
    
    var icon: String {
        switch self {
        case .summary:
            return "doc.text"
        case .journalEntry:
            return "book.fill"
        case .email:
            return "envelope.fill"
        case .socialMediaPost:
            return "bubble.left.and.bubble.right.fill"
        case .bulletPoints:
            return "list.bullet"
        case .actionItems:
            return "checklist"
        }
    }
}






//
//  AIService.swift
//  VoiceFlow
//
//  Created by Saleena Tiwari on 08.02.26.
//

