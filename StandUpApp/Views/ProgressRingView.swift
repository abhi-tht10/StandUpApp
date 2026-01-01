//
//  ProgressRingView.swift
//  StandUpApp
//

import SwiftUI

/// A circular progress ring that visualizes timer progress
struct ProgressRingView: View {
    let progress: Double
    let state: TimerState
    var lineWidth: CGFloat = 12

    /// Color based on timer state
    private var ringColor: Color {
        switch state {
        case .idle:
            return .gray.opacity(0.4)
        case .running:
            return Color(red: 0.35, green: 0.78, blue: 0.62) // Teal green
        case .paused:
            return .orange
        case .completed:
            return Color(red: 0.95, green: 0.65, blue: 0.35) // Warm orange
        }
    }

    /// Background ring color
    private var backgroundRingColor: Color {
        Color.gray.opacity(0.15)
    }

    var body: some View {
        ZStack {
            // Background ring
            Circle()
                .stroke(backgroundRingColor, lineWidth: lineWidth)

            // Progress ring
            Circle()
                .trim(from: 0, to: progress)
                .stroke(
                    ringColor,
                    style: StrokeStyle(
                        lineWidth: lineWidth,
                        lineCap: .round
                    )
                )
                .rotationEffect(.degrees(-90))
                .animation(.easeInOut(duration: 0.2), value: progress)

            // Glow effect for running state
            if state == .running {
                Circle()
                    .trim(from: 0, to: progress)
                    .stroke(
                        ringColor.opacity(0.3),
                        style: StrokeStyle(
                            lineWidth: lineWidth + 8,
                            lineCap: .round
                        )
                    )
                    .rotationEffect(.degrees(-90))
                    .blur(radius: 4)
                    .animation(.easeInOut(duration: 0.2), value: progress)
            }
        }
    }
}

#Preview {
    VStack(spacing: 40) {
        ProgressRingView(progress: 0.3, state: .running)
            .frame(width: 200, height: 200)

        ProgressRingView(progress: 0.6, state: .paused)
            .frame(width: 200, height: 200)

        ProgressRingView(progress: 1.0, state: .completed)
            .frame(width: 200, height: 200)
    }
    .padding()
}
