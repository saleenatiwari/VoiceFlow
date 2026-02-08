import Foundation
import UIKit
import AVFoundation
import Combine

class PermissionRequestViewModel: ObservableObject {
    @Published var showSettings = false
    
    private let permissionManager = PermissionManager.shared
    
    // Request microphone permission
    func requestPermission() {
        permissionManager.requestPermission { [weak self] granted in
            if !granted {
                self?.showSettings = true
            }
        }
    }
    
    // Open iOS Settings app
    func openSettings() {
        if let settingsURL = URL(string: UIApplication.openSettingsURLString) {
            UIApplication.shared.open(settingsURL)
        }
    }
}


//
//  Untitled.swift
//  VoiceFlow
//
//  Created by Saleena Tiwari on 07.02.26.
//


