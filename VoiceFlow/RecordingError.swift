import Foundation

enum RecordingError: LocalizedError {
    case permissionDenied
    case audioSessionSetupFailed
    case recordingStartFailed
    case recordingStopFailed
    case fileSystemError
    case invalidRecordingState
    case microphoneUnavailable
    
    var errorDescription: String? {
        switch self {
        case .permissionDenied:
            return "Microphone permission is required to record audio. Please enable it in Settings."
        case .audioSessionSetupFailed:
            return "Failed to set up audio session. Please check your device's audio settings."
        case .recordingStartFailed:
            return "Unable to start recording. Please try again."
        case .recordingStopFailed:
            return "Failed to save the recording. Please try again."
        case .fileSystemError:
            return "Unable to save recording file. Please check your device storage."
        case .invalidRecordingState:
            return "Invalid recording state. Please restart the app."
        case .microphoneUnavailable:
            return "Microphone is currently unavailable. Please check if another app is using it."
        }
    }
    
    var recoverySuggestion: String? {
        switch self {
        case .permissionDenied:
            return "Go to Settings > VoiceFlow > Microphone and enable access."
        case .audioSessionSetupFailed, .microphoneUnavailable:
            return "Close other apps that might be using the microphone and try again."
        case .recordingStartFailed, .recordingStopFailed:
            return "Restart the app and try recording again."
        case .fileSystemError:
            return "Free up some storage space on your device."
        case .invalidRecordingState:
            return "Please restart the app."
        }
    }
}



//
//  RecordingError.swift
//  VoiceFlow
//
//  Created by Saleena Tiwari on 08.02.26.
//

