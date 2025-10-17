//
//  TimerMode.swift
//  boringNotch
//
//  Created by malte on 17.10.25.
//


import Foundation
import SwiftUI

enum TimerMode {
    case stopped
    case running
    case paused
}

enum TimerType {
    case countdown
    case stopwatch
}


class TimerViewModel: ObservableObject {
    var timer: Timer?
    @Published var isTimerRunning = false
    @Published var defaultCountdownDuration: TimeInterval = 60 * 5 // Default to 5 minutes
    @Published var initialCountdownDuration: TimeInterval = 60 * 5 // Initialize with default
    @Published var countdownTime: TimeInterval = 60 * 5
    @Published var countdownEndDate: Date?
    @Published var timerStartDate: Date?
    @Published var timerDuration: TimeInterval = 0
    @Published var elapsedTime: TimeInterval = 0
    @Published var timerMode: TimerMode = .stopped
    @Published var timerType: TimerType = .countdown
    @Published var timerText: String = "00:00"
    @Published var timerTextShort: String = "00:00"
    @Published var timerColor: Color = .white
    @Published var timerFont: Font = .system(size: 12, weight: .medium, design: .rounded)
    @Published var timerAlignment: Alignment = .center
    @Published var timerPadding: EdgeInsets = EdgeInsets(top: 0, leading: 0, bottom: 0, trailing: 0)
    @Published var timerOffset: CGSize = .zero
    @Published var timerBlur: CGFloat = 0
    @Published var timerOpacity: Double = 1
    @Published var timerRotation: Angle = .zero
    @Published var timerScale: CGFloat = 1
    @Published var timerAnimation: Animation = .default
    @Published var timerAnimationDelay: Double = 0
    @Published var timerAnimationDuration: Double = 0
    @Published var timerAnimationRepeatCount: Int = 0
    @Published var timerAnimationRepeatForever: Bool = false
    @Published var timerAnimationAutoreverses: Bool = false
    @Published var timerAnimationSpeed: Double = 1
    @Published var timerAnimationOffset: CGSize = .zero
    @Published var timerAnimationScale: CGFloat = 1
    @Published var timerAnimationRotation: Angle = .zero
    @Published var timerAnimationOpacity: Double = 1
    @Published var timerAnimationBlur: CGFloat = 0
    @Published var timerAnimationColor: Color = .white
    @Published var timerAnimationFont: Font = .system(size: 12, weight: .medium, design: .rounded)
    @Published var timerAnimationAlignment: Alignment = .center
    @Published var timerAnimationPadding: EdgeInsets = EdgeInsets(top: 0, leading: 0, bottom: 0, trailing: 0)

    init() {
    }

    func setupTimer() {
        timer = Timer.scheduledTimer(withTimeInterval: 0.01, repeats: true) { [weak self] _ in
            self?.updateTimer()
        }
    }

    func startCountdown(duration: TimeInterval) {
        resetTimer() // Reset any existing timer
        countdownTime = duration
        initialCountdownDuration = duration // Set initialCountdownDuration
        countdownEndDate = Date().addingTimeInterval(duration)
        timerType = .countdown
        timerMode = .running
        isTimerRunning = true
        setupTimer()
    }

    func startStopwatch() {
        if timerMode == .paused {
            resumeTimer()
        } else {
            resetTimer()
            timerStartDate = Date()
            timerType = .stopwatch
            timerMode = .running
            isTimerRunning = true
            setupTimer()
        }
    }

    func pauseTimer() {
        guard timerMode == .running else { return }
        timer?.invalidate()
        timer = nil
        isTimerRunning = false
        timerMode = .paused
        if timerType == .stopwatch {
            elapsedTime = timerDuration
        } else if timerType == .countdown {
            elapsedTime = countdownEndDate?.timeIntervalSinceNow ?? 0
        }
    }

    func resumeTimer() {
        guard timerMode == .paused else { return }
        if timerType == .stopwatch {
            timerStartDate = Date().addingTimeInterval(-elapsedTime)
        } else if timerType == .countdown {
            countdownEndDate = Date().addingTimeInterval(elapsedTime)
        }
        timerMode = .running
        isTimerRunning = true
        setupTimer()
    }

    func stopTimer() {
        timer?.invalidate()
        timer = nil
        isTimerRunning = false
        timerMode = .stopped
        elapsedTime = 0
        timerDuration = 0
        if timerType == .stopwatch {
            timerText = "00:00"
            timerTextShort = "00:00"
        }
    }

    func resetTimer() {
        stopTimer()
        countdownTime = defaultCountdownDuration
        initialCountdownDuration = defaultCountdownDuration
        countdownEndDate = nil
        timerStartDate = nil
        timerDuration = 0
        elapsedTime = 0
        if timerType == .countdown {
            timerText = "00:00"
            timerTextShort = "00:00"
        }
    }

    private func updateTimer() {
        guard isTimerRunning else { return }

        if timerType == .countdown, let countdownEndDate = countdownEndDate {
            let remainingTime = countdownEndDate.timeIntervalSinceNow
            if remainingTime <= 0 {
                stopTimer()
                countdownTime = 0
                timerText = "00:00"
                timerTextShort = "00:00"
                return
            }
            countdownTime = remainingTime

            let hours = Int(remainingTime / 3600)
            let minutes = Int((remainingTime.truncatingRemainder(dividingBy: 3600)) / 60)
            let seconds = Int(remainingTime.truncatingRemainder(dividingBy: 60))
            let milliseconds = Int((remainingTime.truncatingRemainder(dividingBy: 1)) * 100)

            if hours > 0 {
                timerText = String(format: "%02d:%02d:%02d", hours, minutes, seconds)
                timerTextShort = String(format: "%02d:%02d:%02d", hours, minutes, seconds)
            } else {
                timerText = String(format: "%02d:%02d:%02d", minutes, seconds, milliseconds)
                timerTextShort = String(format: "%02d:%02d", minutes, seconds)
            }
        } else if timerType == .stopwatch, let timerStartDate = timerStartDate {
            timerDuration = Date().timeIntervalSince(timerStartDate)
            let hours = Int(timerDuration / 3600)
            let minutes = Int((timerDuration.truncatingRemainder(dividingBy: 3600)) / 60)
            let seconds = Int(timerDuration.truncatingRemainder(dividingBy: 60))
            let milliseconds = Int((timerDuration.truncatingRemainder(dividingBy: 1)) * 100)

            if hours > 0 {
                timerText = String(format: "%02d:%02d:%02d", hours, minutes, seconds)
                timerTextShort = String(format: "%02d:%02d:%02d", hours, minutes, seconds)
            } else {
                timerText = String(format: "%02d:%02d:%02d", minutes, seconds, milliseconds)
                timerTextShort = String(format: "%02d:%02d", minutes, seconds)
            }
        }
    }
}
