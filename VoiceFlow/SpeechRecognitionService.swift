import Speech
import AVFoundation
import Combine

class SpeechRecognitionService: ObservableObject {
    @Published var transcriptionResult: TranscriptionResult?
    @Published var isAuthorized = false
    @Published var isListening = false
    @Published var currentError: SpeechRecognitionError?
    
    private let speechRecognizer = SFSpeechRecognizer(locale: Locale(identifier: "en-US"))
    private var recognitionRequest: SFSpeechAudioBufferRecognitionRequest?
    private var recognitionTask: SFSpeechRecognitionTask?
    private let audioEngine = AVAudioEngine()
    private var recognitionTimeout: Timer?
    
    // Check and request speech recognition authorization
    func requestAuthorization(completion: @escaping (Bool) -> Void) {
        SFSpeechRecognizer.requestAuthorization { authStatus in
            DispatchQueue.main.async {
                switch authStatus {
                case .authorized:
                    self.isAuthorized = true
                    self.currentError = nil
                    completion(true)
                case .denied, .restricted:
                    self.isAuthorized = false
                    self.currentError = .notAuthorized
                    completion(false)
                case .notDetermined:
                    self.isAuthorized = false
                    completion(false)
                @unknown default:
                    self.isAuthorized = false
                    self.currentError = .unknown(NSError(domain: "SpeechRecognition", code: -1))
                    completion(false)
                }
            }
        }
    }
    
    // Check if speech recognizer is available
    private func validateRecognizer() throws {
        guard let recognizer = speechRecognizer, recognizer.isAvailable else {
            throw SpeechRecognitionError.recognizerUnavailable
        }
        
        guard SFSpeechRecognizer.authorizationStatus() == .authorized else {
            throw SpeechRecognitionError.notAuthorized
        }
    }
    
    // Start real-time transcription
    func startTranscribing() throws {
        // Validate before starting
        try validateRecognizer()
        
        // Cancel any existing task
        if recognitionTask != nil {
            recognitionTask?.cancel()
            recognitionTask = nil
        }
        
        do {
            // Configure audio session
            let audioSession = AVAudioSession.sharedInstance()
            try audioSession.setCategory(.record, mode: .measurement, options: .duckOthers)
            try audioSession.setActive(true, options: .notifyOthersOnDeactivation)
        } catch {
            throw SpeechRecognitionError.audioEngineError
        }
        
        // Create recognition request
        recognitionRequest = SFSpeechAudioBufferRecognitionRequest()
        
        guard let recognitionRequest = recognitionRequest else {
            throw SpeechRecognitionError.audioEngineError
        }
        
        recognitionRequest.shouldReportPartialResults = true
        
        // Set timeout for recognition (60 seconds)
        startRecognitionTimeout()
        
        // Get audio input node
        let inputNode = audioEngine.inputNode
        
        // Start recognition task
        recognitionTask = speechRecognizer?.recognitionTask(with: recognitionRequest) { [weak self] result, error in
            guard let self = self else { return }
            
            var isFinal = false
            
            if let result = result {
                let transcribedText = result.bestTranscription.formattedString
                let confidence = result.bestTranscription.segments.first?.confidence ?? 0.0
                
                isFinal = result.isFinal
                
                DispatchQueue.main.async {
                    self.transcriptionResult = TranscriptionResult(
                        text: transcribedText,
                        confidence: confidence,
                        isFinal: isFinal
                    )
                    self.currentError = nil
                }
                
                // Reset timeout on successful result
                if !transcribedText.isEmpty {
                    self.resetRecognitionTimeout()
                }
            }
            
            if let error = error {
                DispatchQueue.main.async {
                    self.handleRecognitionError(error)
                }
            }
            
            if error != nil || isFinal {
                self.stopTranscribing()
            }
        }
        
        // Configure audio format and start recording
        let recordingFormat = inputNode.outputFormat(forBus: 0)
        
        do {
            inputNode.installTap(onBus: 0, bufferSize: 1024, format: recordingFormat) { [weak self] buffer, _ in
                self?.recognitionRequest?.append(buffer)
            }
            
            audioEngine.prepare()
            try audioEngine.start()
            
            isListening = true
            currentError = nil
            
        } catch {
            throw SpeechRecognitionError.audioEngineError
        }
    }
    
    // Stop transcription
    func stopTranscribing() {
        cancelRecognitionTimeout()
        
        audioEngine.stop()
        recognitionRequest?.endAudio()
        recognitionTask?.cancel()
        
        let inputNode = audioEngine.inputNode
        inputNode.removeTap(onBus: 0)
        
        isListening = false
    }
    
    // Transcribe from audio file with error handling
    func transcribeAudioFile(url: URL, completion: @escaping (Result<String, SpeechRecognitionError>) -> Void) {
        // Validate file exists
        guard FileManager.default.fileExists(atPath: url.path) else {
            completion(.failure(.audioFileNotFound))
            return
        }
        
        // Validate recognizer
        do {
            try validateRecognizer()
        } catch let error as SpeechRecognitionError {
            completion(.failure(error))
            return
        } catch {
            completion(.failure(.unknown(error)))
            return
        }
        
        guard let speechRecognizer = speechRecognizer else {
            completion(.failure(.recognizerUnavailable))
            return
        }
        
        let request = SFSpeechURLRecognitionRequest(url: url)
        request.shouldReportPartialResults = false
        
        // Set timeout for file transcription (120 seconds for longer files)
        let timeoutTimer = Timer.scheduledTimer(withTimeInterval: 120, repeats: false) { [weak self] _ in
            self?.recognitionTask?.cancel()
            completion(.failure(.timeout))
        }
        
        recognitionTask = speechRecognizer.recognitionTask(with: request) { [weak self] result, error in
            timeoutTimer.invalidate()
            
            DispatchQueue.main.async {
                if let error = error {
                    let nsError = error as NSError
                    
                    // Check for specific error types
                    if nsError.domain == "kAFAssistantErrorDomain" {
                        if nsError.code == 1110 || nsError.code == 300 {
                            // No speech detected
                            completion(.failure(.noSpeechDetected))
                        } else if nsError.code == 1107 {
                            // Network error
                            completion(.failure(.networkUnavailable))
                        } else {
                            completion(.failure(.recognitionFailed))
                        }
                    } else {
                        completion(.failure(.unknown(error)))
                    }
                    
                    self?.currentError = .recognitionFailed
                    return
                }
                
                if let result = result, result.isFinal {
                    let transcription = result.bestTranscription.formattedString
                    
                    // Check if transcription is empty
                    if transcription.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                        completion(.failure(.noSpeechDetected))
                        self?.currentError = .noSpeechDetected
                    } else {
                        completion(.success(transcription))
                        self?.currentError = nil
                    }
                }
            }
        }
    }
    
    // Handle recognition errors
    private func handleRecognitionError(_ error: Error) {
        let nsError = error as NSError
        
        if nsError.domain == "kAFAssistantErrorDomain" {
            switch nsError.code {
            case 1110, 300:
                currentError = .noSpeechDetected
            case 1107:
                currentError = .networkUnavailable
            default:
                currentError = .recognitionFailed
            }
        } else {
            currentError = .unknown(error)
        }
    }
    
    // Timeout management
    private func startRecognitionTimeout() {
        cancelRecognitionTimeout()
        recognitionTimeout = Timer.scheduledTimer(withTimeInterval: 60, repeats: false) { [weak self] _ in
            self?.currentError = .timeout
            self?.stopTranscribing()
        }
    }
    
    private func resetRecognitionTimeout() {
        startRecognitionTimeout()
    }
    
    private func cancelRecognitionTimeout() {
        recognitionTimeout?.invalidate()
        recognitionTimeout = nil
    }
}
