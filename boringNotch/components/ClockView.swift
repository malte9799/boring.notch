
//
//  ClockView.swift
//  boringNotch
//
//  Created by malte on 18.10.25.
//

import SwiftUI

struct ClockView: View {
    @StateObject private var clockManager = ClockManager()
    @State private var stopwatchId: UUID? = nil
    @State private var countdownId: UUID? = nil

    var body: some View {
        VStack(spacing: 20) {
            if let id = stopwatchId {
                VStack {
                    Text("Stopwatch")
                        .font(.headline)
                    Text(clockManager.getTimeString(id: id))
                        .font(.largeTitle)
                    HStack {
                        Button("Stop") { clockManager.stopTimer(id: id) }
                        Button("Resume") { clockManager.resumeTimer(id: id) }
                        Button("Reset") { clockManager.resetTimer(id: id) }
                    }
                }
            } else {
                Button("Start Stopwatch") {
                    stopwatchId = clockManager.startTimer(type: .stopwatch)
                }
            }

            Divider()

            if let id = countdownId {
                VStack {
                    Text("Countdown (1 min)")
                        .font(.headline)
                    Text(clockManager.getTimeString(id: id))
                        .font(.largeTitle)
                    HStack {
                        Button("Stop") { clockManager.stopTimer(id: id) }
                        Button("Resume") { clockManager.resumeTimer(id: id) }
                        Button("Reset") { clockManager.resetTimer(id: id) }
                    }
                }
            } else {
                Button("Start Countdown") {
                    countdownId = clockManager.startTimer(type: .countdown, duration: 60)
                }
            }
        }
        .padding()
    }
}

struct ClockView_Previews: PreviewProvider {
    static var previews: some View {
        ClockView()
    }
}
