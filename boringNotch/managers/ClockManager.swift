//
//  ClockManager.swift
//  boringNotch
//
//  Created by malte on 18.10.25.
//

import Foundation
import SwiftUI

enum TimerType {
    case stopwatch
    case countdown
}

struct TimerState {
    var type: TimerType
    var startTime: Date
    var duration: TimeInterval
    var isRunning: Bool
    var accumulatedTime: TimeInterval
}

class ClockManager: ObservableObject {
    @Published var timers: [UUID: TimerState] = [:]
    private var updateTimer: Timer?

    init() {
        updateTimer = Timer.scheduledTimer(withTimeInterval: 0.1, repeats: true) { [weak self] _ in
            self?.updateTimers()
        }
    }

    func startTimer(type: TimerType, duration: TimeInterval = 0) -> UUID {
        let id = UUID()
        let startTime = Date()
        timers[id] = TimerState(type: type, startTime: startTime, duration: duration, isRunning: true, accumulatedTime: 0)
        return id
    }

    func stopTimer(id: UUID) {
        guard var timer = timers[id], timer.isRunning else { return }
        timer.isRunning = false
        timer.accumulatedTime += Date().timeIntervalSince(timer.startTime)
        timers[id] = timer
    }

    func resumeTimer(id: UUID) {
        guard var timer = timers[id], !timer.isRunning else { return }
        timer.isRunning = true
        timer.startTime = Date()
        timers[id] = timer
    }

    func resetTimer(id: UUID) {
        guard var timer = timers[id] else { return }
        timer.isRunning = false
        timer.accumulatedTime = 0
        timers[id] = timer
    }

    func getTimeString(id: UUID) -> String {
        guard let timer = timers[id] else { return "00:00" }

        let elapsedTime: TimeInterval
        if timer.isRunning {
            elapsedTime = timer.accumulatedTime + Date().timeIntervalSince(timer.startTime)
        } else {
            elapsedTime = timer.accumulatedTime
        }

        switch timer.type {
        case .stopwatch:
            return formatTime(elapsedTime)
        case .countdown:
            let remainingTime = max(0, timer.duration - elapsedTime)
            return formatTime(remainingTime)
        }
    }

    private func updateTimers() {
        objectWillChange.send()
    }

    private func formatTime(_ time: TimeInterval) -> String {
        let minutes = Int(time) / 60 % 60
        let seconds = Int(time) % 60
        return String(format: "%02i:%02i", minutes, seconds)
    }

    deinit {
        updateTimer?.invalidate()
    }
}
