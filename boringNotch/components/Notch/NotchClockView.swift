//
//  NotchClockView.swift
//  boringNotch
//
//  Created by malte on 17.10.25.
//


import SwiftUI
import AppKit

struct NotchClockView: View {
    @EnvironmentObject var timerDisplayManager: TimerDisplayManager
    
    var body: some View {
        HStack {
            CountdownView(timerViewModel: timerDisplayManager.countdownTimerViewModel)
            DigitalClockView()
            TimerView()
        }
        .padding(.bottom, 17)
        .frame(maxWidth: .infinity, alignment: .center)
    }
}

struct DigitalClockView: View {
    @State private var currentTime = Date()
    let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()
    
    var body: some View {
        VStack(spacing: 10) {
            Text(currentTime, formatter: timeFormatter)
                .font(.system(size: 50, weight: .bold, design: .rounded))
                .foregroundStyle(
                    LinearGradient(
                        gradient: Gradient(colors: [Color(red: 0.0, green: 0.5, blue: 1.0), Color(red: 0.3, green: 0.7, blue: 1.0)]),
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .contentTransition(.numericText())
                .animation(.linear(duration: 0.2), value: currentTime)
            
            Text(currentTime, formatter: dateFormatter)
                .font(.system(size: 10, weight: .semibold, design: .rounded))
                .foregroundColor(Color(red: 0.56, green: 0.93, blue: 0.56))
                .padding(.all, 10)
                .background(
                    Capsule()
                        .fill(Color(red: 0.1, green: 0.2, blue: 0.1))
                )
        }
        .onReceive(timer) { _ in
            currentTime = Date()
        }
        .frame(maxWidth: .infinity, alignment: .center)
        .background(Color.black.edgesIgnoringSafeArea(.all))
    }
}

struct CountdownView: View {
    @ObservedObject var timerViewModel: TimerViewModel
    
    var body: some View {
        let timeToDisplay = timerViewModel.timerMode == .stopped ? timerViewModel.countdownTime : timerViewModel.countdownTime
        ZStack {
            VStack(spacing: 10) {
                Text("Countdown").font(.system(size: 12, weight: .medium, design: .monospaced))
                HStack(spacing: 0) {
                    Text(String(format: "%02i", Int(timeToDisplay) / 3600))
                        .modifier(ScrollModifier(time: $timerViewModel.countdownTime, component: .hours, timerMode: $timerViewModel.timerMode))
                    Text(":")
                    Text(String(format: "%02i", Int(timeToDisplay) / 60 % 60))
                        .modifier(ScrollModifier(time: $timerViewModel.countdownTime, component: .minutes, timerMode: $timerViewModel.timerMode))
                    Text(":")
                    Text(String(format: "%02i", Int(timeToDisplay) % 60))
                        .modifier(ScrollModifier(time: $timerViewModel.countdownTime, component: .seconds, timerMode: $timerViewModel.timerMode))
                }
                .font(.system(size: 25, weight: .bold, design: .monospaced))
                .foregroundStyle(timerViewModel.timerMode == .running ? .white : .gray)
                .contentTransition(timerViewModel.timerMode == .running ? .numericText() : .identity)
                .animation(timerViewModel.timerMode == .running ? .spring() : .none, value: timerViewModel.countdownTime)
                
                HStack {
                    Button(action: {
                        if timerViewModel.timerMode == .running {
                            timerViewModel.pauseTimer()
                        } else {
                            timerViewModel.timerType = .countdown // Ensure timerType is set
                            timerViewModel.startCountdown(duration: timerViewModel.countdownTime)
                        }
                    }) {
                        Image(systemName: timerViewModel.timerMode == .running ? "pause.fill" : "play.fill")
                            .font(.title2)
                            .foregroundColor(.white)
                            .padding(10)
                            .background(timerViewModel.timerMode == .running ? .red : .green)
                            .clipShape(Circle())
                            .contentShape(Circle())
                    }
                    .buttonStyle(.plain)
                    
                    Button(action: {
                        timerViewModel.resetTimer()
                    }) {
                        Image(systemName: "arrow.clockwise")
                            .font(.title2)
                            .foregroundColor(.white)
                            .padding(10)
                            .background(Color.secondary.opacity(0.3))
                            .clipShape(Circle())
                            .contentShape(Circle())
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }
}
struct ScrollModifier: ViewModifier {
    @Binding var time: TimeInterval
    let component: TimeComponent
    @Binding var timerMode: TimerMode
    @State private var isHovering: Bool = false // New state for hover effect
    
    func body(content: Content) -> some View {
        content
            .overlay(
                ScrollDetector(time: $time, component: component, timerMode: $timerMode)
                    .background(
                        RoundedRectangle(cornerRadius: 4)
                            .fill(isHovering && timerMode == .stopped ? Color.gray.opacity(0.4) : Color.clear)
                            .animation(.easeInOut(duration: 0.1), value: isHovering)
                    )
                    .onHover { hovering in
                        isHovering = hovering
                    }
            )
    }
}
struct ScrollDetector: NSViewRepresentable {
    @Binding var time: TimeInterval
    let component: TimeComponent
    @Binding var timerMode: TimerMode
    
    func makeNSView(context: Context) -> NSView {
        let view = NSView()
        view.wantsLayer = true
        view.layer?.backgroundColor = NSColor.clear.cgColor
        let hostingView = NSHostingView(rootView: EmptyView())
        hostingView.frame = view.bounds
        hostingView.autoresizingMask = [.width, .height]
        view.addSubview(hostingView)
        
        context.coordinator.hostingView = hostingView
        hostingView.nextResponder = context.coordinator
        
        return view
    }
    
    func updateNSView(_ nsView: NSView, context: Context) {}
    
    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }
    
    class Coordinator: NSResponder {
        var parent: ScrollDetector
        var hostingView: NSHostingView<EmptyView>?
        
        init(_ parent: ScrollDetector) {
            self.parent = parent
            super.init()
        }
        
        required init?(coder: NSCoder) {
            fatalError("init(coder:) has not been implemented")
        }
        
        override func scrollWheel(with event: NSEvent) {
            guard parent.timerMode == .stopped else { return }
            guard event.deltaY != 0 else { return }
            
            let adjustment = -Int(event.deltaY.rounded())
            
            let totalSeconds = Int(parent.time)
            var hours = totalSeconds / 3600
            var minutes = (totalSeconds % 3600) / 60
            var seconds = totalSeconds % 60
            
            switch parent.component {
            case .hours:
                hours = min(99, max(0, hours + adjustment)) // 00:xx:xx - 99:xx:xx
            case .minutes:
                var totalMinutes = hours * 60 + minutes + adjustment
                totalMinutes = min(max(totalMinutes, 0), 99 * 60 + 59) // 00:00:xx - 99:59:xx
                let newHours = totalMinutes / 60
                let newMinutes = totalMinutes % 60
                hours = newHours
                minutes = newMinutes
            case .seconds:
                let totalSecs = hours * 3600 + minutes * 60 + seconds + adjustment
                let clampedSecs = min(359999, max(0, totalSecs)) // 00:00:00 - 99:59:59
                hours = clampedSecs / 3600
                minutes = (clampedSecs % 3600) / 60
                seconds = clampedSecs % 60
            }
            
            parent.time = TimeInterval(hours * 3600 + minutes * 60 + seconds)
            NSHapticFeedbackManager.defaultPerformer.perform(.alignment, performanceTime: .default)
        }
        
    }
}

enum TimeComponent {
    case hours
    case minutes
    case seconds
}

struct TimerView: View {
    @EnvironmentObject var timerDisplayManager: TimerDisplayManager
    
    var body: some View {
        let timerViewModel = timerDisplayManager.stopwatchTimerViewModel
        ZStack {
            VStack(spacing: 10) {
                Text("Timer").font(.system(size: 12, weight: .medium, design: .monospaced))
                let timeParts = timerViewModel.timerText.components(separatedBy: ":")
                HStack(spacing: 0) {
                    Text(timeParts.count > 2 ? "\(timeParts[0]):\(timeParts[1])" : timerViewModel.timerText)
                        .contentTransition(.numericText())
                        .animation(.spring(), value: timerViewModel.timerDuration)
                    if timeParts.count > 2 {
                        Text(":\(timeParts[2])")
                    }
                }
                    .font(.system(size: 25, weight: .bold, design: .monospaced))
                    .foregroundStyle(timerViewModel.timerMode == .running ? .white : .gray)
                
                HStack {
                    Button(action: {
                        if timerViewModel.timerMode == .running {
                            timerViewModel.pauseTimer()
                        } else {
                            timerViewModel.timerType = .stopwatch // Ensure timerType is set
                            timerViewModel.startStopwatch()
                        }
                    }) {
                        Image(systemName: timerViewModel.timerMode == .running ? "pause.fill" : "play.fill")
                            .font(.title2)
                            .foregroundColor(.white)
                            .padding(10)
                            .background(timerViewModel.timerMode == .running ? .red : .green)
                            .clipShape(Circle())
                            .contentShape(Circle())
                    }
                    .buttonStyle(.plain)
                    
                    Button(action: {
                        timerViewModel.resetTimer()
                    }) {
                        Image(systemName: "arrow.clockwise")
                            .font(.title2)
                            .foregroundColor(.white)
                            .padding(10)
                            .background(Color.secondary.opacity(0.3))
                            .clipShape(Circle())
                            .contentShape(Circle())
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }
}
// Formatter for E d.M. (Mo. 6.10.)
private let dateFormatter: DateFormatter = {
    let formatter = DateFormatter()
    formatter.dateFormat = "E d.M."
    return formatter
}()

// Formatter for HH:mm:ss
private let timeFormatter: DateFormatter = {
    let formatter = DateFormatter()
    formatter.dateFormat = "HH:mm:ss"
    return formatter
}()

#Preview {
    NotchClockView()
        .environmentObject(TimerDisplayManager())
        .padding()
        .background(Color.black)
}
