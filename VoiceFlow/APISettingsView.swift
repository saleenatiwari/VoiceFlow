import SwiftUI

struct APISettingsView: View {
    @Environment(\.dismiss) var dismiss
    @State private var apiKey: String = ""
    @State private var showingSaveConfirmation = false
    @State private var hasExistingKey = false
    
    var body: some View {
        NavigationView {
            Form {
                Section {
                    Text("To use AI features, you need an Anthropic API key.")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                    
                    Link("Get API Key from Anthropic", destination: URL(string: "https://console.anthropic.com")!)
                        .font(.subheadline)
                } header: {
                    Text("About")
                }
                
                Section {
                    if hasExistingKey {
                        HStack {
                            Text("API Key")
                            Spacer()
                            Text("••••••••")
                                .foregroundColor(.secondary)
                        }
                        
                        Button("Update API Key") {
                            hasExistingKey = false
                        }
                        .foregroundColor(.blue)
                        
                        Button("Remove API Key", role: .destructive) {
                            removeAPIKey()
                        }
                    } else {
                        SecureField("Enter API Key", text: $apiKey)
                            .textContentType(.password)
                            .autocapitalization(.none)
                        
                        Button("Save API Key") {
                            saveAPIKey()
                        }
                        .disabled(apiKey.isEmpty)
                    }
                } header: {
                    Text("API Configuration")
                } footer: {
                    Text("Your API key is stored securely in the device keychain and never shared.")
                        .font(.caption)
                }
                
                Section {
                    HStack {
                        Text("Model")
                        Spacer()
                        Text(APIConfiguration.anthropicModel)
                            .foregroundColor(.secondary)
                    }
                    
                    HStack {
                        Text("Max Tokens")
                        Spacer()
                        Text("\(APIConfiguration.maxTokens)")
                            .foregroundColor(.secondary)
                    }
                } header: {
                    Text("API Settings")
                }
            }
            .navigationTitle("AI Settings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
            .alert("API Key Saved", isPresented: $showingSaveConfirmation) {
                Button("OK", role: .cancel) { }
            } message: {
                Text("Your API key has been saved securely.")
            }
        }
        .onAppear {
            checkForExistingKey()
        }
    }
    
    private func checkForExistingKey() {
        hasExistingKey = APIKeyManager.shared.hasAPIKey()
    }
    
    private func saveAPIKey() {
        let success = APIKeyManager.shared.saveAPIKey(apiKey)
        if success {
            showingSaveConfirmation = true
            hasExistingKey = true
            apiKey = ""
        }
    }
    
    private func removeAPIKey() {
        _ = APIKeyManager.shared.deleteAPIKey()
        hasExistingKey = false
    }
}

#Preview {
    APISettingsView()
}




//
//  APISettingsView.swift
//  VoiceFlow
//
//  Created by Saleena Tiwari on 08.02.26.
//

