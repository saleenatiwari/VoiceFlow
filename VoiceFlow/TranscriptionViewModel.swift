import Foundation
import Speech
import Combine

class TranscriptionViewModel: ObservableObject {
    @Published var transcriptionState: TranscriptionState = .idle
    @Published var transcribedText: String = ""
    @Published var isAuthorized: Bool = false
    @Published var showAuthorizationAlert: Bool = false
    @Published var currentError: SpeechRecognitionError?
    @Published var showErrorAlert: Bool = false
    @Published var canRetry: Bool = false
    
    private let speechService = SpeechRecognitionService()
    private var currentAudioURL: URL?
    
    init() {
        // Request authorization immediately when ViewModel is created
        requestAuthorization()
    }
    
    // Request authorization
    func requestAuthorization() {
        speechService.requestAuthorization { [weak self] granted in
            self?.isAuthorized = granted
            if !granted {
                self?.showAuthorizationAlert = true
            }
        }
    }
    
    // Start live transcription
    func startLiveTranscription() {
        guard isAuthorized else {
            showAuthorizationAlert = true
            return
        }
        
        do {
            try speechService.startTranscribing()
            transcriptionState = .listening
            currentError = nil
            canRetry = false
            
            // Observe transcription updates
            NotificationCenter.default.addObserver(
                forName: NSNotification.Name("TranscriptionUpdated"),
                object: nil,
                queue: .main
            ) { [weak self] _ in
                if let result = self?.speechService.transcriptionResult {
                    self?.transcribedText = result.text
                    self?.transcriptionState = result.isFinal ? .completed : .transcribing
                }
            }
        } catch let error as SpeechRecognitionError {
            handleError(error)
        } catch {
            handleError(.unknown(error))
        }
    }
    
    // Stop live transcription
    func stopLiveTranscription() {
        speechService.stopTranscribing()
        transcriptionState = .completed
        NotificationCenter.default.removeObserver(self)
    }
    
    // Transcribe from audio file
    func transcribeAudioFile(url: URL) {
        currentAudioURL = url
        
        // Double check authorization before transcribing
        guard SFSpeechRecognizer.authorizationStatus() == .authorized else {
            handleError(.notAuthorized)
            showAuthorizationAlert = true
            return
        }
        
        transcriptionState = .transcribing
        currentError = nil
        canRetry = false
        
        speechService.transcribeAudioFile(url: url) { [weak self] result in
            DispatchQueue.main.async {
                switch result {
                case .success(let text):
                    self?.transcribedText = text
                    self?.transcriptionState = .completed
                    self?.currentError = nil
                    self?.canRetry = false
                    
                case .failure(let error):
                    self?.handleError(error)
                }
            }
        }
    }
    
    // Retry transcription
    func retryTranscription() {
        guard let url = currentAudioURL else {
            handleError(.audioFileNotFound)
            return
        }
        
        transcribeAudioFile(url: url)
    }
    
    // Handle errors
    private func handleError(_ error: SpeechRecognitionError) {
        currentError = error
        transcriptionState = .error(error.errorDescription ?? "Unknown error")
        showErrorAlert = true
        canRetry = error.isRecoverable
    }
    
    // Reset transcription
    func reset() {
        transcribedText = ""
        transcriptionState = .idle
        currentError = nil
        canRetry = false
        currentAudioURL = nil
    }
}
