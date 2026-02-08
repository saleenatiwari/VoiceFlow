import SwiftUI

struct MainInterfaceView: View {
    @StateObject private var viewModel = MainInterfaceViewModel()
    @State private var showTranscription = false
    @State private var showSettings = false

    
    var body: some View {
        ZStack {
            VStack(spacing: 20) {
                // App title
                Text("Voiceflow")
                    .font(.system(size: 36, weight: .bold))
                    .padding(.top, 40)
                
                // Add settings button in top right
                .toolbar {
                    ToolbarItem(placement: .navigationBarTrailing) {
                        Button(action: { showSettings = true }) {
                            Image(systemName: "gear")
                        }
                    }
                }
                
                // Live transcription toggle
                if viewModel.recordingState == .idle || viewModel.recordingState == .completed {
                    Toggle("Live Transcription", isOn: $viewModel.liveTranscriptionEnabled)
                        .padding(.horizontal, 40)
                        .tint(.blue)
                }
                
                Spacer()
                
                // Live transcript display (shown while recording)
                if viewModel.isRecording() {
                    LiveTranscriptionView(
                        transcript: viewModel.liveTranscript,
                        isActive: viewModel.recordingState == .recordingWithTranscription
                    )
                    .transition(.move(edge: .top).combined(with: .opacity))
                }
                
                // Status display
                StatusDisplay(
                    state: viewModel.recordingState,
                    duration: viewModel.formattedDuration()
                )
                
                Spacer()
                
                // Record button
                RecordButton(
                    isRecording: viewModel.isRecording(),
                    action: {
                        if viewModel.canStopRecording() {
                            viewModel.stopRecording()
                        } else if viewModel.canStartRecording() {
                            viewModel.startRecording()
                        }
                    }
                )
                .disabled(!viewModel.canStartRecording() && !viewModel.canStopRecording())
                
                // Cancel button (shown while recording)
                if viewModel.isRecording() {
                    Button("Cancel Recording") {
                        viewModel.cancelRecording()
                    }
                    .foregroundColor(.red)
                    .padding(.top, 10)
                }
                
                // Action buttons (for completed state)
                if viewModel.recordingState == .completed {
                    HStack(spacing: 20) {
                        Button("Discard") {
                            viewModel.resetRecording()
                        }
                        .buttonStyle(.bordered)
                        .tint(.red)
                        
                        Button("New Recording") {
                            viewModel.resetRecording()
                        }
                        .buttonStyle(.bordered)
                        
                        Button("View Transcript") {
                            showTranscription = true
                        }
                        .buttonStyle(.borderedProminent)
                    }
                    .padding(.top, 20)
                    
                    // Show preview of live transcript if available
                    if let liveTranscript = viewModel.currentSession?.liveTranscript, !liveTranscript.isEmpty {
                        Text("Preview: \(liveTranscript.prefix(100))...")
                            .font(.caption)
                            .foregroundColor(.secondary)
                            .padding(.horizontal, 40)
                            .padding(.top, 8)
                            .lineLimit(2)
                    }
                }
                
                Spacer()
            }
            .padding()
            .animation(.easeInOut(duration: 0.3), value: viewModel.recordingState)
            .alert("Recording Error", isPresented: $viewModel.showErrorAlert) {
                Button("OK", role: .cancel) {
                    viewModel.showErrorAlert = false
                }
            } message: {
                if let errorMessage = viewModel.errorMessage {
                    Text(errorMessage)
                }
            }
            
            // Transcription overlay
            if showTranscription {
                Color.black.opacity(0.4)
                    .edgesIgnoringSafeArea(.all)
                    .onTapGesture {
                        showTranscription = false
                    }
                
                TranscriptionView(
                    audioURL: viewModel.currentSession?.audioURL,
                    onDismiss: {
                        showTranscription = false
                    }
                )
                .frame(maxHeight: 600)
                .background(Color(.systemBackground))
                .cornerRadius(20)
                .padding()
                .shadow(radius: 20)
            }
        }
        .sheet(isPresented: $showSettings) {
            APISettingsView()
        }
    }
}

#Preview {
    MainInterfaceView()
}
