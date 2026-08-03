import SwiftUI
import UIKit
import AudioToolbox

struct ContentView: View {
    @StateObject private var model = TimerModel()
    @State private var showFinishedAlert = false

    private let presets: [(String, TimeInterval)] = [
        ("1m", 60), ("3m", 180), ("5m", 300), ("10m", 600),
        ("15m", 900), ("25m", 1500), ("45m", 2700)
    ]

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [Color(red: 0.05, green: 0.06, blue: 0.18),
                         Color(red: 0.16, green: 0.09, blue: 0.32),
                         Color(red: 0.05, green: 0.05, blue: 0.12)],
                startPoint: .topLeading, endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            VStack(spacing: 28) {
                header

                timerDial
                    .padding(.top, 6)

                presetChips

                controlButtons

                statusHint
            }
            .padding(24)
        }
        .preferredColorScheme(.dark)
        .onChange(of: model.finished) { isFinished in
            if isFinished {
                showFinishedAlert = true
                UINotificationFeedbackGenerator().notificationOccurred(.success)
                AudioServicesPlaySystemSound(1005)
            }
        }
        .onChange(of: model.running) { isRunning in
            UIApplication.shared.isIdleTimerDisabled = isRunning
        }
        .alert("Time's up! ⏰", isPresented: $showFinishedAlert) {
            Button("OK") { model.reset() }
        } message: {
            Text("Your \(formatTotal) timer has finished.")
        }
    }

    private var header: some View {
        VStack(spacing: 4) {
            Text("TIMER")
                .font(.system(size: 14, weight: .bold))
                .tracking(6)
                .foregroundColor(.white.opacity(0.5))
            Text("Countdown")
                .font(.system(size: 30, weight: .heavy, design: .rounded))
                .foregroundColor(.white)
        }
    }

    private var timerDial: some View {
        ZStack {
            Circle()
                .stroke(Color.white.opacity(0.12), lineWidth: 16)
            Circle()
                .trim(from: 0, to: CGFloat(model.progress))
                .stroke(
                    AngularGradient(colors: [.orange, .pink, .purple],
                                    center: .center),
                    style: StrokeStyle(lineWidth: 16, lineCap: .round)
                )
                .rotationEffect(.degrees(-90))
                .animation(.linear(duration: 0.1), value: model.progress)

            VStack(spacing: 2) {
                Text(model.timeText)
                    .font(.system(size: 72, weight: .heavy, design: .rounded))
                    .monospacedDigit()
                    .foregroundColor(.white)
                Text(model.finished ? "Finished" : (model.running ? "Running" : "Ready"))
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(model.finished ? .orange : .white.opacity(0.55))
            }
        }
        .frame(width: 280, height: 280)
    }

    private var presetChips: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 10) {
                ForEach(presets, id: \.1) { label, seconds in
                    Button {
                        model.setPreset(seconds)
                    } label: {
                        Text(label)
                            .font(.system(size: 15, weight: .semibold, design: .rounded))
                            .padding(.horizontal, 16)
                            .padding(.vertical, 9)
                            .background(
                                Capsule().fill(model.total == seconds
                                    ? Color.orange.opacity(0.9)
                                    : Color.white.opacity(0.10))
                            )
                            .foregroundColor(.white)
                    }
                }
            }
        }
    }

    private var controlButtons: some View {
        HStack(spacing: 16) {
            Button {
                model.running ? model.pause() : model.start()
            } label: {
                Label(model.running ? "Pause" : "Start",
                      systemImage: model.running ? "pause.fill" : "play.fill")
                    .font(.system(size: 17, weight: .bold, design: .rounded))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 15)
                    .background(RoundedRectangle(cornerRadius: 18).fill(Color.orange))
                    .foregroundColor(.white)
            }

            Button {
                model.reset()
            } label: {
                Label("Reset", systemImage: "arrow.counterclockwise")
                    .font(.system(size: 17, weight: .bold, design: .rounded))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 15)
                    .background(RoundedRectangle(cornerRadius: 18)
                        .fill(Color.white.opacity(0.12)))
                    .foregroundColor(.white)
            }
        }
    }

    private var statusHint: some View {
        Text("Pick a preset or start the countdown. Taps: Start / Pause · Reset")
            .font(.system(size: 12))
            .foregroundColor(.white.opacity(0.4))
            .multilineTextAlignment(.center)
    }

    private var formatTotal: String {
        let secs = Int(model.total)
        return "\(secs / 60) min \(secs % 60) sec"
    }
}
