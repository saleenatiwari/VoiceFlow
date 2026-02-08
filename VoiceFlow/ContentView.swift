//
//  ContentView.swift
//  VoiceFlow
//
//  Created by Saleena Tiwari on 31.01.26.
//

import SwiftUI

struct ContentView: View {
    @StateObject private var permissionManager = PermissionManager.shared
    
    var body: some View {
        Group {
            if permissionManager.hasPermission {
                // Main app interface - NOW USING MainInterfaceView
                MainInterfaceView()
            } else {
                // Show permission request screen
                PermissionRequestView()
            }
        }
        .onAppear {
            permissionManager.checkPermission()
        }
    }
}

#Preview {
    ContentView()
}

#if DEBUG
struct ContentView_Previews: PreviewProvider {
    static var previews: some View {
        ContentView()
    }
}
#endif


