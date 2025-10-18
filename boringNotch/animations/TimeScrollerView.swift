import AppKit
import SwiftUI

enum TimeComponent {
    case hours, minutes, seconds
}

enum TimerMode {
    case running, stopped
}

import AppKit
import SwiftUI

/// A generic scrollable number component
struct ScrollableNumber: View {
    @Binding var value: Int // External value
    let minValue: Int // Minimum allowed
    let maxValue: Int // Maximum allowed
    let timerMode: TimerMode

    init(value: Binding<Int>, minValue: Int, maxValue: Int, timerMode: TimerMode = .stopped) {
        _value = value
        self.minValue = minValue
        self.maxValue = maxValue
        self.timerMode = timerMode
    }

    var body: some View {
        Text(String(format: "%02d", value))
            .font(.largeTitle)
            .monospaced()
            .frame(width: 40, height: 30)
            .background(Color.gray.opacity(0.2))
            .cornerRadius(8)
            .overlay(
                ScrollDetector(value: $value, minValue: minValue, maxValue: maxValue, timerMode: .constant(timerMode))
            )
    }
}

/// Handles scroll events for a generic number
struct ScrollDetector: NSViewRepresentable {
    @Binding var value: Int
    let minValue: Int
    let maxValue: Int
    @Binding var timerMode: TimerMode

    func makeNSView(context _: Context) -> CustomScrollView {
        let view = CustomScrollView()
        view.value = $value
        view.minValue = minValue
        view.maxValue = maxValue
        view.timerMode = $timerMode
        return view
    }

    func updateNSView(_: CustomScrollView, context _: Context) {}

    class CustomScrollView: NSView {
        var value: Binding<Int>!
        var minValue: Int = 0
        var maxValue: Int = 0
        var timerMode: Binding<TimerMode>!

        override func scrollWheel(with event: NSEvent) {
            guard timerMode.wrappedValue == .stopped else { return }
            guard event.deltaY != 0 else { return }

            let adjustment = -Int(event.deltaY.rounded())
            var newValue = value.wrappedValue + adjustment

            newValue = min(max(newValue, minValue), maxValue)
            value.wrappedValue = newValue

            NSHapticFeedbackManager.defaultPerformer.perform(.alignment, performanceTime: .default)
        }
    }
}

struct DemoView: View {
    @State private var hour = 0
    @State private var minute = 15
    @State private var second = 0

    var body: some View {
        HStack {
            ScrollableNumber(value: $hour, minValue: 0, maxValue: 99)
            Text(":").font(.largeTitle)
            ScrollableNumber(value: $minute, minValue: 0, maxValue: 59)
            Text(":").font(.largeTitle)
            ScrollableNumber(value: $second, minValue: 0, maxValue: 59)
//            Text("Number 1: \(number1), Number 2: \(number2)")
//                .padding()
        }
        .padding()
    }
}

struct TestText: View {
    @State private var isHovering = false
    var body: some View {
        VStack {
            if isHovering {
                HStack(spacing: 10) {
                    Image(systemName: "pencil")
                    Image(systemName: "trash")
                }
                .transition(.opacity.combined(with: .move(edge: .trailing)))
                .padding(.trailing, 8)
            }
            Text("00")
                .background(
                    RoundedRectangle(cornerRadius: 10)
                        .fill(isHovering ? Color.gray.opacity(0.3) : Color.clear)
                        .animation(.easeInOut(duration: 0.2), value: isHovering)
                )
                .onHover { hovering in
                    withAnimation(.easeInOut(duration: 0.15)) {
                        isHovering = hovering
                    }
                }
        }
    }
}

#Preview {
    VStack(spacing: 20) {
        DemoView()

        VStack {
            HStack(spacing: 0) {
                Text("00")
                    .onHover(perform: { _ in print("Hovered") })
                Text(":")
                TestText()
                Text(":")
                Text("00")
            }
            .monospaced()
            .font(.largeTitle)
        }.padding()
    }
}
