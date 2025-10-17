//
//  TimerDisplayManager.swift
//  boringNotch
//
//  Created by malte on 17.10.25.
//


import Foundation
import SwiftUI
import Combine

class TimerDisplayManager: ObservableObject {
    @Published var countdownTimerViewModel = TimerViewModel()
    @Published var stopwatchTimerViewModel = TimerViewModel()

    @Published var countdownText: String = "00:00"
    @Published var stopwatchText: String = "00:00"
    @Published var countdownTextShort: String = "00:00"
    @Published var stopwatchTextShort: String = "00:00"

    @Published var isCountdownRunning: Bool = false
    @Published var isStopwatchRunning: Bool = false

    private var cancellables = Set<AnyCancellable>()

    init() {
        countdownTimerViewModel.$timerText
            .assign(to: \.countdownText, on: self)
            .store(in: &cancellables)

        countdownTimerViewModel.$isTimerRunning
            .assign(to: \.isCountdownRunning, on: self)
            .store(in: &cancellables)

        stopwatchTimerViewModel.$timerText
            .assign(to: \.stopwatchText, on: self)
            .store(in: &cancellables)

        stopwatchTimerViewModel.$isTimerRunning
            .assign(to: \.isStopwatchRunning, on: self)
            .store(in: &cancellables)

        countdownTimerViewModel.$timerTextShort
            .assign(to: \.countdownTextShort, on: self)
            .store(in: &cancellables)

        stopwatchTimerViewModel.$timerTextShort
            .assign(to: \.stopwatchTextShort, on: self)
            .store(in: &cancellables)
    }
}
