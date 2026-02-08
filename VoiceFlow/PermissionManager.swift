import Foundation
import Combine
import AVFoundation

class PermissionManager: ObservableObject {
    static let shared = PermissionManager()
    
    @Published var hasPermission: Bool = false
    
    private let audioService = AudioPermissionService()
    
    private init() {
        checkPermission()
    }
    
    // Check if microphone permission is granted
    func checkPermission() {
        hasPermission = audioService.isPermissionGranted()
    }
    
    // Request permission and update status
    func requestPermission(completion: @escaping (Bool) -> Void) {
        audioService.requestPermission { [weak self] granted in
            self?.hasPermission = granted  // This updates the UI
            completion(granted)
        }
    }
}


