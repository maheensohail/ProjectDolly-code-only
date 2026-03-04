//
//  ProjectDollyApp.swift
//  Project Dolly
//
//  Created by Gabe Alves on 10/10/25.
//

import SwiftUI

@main
struct ProjectDollyApp: App {
    @StateObject private var appState = IGAppState()
    var body: some Scene {
        WindowGroup {
            RootTabView()
                .environmentObject(appState)
                .igNavigationBarStyle()
        }
    }
}

#Preview {
    RootTabView()
        .environmentObject(IGAppState())
        .igNavigationBarStyle()
}
