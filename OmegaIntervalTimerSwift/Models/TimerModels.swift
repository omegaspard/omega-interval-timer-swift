import Foundation

struct Phase: Identifiable, Hashable {
    let id: UUID
    var name: String
    var durationSec: Int

    init(id: UUID = UUID(), name: String, durationSec: Int) {
        self.id = id
        self.name = name
        self.durationSec = durationSec
    }
}

struct WorkoutConfig: Hashable {
    var intro: Phase?
    var phases: [Phase]
    var sets: Int
    var cycles: Int
    var conclusion: Phase?
}

enum TimelineItemType {
    case intro
    case main
    case conclusion
}

struct TimelineItem: Identifiable, Hashable {
    let id = UUID()
    let type: TimelineItemType
    let phase: Phase
    let cycleIndex: Int?
    let setIndex: Int?
}

struct TimerState {
    var config: WorkoutConfig
    var timeline: [TimelineItem]
    var isRunning: Bool
    var isPaused: Bool
    var isFinished: Bool
    var currentIndex: Int
    var remainingSec: Int
    var totalRemainingSec: Int
}

func defaultWorkoutConfig() -> WorkoutConfig {
    WorkoutConfig(
        intro: Phase(name: "Introduction", durationSec: 10),
        phases: [
            Phase(name: "Phase 1", durationSec: 30),
            Phase(name: "Phase 2", durationSec: 60),
            Phase(name: "Phase 3", durationSec: 90)
        ],
        sets: 2,
        cycles: 2,
        conclusion: Phase(name: "Conclusion", durationSec: 15)
    )
}
