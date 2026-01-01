//
//  TimerConfiguration.swift
//  StandUpApp
//

import Foundation

/// Represents the current state of the timer
enum TimerState: String, Codable {
    case idle       // Timer not started
    case running    // Timer actively counting down
    case paused     // Timer paused by user
    case completed  // Timer finished

    var description: String {
        switch self {
        case .idle: return "Ready"
        case .running: return "Running"
        case .paused: return "Paused"
        case .completed: return "Time to stand up!"
        }
    }
}

/// User configuration for the timer
struct TimerConfiguration: Codable, Equatable {
    var intervalMinutes: Int
    var soundEnabled: Bool
    var autoRestart: Bool

    static let `default` = TimerConfiguration(
        intervalMinutes: 30,
        soundEnabled: true,
        autoRestart: true
    )

    /// Preset interval options in minutes
    static let presets: [Int] = [15, 20, 30, 45, 60, 90]

    /// Interval in seconds
    var intervalSeconds: TimeInterval {
        TimeInterval(intervalMinutes * 60)
    }

    // MARK: - Persistence

    private static let userDefaultsKey = "timerConfiguration"

    static func load() -> TimerConfiguration {
        guard let data = UserDefaults.standard.data(forKey: userDefaultsKey),
              let config = try? JSONDecoder().decode(TimerConfiguration.self, from: data)
        else {
            return .default
        }
        return config
    }

    func save() {
        if let data = try? JSONEncoder().encode(self) {
            UserDefaults.standard.set(data, forKey: TimerConfiguration.userDefaultsKey)
        }
    }
}
