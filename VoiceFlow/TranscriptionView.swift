import SwiftUI
import Speech

struct TranscriptionView: View {
    @StateObject private var viewModel = TranscriptionViewModel()
    let audioURL: URL?
    let onDismiss: () -> Void
    
    var body: some View {
        VStack(spacing: 20) {
            // Header
            HStack {
                Text("Transcription")
                    .font(.title2)
                    .fontWeight(.bold)
                
                Spacer()
                
                Button(action: onDismiss) {
                    Image(systemName: "xmark.circle.fill")
                        .font(.title2)
                        .foregroundColor(.gray)
                }
            }
            .padding()
            
            // Status indicator
            HStack {
                statusIcon
                Text(statusText)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }
            .padding(.horizontal)
            
            // Error message (if any)
            if let error = viewModel.currentError {
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Image(systemName: "exclamationmark.triangle.fill")
                            .foregroundColor(.orange)
                        Text(error.errorDescription ?? "An error occurred")
                            .font(.subheadline)
                            .fontWeight(.semibold)
                    }
                    
                    if let suggestion = error.recoverySuggestion {
                        Text(suggestion)
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
                .padding()
                .background(Color.orange.opacity(0.1))
                .cornerRadius(8)
                .padding(.horizontal)
            }
            
            // Transcribed text display
            ScrollView {
                Text(viewModel.transcribedText.isEmpty ? "Transcription will appear here..." : viewModel.transcribedText)
                    .font(.body)
                    .foregroundColor(viewModel.transcribedText.isEmpty ? .secondary : .primary)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding()
            }
            .background(Color(.systemGray6))
            .cornerRadius(12)
            .padding(.horizontal)
            
            // Action buttons
            HStack(spacing: 15) {
                // Retry button (shown on recoverable errors)
                if viewModel.canRetry {
                    Button("Retry") {
                        viewModel.retryTranscription()
                    }
                    .buttonStyle(.bordered)
                    .tint(.orange)
                }
                
                // Copy and Share buttons (shown when transcription is successful)
                if viewModel.transcriptionState == .completed && !viewModel.transcribedText.isEmpty {
                    Button("Copy") {
                        UIPasteboard.general.string = viewModel.transcribedText
                    }
                    .buttonStyle(.bordered)
                    
                    Button("Share") {
                        shareText()
                    }
                    .buttonStyle(.bordered)
                }
                
                Button(viewModel.transcriptionState == .completed ? "Done" : "Cancel") {
                    onDismiss()
                }
                .buttonStyle(.borderedProminent)
            }
            .padding()
        }
        .onAppear {
            // First check if we need authorization
            let authStatus = SFSpeechRecognizer.authorizationStatus()
            
            if authStatus == .notDetermined {
                // Request authorization first
                viewModel.requestAuthorization()
                
                // Wait a moment for user to grant permission, then transcribe
                DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                    if let url = audioURL {
                        viewModel.transcribeAudioFile(url: url)
                    }
                }
            } else if authStatus == .authorized {
                // Already authorized, transcribe immediately
                if let url = audioURL {
                    viewModel.transcribeAudioFile(url: url)
                }
            } else {
                // Denied or restricted
                viewModel.showAuthorizationAlert = true
            }
        }
        .alert("Authorization Required", isPresented: $viewModel.showAuthorizationAlert) {
            Button("Settings") {
                if let settingsURL = URL(string: UIApplication.openSettingsURLString) {
                    UIApplication.shared.open(settingsURL)
                }
            }
            Button("Cancel", role: .cancel) { }
        } message: {
            Text("Please enable Speech Recognition in Settings to transcribe your recordings.")
        }
    }
    
    private var statusIcon: some View {
        Group {
            switch viewModel.transcriptionState {
            case .idle:
                Image(systemName: "mic.slash")
            case .listening:
                Image(systemName: "waveform")
            case .transcribing:
                ProgressView()
            case .completed:
                Image(systemName: "checkmark.circle.fill")
                    .foregroundColor(.green)
            case .error:
                Image(systemName: "exclamationmark.triangle.fill")
                    .foregroundColor(.red)
            }
        }
    }
    
    private var statusText: String {
        switch viewModel.transcriptionState {
        case .idle:
            return "Ready"
        case .listening:
            return "Listening..."
        case .transcribing:
            return "Transcribing..."
        case .completed:
            return "Complete"
        case .error(let message):
            return message
        }
    }
    
    private func shareText() {
        let activityVC = UIActivityViewController(
            activityItems: [viewModel.transcribedText],
            applicationActivities: nil
        )
        
        if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
           let window = windowScene.windows.first,
           let rootVC = window.rootViewController {
            rootVC.present(activityVC, animated: true)
        }
    }
}

#Preview {
    TranscriptionView(audioURL: nil, onDismiss: {})
}
