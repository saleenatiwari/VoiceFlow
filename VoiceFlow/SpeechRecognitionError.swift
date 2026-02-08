import Foundation

enum SpeechRecognitionError: LocalizedError {
    case notAuthorized
    case recognizerUnavailable
    case audioEngineError
    case recognitionFailed
    case noSpeechDetected
    case networkUnavailable
    case audioFileNotFound
    case timeout
    case unknown(Error)
    
    var errorDescription: String? {
        switch self {
        case .notAuthorized:
            return "Speech recognition is not authorized"
        case .recognizerUnavailable:
            return "Speech recognizer is not available"
        case .audioEngineError:
            return "Audio engine failed to start"
        case .recognitionFailed:
            return "Speech recognition failed"
        case .noSpeechDetected:
            return "No speech was detected in the recording"
        case .networkUnavailable:
            return "Network connection required for speech recognition"
        case .audioFileNotFound:
            return "Audio file could not be found"
        case .timeout:
            return "Speech recognition timed out"
        case .unknown(let error):
            return "An unexpected error occurred: \(error.localizedDescription)"
        }
    }
    
    var recoverySuggestion: String? {
        switch self {
        case .notAuthorized:
            return "Please enable Speech Recognition in Settings > VoiceFlow > Speech Recognition"
        case .recognizerUnavailable:
            return "Speech recognition may not be supported on this device or in this language. Try restarting the app."
        case .audioEngineError:
            return "Close other apps using the microphone and try again"
        case .recognitionFailed:
            return "Try speaking more clearly or in a quieter environment"
        case .noSpeechDetected:
            return "Make sure you spoke during the recording and try again"
        case .networkUnavailable:
            return "Connect to the internet and try again. Speech recognition requires an active network connection."
        case .audioFileNotFound:
            return "The recording file may have been deleted. Try recording again."
        case .timeout:
            return "The recording may be too long. Try with a shorter recording."
        case .unknown:
            return "Please try again or restart the app"
        }
    }
    
    var isRecoverable: Bool {
        switch self {
        case .notAuthorized, .recognizerUnavailable, .audioFileNotFound:
            return false
        case .audioEngineError, .recognitionFailed, .noSpeechDetected, .networkUnavailable, .timeout, .unknown:
            return true
        }
    }
}



//
//  SpeechRecognitionError.swift
//  VoiceFlow
//
//  Created by Saleena Tiwari on 08.02.26.
//

