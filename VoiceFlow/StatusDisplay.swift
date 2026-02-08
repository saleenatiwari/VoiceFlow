import SwiftUI

struct StatusDisplay: View {
    let state: RecordingState
    let duration: String
    
    @State private var isAnimating = false
    
    var body: some View {
        VStack(spacing: 12) {
            // Status icon with rotation animation
            Image(systemName: statusIcon)
                .font(.system(size: 40))
                .foregroundColor(statusColor)
                .rotationEffect(.degrees(isAnimating && isRecordingState ? 360 : 0))
                .animation(
                    isRecordingState ?
                        Animation.linear(duration: 2).repeatForever(autoreverses: false) : .default,
                    value: isAnimating
                )
                .onAppear {
                    if isRecordingState {
                        isAnimating = true
                    }
                }
                .onChange(of: state) { _, newValue in
                    isAnimating = isRecordingState
                }
            
            // Status text
            Text(statusText)
                .font(.headline)
                .foregroundColor(statusColor)
            
            // Waveform animation (only when recording)
            if isRecordingState {
                RecordingWaveform(isRecording: true)
                    .padding(.vertical, 8)
            }
            
            // Duration display (only when recording)
            if isRecordingState {
                Text(duration)
                    .font(.system(size: 48, weight: .thin, design: .monospaced))
                    .foregroundColor(.primary)
                    .transition(.scale.combined(with: .opacity))
            }
        }
        .padding()
        .animation(.easeInOut(duration: 0.3), value: state)
    }
    
    
    
    
    // Helper to check if we're in any recording state
    private var isRecordingState: Bool {
        state == .recording || state == .recordingWithTranscription
    }
    
    // Computed properties for different states
    private var statusIcon: String {
        switch state {
        case .idle:
            return "mic.fill"
        case .recording:
            return "waveform"
        case .recordingWithTranscription:
            return "text.bubble"
        case .paused:
            return "pause.circle.fill"
        case .processing:
            return "hourglass"
        case .completed:
            return "checkmark.circle.fill"
        }
    }

    private var statusText: String {
        switch state {
        case .idle:
            return "Ready to Record"
        case .recording:
            return "Recording..."
        case .recordingWithTranscription:
            return "Recording with Live Transcript"
        case .paused:
            return "Paused"
        case .processing:
            return "Processing..."
        case .completed:
            return "Recording Complete"
        }
    }

    private var statusColor: Color {
        switch state {
        case .idle:
            return .blue
        case .recording, .recordingWithTranscription:
            return .red
        case .paused:
            return .orange
        case .processing:
            return .yellow
        case .completed:
            return .green
        }
    }
}

#Preview("Idle") {
    StatusDisplay(state: .idle, duration: "00:00.0")
}

#Preview("Recording") {
    StatusDisplay(state: .recording, duration: "01:23.5")
}

#Preview("Recording with Transcription") {
    StatusDisplay(state: .recordingWithTranscription, duration: "01:23.5")
}

#Preview("Completed") {
    StatusDisplay(state: .completed, duration: "02:45.3")
}
