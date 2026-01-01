//
//  StandUpAppApp.swift
//  StandUpApp
//
//  Created by Abhiram Thotkura on 1/1/26.
//

import SwiftUI

@main
struct StandUpAppApp: App {
    @StateObject private var viewModel = TimerViewModel()

    var body: some Scene {
        // Main window
        WindowGroup(id: "main") {
            ContentView()
                .environmentObject(viewModel)
        }
        .windowStyle(.hiddenTitleBar)
        .windowResizability(.contentSize)
        .defaultPosition(.center)

        // Menu bar extra
        MenuBarExtra {
            MenuBarView()
                .environmentObject(viewModel)
        } label: {
            Label("Stand Up", systemImage: "figure.stand")
        }
        .menuBarExtraStyle(.window)
    }
}
