import SwiftUI

struct PermissionRequestView: View {
    @StateObject private var viewModel = PermissionRequestViewModel()
    
    var body: some View {
        VStack(spacing: 30) {
            // App Icon/Logo area
            Image(systemName: "mic.fill")
                .font(.system(size: 80))
                .foregroundColor(.blue)
            
            // Title
            Text("Welcome to Voiceflow")
                .font(.largeTitle)
                .fontWeight(.bold)
            
            // Description
            Text("Transform your spoken thoughts into written content. Voiceflow needs access to your microphone to record and transcribe your voice.")
                .font(.body)
                .multilineTextAlignment(.center)
                .padding(.horizontal)
            
            Spacer()
            
            // Permission button
            Button(action: {
                viewModel.requestPermission()
            }) {
                Text("Enable Microphone")
                    .font(.headline)
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.blue)
                    .cornerRadius(12)
            }
            .padding(.horizontal)
            
            // Settings button (shown if permission denied)
            if viewModel.showSettings {
                Button(action: {
                    viewModel.openSettings()
                }) {
                    Text("Open Settings")
                        .font(.subheadline)
                        .foregroundColor(.blue)
                }
            }
        }
        .padding()
    }
}





//
//  PermissionRequestView.swift
//  VoiceFlow
//
//  Created by Saleena Tiwari on 07.02.26.
//

