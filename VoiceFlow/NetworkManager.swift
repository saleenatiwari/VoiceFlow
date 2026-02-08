import Foundation

class NetworkManager {
    static let shared = NetworkManager()
    
    private init() {}
    
    // Make API request
    func makeRequest<T: Decodable>(
        url: URL,
        method: String = "POST",
        headers: [String: String],
        body: Data?,
        responseType: T.Type
    ) async throws -> T {
        
        var request = URLRequest(url: url)
        request.httpMethod = method
        request.timeoutInterval = APIConfiguration.requestTimeout
        
        // Set headers
        for (key, value) in headers {
            request.setValue(value, forHTTPHeaderField: key)
        }
        
        // Set body
        if let body = body {
            request.httpBody = body
        }
        
        // Make request
        let (data, response) = try await URLSession.shared.data(for: request)
        
        // Check response
        guard let httpResponse = response as? HTTPURLResponse else {
            throw AIError.invalidResponse
        }
        
        // Handle status codes
        switch httpResponse.statusCode {
        case 200...299:
            // Success - decode response
            do {
                let decoder = JSONDecoder()
                return try decoder.decode(T.self, from: data)
            } catch {
                throw AIError.decodingError(error)
            }
            
        case 401:
            throw AIError.unauthorized
            
        case 429:
            throw AIError.rateLimitExceeded
            
        default:
            // Try to decode error message
            if let errorMessage = try? JSONDecoder().decode([String: String].self, from: data),
               let message = errorMessage["error"] {
                throw AIError.apiError(message)
            }
            throw AIError.apiError("HTTP \(httpResponse.statusCode)")
        }
    }
}




//
//  NetworkManager.swift
//  VoiceFlow
//
//  Created by Saleena Tiwari on 08.02.26.
//

