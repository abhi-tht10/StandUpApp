//
//  ContentView.swift
//  StandUpApp
//
//  Created by Abhiram Thotkura on 1/1/26.
//

import SwiftUI

/// Main timer view displaying the countdown and controls
struct ContentView: View {
    @EnvironmentObject private var viewModel: TimerViewModel

    var body: some View {
        VStack(spacing: 0) {
            // Timer display section
            timerSection
                .padding(.top, 40)
                .padding(.bottom, 32)

            // Controls section
            TimerControlsView(viewModel: viewModel)
                .padding(.bottom, 28)

            Divider()
                .padding(.horizontal, 24)

            // Interval presets section
            VStack(spacing: 12) {
                Text("Set Timer")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(.secondary)

                IntervalPresetsView(viewModel: viewModel)
            }
            .padding(.vertical, 20)

            Spacer()
        }
        .frame(width: 320, height: 420)
        .background(Color(nsColor: .windowBackgroundColor))
    }

    /// Timer display with progress ring
    private var timerSection: some View {
        ZStack {
            // Progress ring
            ProgressRingView(
                progress: viewModel.progress,
                state: viewModel.timerState,
                lineWidth: 10
            )
            .frame(width: 180, height: 180)

            // Time display
            VStack(spacing: 4) {
                Text(viewModel.formattedTime)
                    .font(.system(size: 48, weight: .light, design: .rounded))
                    .monospacedDigit()
                    .foregroundStyle(.primary)

                Text(viewModel.timerState.description)
                    .font(.system(size: 13, weight: .medium))
                    .foregroundStyle(.secondary)
            }
        }
    }
}

#Preview {
    ContentView()
        .environmentObject(TimerViewModel())
}
