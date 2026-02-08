import SwiftUI

struct LiveTranscriptionView: View {
    let transcript: String
    let isActive: Bool
    
    @State private var showCursor = true
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Header
            HStack {
                Image(systemName: "text.bubble.fill")
                    .foregroundColor(isActive ? .blue : .gray)
                
                Text("Live Transcript")
                    .font(.caption)
                    .foregroundColor(.secondary)
                
                if isActive {
                    // Pulsing indicator
                    Circle()
                        .fill(Color.red)
                        .frame(width: 8, height: 8)
                        .opacity(showCursor ? 1.0 : 0.3)
                        .animation(.easeInOut(duration: 0.8).repeatForever(autoreverses: true), value: showCursor)
                }
                
                Spacer()
            }
            
            // Transcript display
            ScrollView {
                ScrollViewReader { proxy in
                    VStack(alignment: .leading, spacing: 8) {
                        if transcript.isEmpty && isActive {
                            Text("Speak to see your words here...")
                                .font(.body)
                                .foregroundColor(.secondary)
                                .italic()
                        } else if transcript.isEmpty && !isActive {
                            Text("Enable live transcription to see your words in real-time")
                                .font(.body)
                                .foregroundColor(.secondary)
                                .italic()
                        } else {
                            Text(transcript)
                                .font(.body)
                                .foregroundColor(.primary)
                                .id("transcript")
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding()
                    .onChange(of: transcript) { _, _ in
                        // Auto-scroll to bottom when new text appears
                        withAnimation {
                            proxy.scrollTo("transcript", anchor: .bottom)
                        }
                    }
                }
            }
            .frame(maxHeight: 200)
            .background(Color(.systemGray6))
            .cornerRadius(12)
        }
        .padding(.horizontal)
        .onAppear {
            showCursor = true
        }
    }
}

#Preview("Active with Text") {
    LiveTranscriptionView(
        transcript: "This is a live transcription of what you're saying right now. It updates in real-time as you speak.",
        isActive: true
    )
}

#Preview("Active Empty") {
    LiveTranscriptionView(transcript: "", isActive: true)
}

#Preview("Inactive") {
    LiveTranscriptionView(transcript: "", isActive: false)
}



//
//  LiveTranscriptionView.swift
//  VoiceFlow
//
//  Created by Saleena Tiwari on 08.02.26.
//

