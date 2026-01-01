//
//  TimerViewModel.swift
//  StandUpApp
//

import Foundation
import Combine
import SwiftUI

/// Main view model managing the stand-up timer state and logic
@MainActor
class TimerViewModel: ObservableObject {
    // MARK: - Published State

    @Published private(set) var timerState: TimerState = .idle
    @Published private(set) var remainingTime: TimeInterval = 0
    @Published var configuration: TimerConfiguration {
        didSet {
            configuration.save()
            if timerState == .idle {
                remainingTime = configuration.intervalSeconds
            }
        }
    }

    // MARK: - Private Properties

    private var timer: AnyCancellable?
    private var startDate: Date?
    private var pausedElapsed: TimeInterval = 0
    private var appActiveObserver: Any?

    // MARK: - Computed Properties

    /// Progress from 0.0 (just started) to 1.0 (complete)
    var progress: Double {
        guard configuration.intervalSeconds > 0 else { return 0 }
        let elapsed = configuration.intervalSeconds - remainingTime
        return min(1.0, max(0.0, elapsed / configuration.intervalSeconds))
    }

    /// Formatted time string (MM:SS)
    var formattedTime: String {
        let totalSeconds = Int(remainingTime)
        let minutes = totalSeconds / 60
        let seconds = totalSeconds % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }

    /// Whether the timer is currently running
    var isRunning: Bool {
        timerState == .running
    }

    /// Whether the timer is paused
    var isPaused: Bool {
        timerState == .paused
    }

    /// Whether the timer can be started
    var canStart: Bool {
        timerState == .idle || timerState == .completed
    }

    // MARK: - Initialization

    init() {
        self.configuration = TimerConfiguration.load()
        self.remainingTime = configuration.intervalSeconds

        // Request notification permissions on init
        Task {
            await NotificationManager.shared.requestAuthorization()
        }
    }

    // MARK: - Timer Actions

    /// Start the timer from the beginning
    func start() {
        startDate = Date()
        pausedElapsed = 0
        remainingTime = configuration.intervalSeconds
        timerState = .running
        startTimerLoop()

        // Schedule background notification in case app goes to background
        NotificationManager.shared.scheduleStandUpReminder(in: configuration.intervalSeconds)
    }

    /// Pause the running timer
    func pause() {
        guard timerState == .running else { return }

        // Store elapsed time when pausing
        if let start = startDate {
            pausedElapsed += Date().timeIntervalSince(start)
        }
        startDate = nil
        timerState = .paused
        timer?.cancel()
        timer = nil

        // Cancel scheduled notification
        NotificationManager.shared.cancelPendingNotifications()
    }

    /// Resume a paused timer
    func resume() {
        guard timerState == .paused else { return }

        startDate = Date()
        timerState = .running
        startTimerLoop()

        // Reschedule notification for remaining time
        NotificationManager.shared.scheduleStandUpReminder(in: remainingTime)
    }

    /// Reset the timer to initial state
    func reset() {
        timer?.cancel()
        timer = nil
        startDate = nil
        pausedElapsed = 0
        remainingTime = configuration.intervalSeconds
        timerState = .idle

        NotificationManager.shared.cancelPendingNotifications()
    }

    /// Toggle between running and paused states
    func togglePause() {
        if isRunning {
            pause()
        } else if isPaused {
            resume()
        } else {
            start()
        }
    }

    /// Set a new interval in minutes
    func setInterval(minutes: Int) {
        configuration.intervalMinutes = minutes

        // If not running, update the displayed time
        if timerState == .idle || timerState == .completed {
            remainingTime = configuration.intervalSeconds
        }
    }

    // MARK: - Private Methods

    private func startTimerLoop() {
        timer?.cancel()

        timer = Timer.publish(every: 0.1, on: .main, in: .common)
            .autoconnect()
            .sink { [weak self] _ in
                self?.tick()
            }
    }

    private func tick() {
        recalculateRemainingTime()

        if remainingTime <= 0 {
            completeTimer()
        }
    }

    private func recalculateRemainingTime() {
        guard timerState == .running, let start = startDate else { return }

        let currentElapsed = pausedElapsed + Date().timeIntervalSince(start)
        remainingTime = max(0, configuration.intervalSeconds - currentElapsed)
    }

    private func completeTimer() {
        timer?.cancel()
        timer = nil
        timerState = .completed
        remainingTime = 0

        // Auto-restart if enabled
        if configuration.autoRestart {
            // Small delay before restarting
            DispatchQueue.main.asyncAfter(deadline: .now() + 3) { [weak self] in
                self?.start()
            }
        }
    }
}
