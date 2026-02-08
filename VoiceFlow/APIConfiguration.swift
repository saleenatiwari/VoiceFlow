import Foundation

struct APIConfiguration {
    // Anthropic Claude API
    static let anthropicBaseURL = "https://api.anthropic.com/v1"
    static let anthropicModel = "claude-sonnet-4-20250514"
    static let apiVersion = "2023-06-01"
    
    // API Endpoints
    enum Endpoint {
        case messages
        
        var path: String {
            switch self {
            case .messages:
                return "/messages"
            }
        }
        
        var url: URL? {
            return URL(string: anthropicBaseURL + path)
        }
    }
    
    // Request limits
    static let maxTokens = 4096
    static let requestTimeout: TimeInterval = 60.0
}




//
//  APIConfiguration.swift
//  VoiceFlow
//
//  Created by Saleena Tiwari on 08.02.26.
//

