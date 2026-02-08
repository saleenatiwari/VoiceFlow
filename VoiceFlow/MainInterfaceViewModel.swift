import Foundation
import AVFoundation
import Speech
import Combine

class MainInterfaceViewModel: ObservableObject {
    @Published var recordingState: RecordingState = .idle
    @Published var recordingDuration: TimeInterval = 0
    @Published var currentSession: RecordingSession?
    @Published var errorMessage: String?
    @Published var showErrorAlert: Bool = false
    @Published var liveTranscript: String = ""
    @Published var liveTranscriptionEnabled: Bool = true
    
    private let audioRecordingService = AudioRecordingService()
    private let speechService = SpeechRecognitionService()
    private var recordingTimer: Timer?
    private var transcriptionTimer: Timer?
    
    init() {
        // Request speech recognition authorization on init
        speechService.requestAuthorization { _ in }
    }
    
    // Start recording with optional live transcription
    func startRecording() {
        errorMessage = nil
        showErrorAlert = false
        liveTranscript = ""
        
        do {
            try audioRecordingService.startRecording()
            recordingDuration = 0
            startTimer()
            
            // Start live transcription if enabled and authorized
            if liveTranscriptionEnabled {
                startLiveTranscription()
            } else {
                recordingState = .recording
            }
            
        } catch let error as RecordingError {
            handleError(error)
        } catch {
            handleError(.recordingStartFailed)
        }
    }
    
    // Start live transcription
    private func startLiveTranscription() {
        // Check authorization
        guard SFSpeechRecognizer.authorizationStatus() == .authorized else {
            recordingState = .recording
            return
        }
        
        do {
            try speechService.startTranscribing()
            recordingState = .recordingWithTranscription
            
            // Observe transcription updates in real-time
            transcriptionTimer = Timer.scheduledTimer(withTimeInterval: 0.5, repeats: true) { [weak self] _ in
                guard let self = self else { return }
                
                // Check if we should stop the timer
                if self.recordingState != .recordingWithTranscription {
                    self.stopTranscriptionTimer()
                    return
                }
                
                // Update transcript on main thread
                if let result = self.speechService.transcriptionResult {
                    DispatchQueue.main.async {
                        self.liveTranscript = result.text
                    }
                }
            }
        } catch {
            // If live transcription fails, continue with regular recording
            recordingState = .recording
            print("Live transcription failed: \(error.localizedDescription)")
        }
    }
    
    // Helper method to stop transcription timer
    private func stopTranscriptionTimer() {
        transcriptionTimer?.invalidate()
        transcriptionTimer = nil
    }
    
    // Stop recording
    func stopRecording() {
        // Stop live transcription if active
        if recordingState == .recordingWithTranscription {
            speechService.stopTranscribing()
            stopTranscriptionTimer()
        }
        
        do {
            let audioURL = try audioRecordingService.stopRecording()
            stopTimer()
            recordingState = .completed
            
            // Validate recording duration
            guard recordingDuration > 0.5 else {
                errorMessage = "Recording is too short. Please record for at least 1 second."
                showErrorAlert = true
                resetRecording()
                return
            }
            
            // Create recording session with live transcript
            currentSession = RecordingSession(
                audioURL: audioURL,
                duration: recordingDuration,
                timestamp: Date(),
                transcription: nil,
                liveTranscript: liveTranscript.isEmpty ? nil : liveTranscript
            )
            
        } catch let error as RecordingError {
            handleError(error)
            resetRecording()
        } catch {
            handleError(.recordingStopFailed)
            resetRecording()
        }
    }
    
    // Cancel recording
    func cancelRecording() {
        audioRecordingService.cancelRecording()
        
        if recordingState == .recordingWithTranscription {
            speechService.stopTranscribing()
            stopTranscriptionTimer()
        }
        
        stopTimer()
        resetRecording()
    }
    
    // Toggle live transcription
    func toggleLiveTranscription() {
        liveTranscriptionEnabled.toggle()
    }
    
    // Reset to idle state
    func resetRecording() {
        recordingState = .idle
        recordingDuration = 0
        currentSession = nil
        liveTranscript = ""
    }
    
    // Handle errors
    private func handleError(_ error: RecordingError) {
        errorMessage = error.errorDescription
        if let suggestion = error.recoverySuggestion {
            errorMessage? += "\n\n" + suggestion
        }
        showErrorAlert = true
        recordingState = .idle
    }
    
    // Timer management
    private func startTimer() {
        recordingTimer = Timer.scheduledTimer(withTimeInterval: 0.1, repeats: true) { [weak self] _ in
            self?.recordingDuration += 0.1
        }
    }
    
    private func stopTimer() {
        recordingTimer?.invalidate()
        recordingTimer = nil
    }
    
    // Format duration for display
    func formattedDuration() -> String {
        let minutes = Int(recordingDuration) / 60
        let seconds = Int(recordingDuration) % 60
        let milliseconds = Int((recordingDuration.truncatingRemainder(dividingBy: 1)) * 10)
        return String(format: "%02d:%02d.%01d", minutes, seconds, milliseconds)
    }
    
    // Validate recording state
    func canStartRecording() -> Bool {
        return recordingState == .idle || recordingState == .completed
    }
    
    func canStopRecording() -> Bool {
        return recordingState == .recording || recordingState == .recordingWithTranscription
    }
    
    func isRecording() -> Bool {
        return recordingState == .recording || recordingState == .recordingWithTranscription
    }
}
