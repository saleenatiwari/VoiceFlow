import AVFoundation

class AudioPermissionService {

    // Check current microphone permission status
    func checkPermissionStatus() -> Bool {
        return AVAudioApplication.shared.recordPermission == .granted
    }

    // Request microphone permission
    func requestPermission(completion: @escaping (Bool) -> Void) {
        AVAudioApplication.requestRecordPermission { granted in
            DispatchQueue.main.async {
                completion(granted)
            }
        }
    }

    // Check if permission is granted
    func isPermissionGranted() -> Bool {
        return AVAudioApplication.shared.recordPermission == .granted
    }
}


