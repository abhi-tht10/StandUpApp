//
//  MenuBarView.swift
//  StandUpApp
//

import SwiftUI

/// Compact menu bar popover view
struct MenuBarView: View {
    @EnvironmentObject private var viewModel: TimerViewModel
    @Environment(\.openWindow) private var openWindow

    var body: some View {
        VStack(spacing: 16) {
            // Mini progress ring with time
            ZStack {
                ProgressRingView(
                    progress: viewModel.progress,
                    state: viewModel.timerState,
                    lineWidth: 6
                )
                .frame(width: 80, height: 80)

                Text(viewModel.formattedTime)
                    .font(.system(size: 18, weight: .medium, design: .rounded))
                    .monospacedDigit()
            }

            // State label
            Text(viewModel.timerState.description)
                .font(.system(size: 12, weight: .medium))
                .foregroundStyle(.secondary)

            Divider()

            // Quick controls
            HStack(spacing: 16) {
                Button {
                    viewModel.togglePause()
                } label: {
                    Label(
                        viewModel.isRunning ? "Pause" : (viewModel.isPaused ? "Resume" : "Start"),
                        systemImage: viewModel.isRunning ? "pause.fill" : "play.fill"
                    )
                }
                .buttonStyle(.borderedProminent)
                .tint(viewModel.isRunning ? .orange : Color(red: 0.35, green: 0.78, blue: 0.62))

                Button {
                    viewModel.reset()
                } label: {
                    Label("Reset", systemImage: "arrow.counterclockwise")
                }
                .buttonStyle(.bordered)
            }

            Divider()

            // Open main window
            Button {
                openWindow(id: "main")
                NSApp.activate(ignoringOtherApps: true)
            } label: {
                Text("Open Stand Up")
            }
            .buttonStyle(.link)

            // Quit button
            Button {
                NSApp.terminate(nil)
            } label: {
                Text("Quit")
                    .foregroundStyle(.secondary)
            }
            .buttonStyle(.link)
        }
        .padding(16)
        .frame(width: 180)
    }
}

#Preview {
    MenuBarView()
        .environmentObject(TimerViewModel())
}
