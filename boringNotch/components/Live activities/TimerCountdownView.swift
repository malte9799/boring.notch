//
//  TimerCountdownView.swift
//  boringNotch
//
//  Created by malte on 17.10.25.
//


import SwiftUI

struct TimerCountdownView: View {
    @ObservedObject var timerManager: TimerDisplayManager
    @ObservedObject var vm: BoringViewModel
    

    var body: some View {
        HStack {
            Text(timerManager.)
        }
        .padding()
        .frame(height: max(vm.effectiveClosedNotchHeight, 50) )
//        HStack {
//            if timerManager.isCountdownRunning {
//                Text(timerManager.countdownTextShort)
//                    .font(.system(size: 12, weight: .medium, design: .rounded))
//                    .foregroundColor(.white)
//                    .padding(.leading, 10)
//            }
//            Spacer()
//            Rectangle()
//                .fill(Color.clear)
//                .frame(width: vm.closedNotchSize.width - 20, height: vm.effectiveClosedNotchHeight)
//            Spacer()
//            if timerManager.isStopwatchRunning {
//                Text(timerManager.stopwatchTextShort)
//                    .font(.system(size: 12, weight: .medium, design: .rounded))
//                    .foregroundColor(.white)
//                    .padding(.trailing, 10)
//            }
//        }
//        .frame(height: vm.effectiveClosedNotchHeight)
    }
}

#Preview {
    TimerCountdownView(timerManager: TimerDisplayManager(), vm: BoringViewModel())
}
