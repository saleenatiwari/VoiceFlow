import SwiftUI

struct RecordButton: View {
    let isRecording: Bool
    let action: () -> Void
    
    @State private var isPressed = false
    
    var body: some View {
        ZStack {
            // Pulsing animation (only when recording)
            if isRecording {
                PulsingCircle(isRecording: isRecording)
            }
            
            Button(action: {
                withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
                    isPressed = true
                }
                
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
                        isPressed = false
                    }
                }
                
                action()
            }) {
                ZStack {
                    // Outer circle
                    Circle()
                        .stroke(isRecording ? Color.red : Color.blue, lineWidth: 4)
                        .frame(width: 80, height: 80)
                    
                    // Inner circle/square
                    if isRecording {
                        RoundedRectangle(cornerRadius: 8)
                            .fill(Color.red)
                            .frame(width: 30, height: 30)
                    } else {
                        Circle()
                            .fill(Color.blue)
                            .frame(width: 60, height: 60)
                    }
                }
            }
            .scaleEffect(isPressed ? 0.9 : (isRecording ? 1.05 : 1.0))
            .animation(.spring(response: 0.3, dampingFraction: 0.6), value: isRecording)
            .animation(.spring(response: 0.3, dampingFraction: 0.6), value: isPressed)
        }
    }
}

#Preview("Not Recording") {
    RecordButton(isRecording: false, action: {})
}

#Preview("Recording") {
    RecordButton(isRecording: true, action: {})
}
