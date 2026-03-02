import Foundation
import Combine

final class TimerViewModel: ObservableObject {
    @Published private(set) var state: TimerState

    private var ticker: AnyCancellable?

    init() {
        let config = defaultWorkoutConfig()
        let timeline = buildTimeline(config: config)
        let firstDuration = timeline.first?.phase.durationSec ?? 0
        let total = timeline.reduce(0) { $0 + $1.phase.durationSec }
        self.state = TimerState(
            config: config,
            timeline: timeline,
            isRunning: false,
            isPaused: false,
            isFinished: timeline.isEmpty,
            currentIndex: 0,
            remainingSec: firstDuration,
            totalRemainingSec: total
        )
    }

    func applyConfig(
        introName: String,
        introDuration: Int,
        p1Name: String,
        p1Duration: Int,
        p2Name: String,
        p2Duration: Int,
        p3Name: String,
        p3Duration: Int,
        sets: Int,
        cycles: Int,
        conclusionName: String,
        conclusionDuration: Int
    ) {
        let config = WorkoutConfig(
            intro: introDuration > 0 ? Phase(name: introName.isEmpty ? "Introduction" : introName, durationSec: introDuration) : nil,
            phases: [
                Phase(name: p1Name.isEmpty ? "Phase 1" : p1Name, durationSec: max(1, p1Duration)),
                Phase(name: p2Name.isEmpty ? "Phase 2" : p2Name, durationSec: max(1, p2Duration)),
                Phase(name: p3Name.isEmpty ? "Phase 3" : p3Name, durationSec: max(1, p3Duration))
            ],
            sets: max(1, sets),
            cycles: max(1, cycles),
            conclusion: conclusionDuration > 0 ? Phase(name: conclusionName.isEmpty ? "Conclusion" : conclusionName, durationSec: conclusionDuration) : nil
        )
        rebuild(config: config)
    }

    func applyPreset() {
        rebuild(config: defaultWorkoutConfig())
    }

    func startPause() {
        guard !state.timeline.isEmpty else { return }
        if !state.isRunning || state.isPaused {
            state.isRunning = true
            state.isPaused = false
            state.isFinished = false
            startTicker()
        } else {
            state.isPaused = true
            stopTicker()
        }
    }

    func reset() {
        stopTicker()
        rebuild(config: state.config)
    }

    func next() {
        guard !state.timeline.isEmpty else { return }
        if state.currentIndex >= state.timeline.count - 1 {
            stopTicker()
            state.isRunning = false
            state.isPaused = false
            state.isFinished = true
            state.remainingSec = 0
            state.totalRemainingSec = 0
            return
        }
        moveTo(index: state.currentIndex + 1)
    }

    func progress() -> Double {
        let total = max(1, state.timeline.reduce(0) { $0 + $1.phase.durationSec })
        return 1.0 - (Double(state.totalRemainingSec) / Double(total))
    }

    private func rebuild(config: WorkoutConfig) {
        stopTicker()
        let timeline = buildTimeline(config: config)
        let firstDuration = timeline.first?.phase.durationSec ?? 0
        let total = timeline.reduce(0) { $0 + $1.phase.durationSec }
        state = TimerState(
            config: config,
            timeline: timeline,
            isRunning: false,
            isPaused: false,
            isFinished: timeline.isEmpty,
            currentIndex: 0,
            remainingSec: firstDuration,
            totalRemainingSec: total
        )
    }

    private func startTicker() {
        ticker?.cancel()
        ticker = Timer.publish(every: 1.0, on: .main, in: .common)
            .autoconnect()
            .sink { [weak self] _ in
                guard let self else { return }
                guard self.state.isRunning, !self.state.isPaused, !self.state.isFinished else { return }
                if self.state.remainingSec > 1 {
                    self.state.remainingSec -= 1
                    self.state.totalRemainingSec = max(0, self.state.totalRemainingSec - 1)
                } else {
                    self.next()
                }
            }
    }

    private func stopTicker() {
        ticker?.cancel()
        ticker = nil
    }

    private func moveTo(index: Int) {
        guard state.timeline.indices.contains(index) else { return }
        let elapsedBefore = state.timeline.prefix(index).reduce(0) { $0 + $1.phase.durationSec }
        let total = state.timeline.reduce(0) { $0 + $1.phase.durationSec }
        state.currentIndex = index
        state.remainingSec = state.timeline[index].phase.durationSec
        state.totalRemainingSec = max(0, total - elapsedBefore)
    }
}
