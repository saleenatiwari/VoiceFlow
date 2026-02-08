import AVFoundation
import Combine

class AudioRecordingService: NSObject, ObservableObject {
    @Published var isRecording = false
    @Published var recordingError: RecordingError?
    
    private var audioRecorder: AVAudioRecorder?
    private var audioSession: AVAudioSession = AVAudioSession.sharedInstance()
    private var recordingURL: URL?
    
    // Validate microphone availability
    private func validateMicrophoneAvailability() throws {
        let permission = AVAudioApplication.shared.recordPermission
        
        guard permission == .granted else {
            throw RecordingError.permissionDenied
        }
        
        // Check if audio input is available
        guard let inputs = audioSession.availableInputs, !inputs.isEmpty else {
            throw RecordingError.microphoneUnavailable
        }
    }
    
    // Setup audio session with error handling
    func setupAudioSession() throws {
        do {
            try audioSession.setCategory(.playAndRecord, mode: .default, options: [.defaultToSpeaker])
            try audioSession.setActive(true)
        } catch {
            recordingError = .audioSessionSetupFailed
            throw RecordingError.audioSessionSetupFailed
        }
    }
    
    // Start recording with validation
    func startRecording() throws {
        // Validate before starting
        try validateMicrophoneAvailability()
        
        // Prevent starting if already recording
        guard !isRecording else {
            throw RecordingError.invalidRecordingState
        }
        
        do {
            // Create recording URL
            guard let recordingURL = createRecordingURL() else {
                throw RecordingError.fileSystemError
            }
            self.recordingURL = recordingURL
            
            // Audio settings
            let settings: [String: Any] = [
                AVFormatIDKey: Int(kAudioFormatMPEG4AAC),
                AVSampleRateKey: 44100.0,
                AVNumberOfChannelsKey: 1,
                AVEncoderAudioQualityKey: AVAudioQuality.high.rawValue
            ]
            
            // Setup and start recording
            try setupAudioSession()
            audioRecorder = try AVAudioRecorder(url: recordingURL, settings: settings)
            audioRecorder?.delegate = self
            
            guard audioRecorder?.record() == true else {
                throw RecordingError.recordingStartFailed
            }
            
            isRecording = true
            recordingError = nil
            
        } catch let error as RecordingError {
            recordingError = error
            throw error
        } catch {
            recordingError = .recordingStartFailed
            throw RecordingError.recordingStartFailed
        }
    }
    
    // Stop recording with validation
    func stopRecording() throws -> URL {
        guard isRecording else {
            throw RecordingError.invalidRecordingState
        }
        
        audioRecorder?.stop()
        isRecording = false
        
        // Deactivate audio session
        do {
            try audioSession.setActive(false)
        } catch {
            // Log but don't throw - recording is already saved
            print("Warning: Failed to deactivate audio session")
        }
        
        guard let url = recordingURL else {
            throw RecordingError.recordingStopFailed
        }
        
        // Validate file exists
        guard FileManager.default.fileExists(atPath: url.path) else {
            throw RecordingError.fileSystemError
        }
        
        return url
    }
    
    // Create recording URL with error handling
    private func createRecordingURL() -> URL? {
        let fileName = "recording_\(Date().timeIntervalSince1970).m4a"
        
        guard let documentsPath = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first else {
            return nil
        }
        
        return documentsPath.appendingPathComponent(fileName)
    }
    
    // Cancel recording (for cleanup)
    func cancelRecording() {
        if isRecording {
            audioRecorder?.stop()
            isRecording = false
            
            // Delete the file if it exists
            if let url = recordingURL {
                try? FileManager.default.removeItem(at: url)
            }
            
            recordingURL = nil
            
            // Deactivate audio session
            try? audioSession.setActive(false)
        }
    }
}

// AVAudioRecorderDelegate
extension AudioRecordingService: AVAudioRecorderDelegate {
    func audioRecorderDidFinishRecording(_ recorder: AVAudioRecorder, successfully flag: Bool) {
        if !flag {
            isRecording = false
            recordingError = .recordingStopFailed
        }
    }
    
    func audioRecorderEncodeErrorDidOccur(_ recorder: AVAudioRecorder, error: Error?) {
        isRecording = false
        recordingError = .recordingStartFailed
    }
}
