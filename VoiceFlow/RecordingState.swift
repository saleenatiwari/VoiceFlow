import Foundation

enum RecordingState: Sendable {
    case idle           // Not recording
    case recording      // Currently recording (no live transcription)
    case recordingWithTranscription  // Recording with live transcription
    case paused         // Recording paused
    case processing     // Processing the recording
    case completed      // Recording completed
}

// Nonisolated Equatable conformance for Swift 6
extension RecordingState: Equatable {
    nonisolated static func == (lhs: RecordingState, rhs: RecordingState) -> Bool {
        switch (lhs, rhs) {
        case (.idle, .idle):
            return true
        case (.recording, .recording):
            return true
        case (.recordingWithTranscription, .recordingWithTranscription):
            return true
        case (.paused, .paused):
            return true
        case (.processing, .processing):
            return true
        case (.completed, .completed):
            return true
        default:
            return false
        }
    }
}

struct RecordingSession: Sendable {
    let id: UUID
    let audioURL: URL?
    let duration: TimeInterval
    let timestamp: Date
    var transcription: String?
    var liveTranscript: String?
    
    init(id: UUID = UUID(), audioURL: URL? = nil, duration: TimeInterval = 0, timestamp: Date = Date(), transcription: String? = nil, liveTranscript: String? = nil) {
        self.id = id
        self.audioURL = audioURL
        self.duration = duration
        self.timestamp = timestamp
        self.transcription = transcription
        self.liveTranscript = liveTranscript
    }
}
