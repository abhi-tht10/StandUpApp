//
//  TimerControlsView.swift
//  StandUpApp
//

import SwiftUI

/// Control buttons for the timer (play/pause, reset)
struct TimerControlsView: View {
    @ObservedObject var viewModel: TimerViewModel

    var body: some View {
        HStack(spacing: 24) {
            // Play/Pause button
            ControlButton(
                icon: viewModel.isRunning ? "pause.fill" : "play.fill",
                label: viewModel.isRunning ? "Pause" : (viewModel.isPaused ? "Resume" : "Start"),
                color: viewModel.isRunning ? .orange : Color(red: 0.35, green: 0.78, blue: 0.62)
            ) {
                viewModel.togglePause()
            }

            // Reset button
            ControlButton(
                icon: "arrow.counterclockwise",
                label: "Reset",
                color: .gray
            ) {
                viewModel.reset()
            }
        }
    }
}

/// Individual control button with icon and label
struct ControlButton: View {
    let icon: String
    let label: String
    let color: Color
    let action: () -> Void

    @State private var isHovered = false

    var body: some View {
        Button(action: action) {
            VStack(spacing: 8) {
                Image(systemName: icon)
                    .font(.system(size: 24, weight: .semibold))
                    .foregroundStyle(color)

                Text(label)
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(.secondary)
            }
            .frame(width: 80, height: 70)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(Color(nsColor: .controlBackgroundColor))
                    .shadow(
                        color: .black.opacity(isHovered ? 0.15 : 0.08),
                        radius: isHovered ? 8 : 4,
                        y: isHovered ? 4 : 2
                    )
            )
            .scaleEffect(isHovered ? 1.02 : 1.0)
        }
        .buttonStyle(.plain)
        .onHover { hovering in
            withAnimation(.easeInOut(duration: 0.15)) {
                isHovered = hovering
            }
        }
    }
}

/// Interval preset buttons
struct IntervalPresetsView: View {
    @ObservedObject var viewModel: TimerViewModel

    private let presets = TimerConfiguration.presets

    var body: some View {
        HStack(spacing: 12) {
            ForEach(presets.prefix(4), id: \.self) { minutes in
                PresetButton(
                    minutes: minutes,
                    isSelected: viewModel.configuration.intervalMinutes == minutes,
                    isEnabled: viewModel.timerState == .idle || viewModel.timerState == .completed
                ) {
                    viewModel.setInterval(minutes: minutes)
                }
            }
        }
    }
}

/// Individual preset button
struct PresetButton: View {
    let minutes: Int
    let isSelected: Bool
    let isEnabled: Bool
    let action: () -> Void

    @State private var isHovered = false

    private var buttonColor: Color {
        if isSelected {
            return Color(red: 0.35, green: 0.78, blue: 0.62)
        }
        return Color(nsColor: .controlBackgroundColor)
    }

    var body: some View {
        Button(action: action) {
            Text("\(minutes)m")
                .font(.system(size: 14, weight: isSelected ? .semibold : .medium))
                .foregroundStyle(isSelected ? .white : .primary)
                .frame(width: 50, height: 36)
                .background(
                    RoundedRectangle(cornerRadius: 10)
                        .fill(buttonColor)
                        .shadow(
                            color: .black.opacity(0.08),
                            radius: 2,
                            y: 1
                        )
                )
                .scaleEffect(isHovered && isEnabled ? 1.05 : 1.0)
        }
        .buttonStyle(.plain)
        .disabled(!isEnabled)
        .opacity(isEnabled ? 1 : 0.5)
        .onHover { hovering in
            withAnimation(.easeInOut(duration: 0.15)) {
                isHovered = hovering
            }
        }
    }
}

#Preview {
    VStack(spacing: 30) {
        TimerControlsView(viewModel: TimerViewModel())
        IntervalPresetsView(viewModel: TimerViewModel())
    }
    .padding(40)
    .frame(width: 320)
}
