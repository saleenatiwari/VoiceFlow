import Foundation

struct TranscriptionResult {
    let id: UUID
    let text: String
    let timestamp: Date
    let confidence: Float
    let isFinal: Bool
    
    init(id: UUID = UUID(), text: String, timestamp: Date = Date(), confidence: Float = 0.0, isFinal: Bool = false) {
        self.id = id
        self.text = text
        self.timestamp = timestamp
        self.confidence = confidence
        self.isFinal = isFinal
    }
}

enum TranscriptionState: Equatable {
    case idle
    case listening
    case transcribing
    case completed
    case error(String)
    
    // Manual Equatable conformance
    static func == (lhs: TranscriptionState, rhs: TranscriptionState) -> Bool {
        switch (lhs, rhs) {
        case (.idle, .idle):
            return true
        case (.listening, .listening):
            return true
        case (.transcribing, .transcribing):
            return true
        case (.completed, .completed):
            return true
        case (.error(let lhsMessage), .error(let rhsMessage)):
            return lhsMessage == rhsMessage
        default:
            return false
        }
    }
}



//
//  TranscriptionModel.swift
//  VoiceFlow
//
//  Created by Saleena Tiwari on 08.02.26.
//

