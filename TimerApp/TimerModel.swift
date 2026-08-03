import Foundation
import Combine

/// Simple countdown timer model. Publishes every 0.1s while running.
final class TimerModel: ObservableObject {
    @Published var total: TimeInterval = 300
    @Published var remaining: TimeInterval = 300
    @Published var running = false
    @Published var finished = false

    private var timer: Timer?

    var progress: Double {
        guard total > 0 else { return 0 }
        return 1 - (remaining / total)
    }

    var timeText: String {
        let secs = max(0, Int(remaining.rounded(.up)))
        return String(format: "%02d:%02d", secs / 60, secs % 60)
    }

    func setPreset(_ seconds: TimeInterval) {
        stopTimer()
        total = seconds
        remaining = seconds
        running = false
        finished = false
    }

    func start() {
        guard remaining > 0 else { return }
        stopTimer()
        finished = false
        running = true
        timer = Timer.scheduledTimer(withTimeInterval: 0.1, repeats: true) { [weak self] _ in
            guard let self else { return }
            self.remaining -= 0.1
            if self.remaining <= 0 {
                self.remaining = 0
                self.finish()
            }
        }
    }

    func pause() {
        stopTimer()
        running = false
    }

    func reset() {
        stopTimer()
        remaining = total
        running = false
        finished = false
    }

    /// Called when the countdown reaches zero.
    func finish() {
        stopTimer()
        running = false
        finished = true
    }

    private func stopTimer() {
        timer?.invalidate()
        timer = nil
    }
}
