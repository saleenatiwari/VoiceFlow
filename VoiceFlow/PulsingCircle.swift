import SwiftUI

struct PulsingCircle: View {
    @State private var isPulsing = false
    let isRecording: Bool
    
    var body: some View {
        ZStack {
            // Outer pulsing circle
            Circle()
                .stroke(isRecording ? Color.red.opacity(0.3) : Color.clear, lineWidth: 4)
                .frame(width: 100, height: 100)
                .scaleEffect(isPulsing ? 1.3 : 1.0)
                .opacity(isPulsing ? 0 : 1)
            
            // Middle pulsing circle
            Circle()
                .stroke(isRecording ? Color.red.opacity(0.5) : Color.clear, lineWidth: 3)
                .frame(width: 90, height: 90)
                .scaleEffect(isPulsing ? 1.2 : 1.0)
                .opacity(isPulsing ? 0.3 : 1)
        }
        .onChange(of: isRecording) { _, newValue in
            if newValue {
                withAnimation(Animation.easeOut(duration: 1.5).repeatForever(autoreverses: false)) {
                    isPulsing = true
                }
            } else {
                isPulsing = false
            }
        }
    }
}

#Preview("Pulsing") {
    PulsingCircle(isRecording: true)
}

#Preview("Not Pulsing") {
    PulsingCircle(isRecording: false)
}



//
//  PulsingCircle.swift
//  VoiceFlow
//
//  Created by Saleena Tiwari on 08.02.26.
//
