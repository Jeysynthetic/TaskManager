//
//  TaskManagerApp.swift
//  TaskManager
//
//  Created by Guillermo Sarmiento on 17/2/26.
//

import SwiftUI

@main
struct TaskManagerApp: App {
    
    @StateObject var authViewModel = AuthViewModel()
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(authViewModel)
        }
    }
}
