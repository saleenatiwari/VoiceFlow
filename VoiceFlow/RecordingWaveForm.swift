import SwiftUI

struct RecordingWaveform: View {
    @State private var animationAmount: CGFloat = 1.0
    let isRecording: Bool
    
    var body: some View {
        HStack(spacing: 4) {
            ForEach(0..<5) { index in
                RoundedRectangle(cornerRadius: 3)
                    .fill(isRecording ? Color.red : Color.gray.opacity(0.3))
                    .frame(width: 4, height: waveHeight(for: index))
                    .animation(
                        isRecording ?
                            Animation.easeInOut(duration: 0.5)
                                .repeatForever(autoreverses: true)
                                .delay(Double(index) * 0.1)
                            : .default,
                        value: isRecording
                    )
            }
        }
    }
    
    private func waveHeight(for index: Int) -> CGFloat {
        if !isRecording {
            return 20
        }
        
        let heights: [CGFloat] = [30, 50, 40, 60, 35]
        return heights[index]
    }
}

#Preview("Recording") {
    RecordingWaveform(isRecording: true)
}

#Preview("Not Recording") {
    RecordingWaveform(isRecording: false)
}




//
//  RecordingWaveForm.swift
//  VoiceFlow
//
//  Created by Saleena Tiwari on 08.02.26.
//
