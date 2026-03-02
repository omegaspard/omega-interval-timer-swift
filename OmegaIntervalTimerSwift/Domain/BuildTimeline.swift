import Foundation

func buildTimeline(config: WorkoutConfig) -> [TimelineItem] {
    var timeline: [TimelineItem] = []

    if let intro = config.intro {
        timeline.append(
            TimelineItem(type: .intro, phase: intro, cycleIndex: nil, setIndex: nil)
        )
    }

    for cycle in 1...max(1, config.cycles) {
        for set in 1...max(1, config.sets) {
            for phase in config.phases {
                timeline.append(
                    TimelineItem(type: .main, phase: phase, cycleIndex: cycle, setIndex: set)
                )
            }
        }
    }

    if let conclusion = config.conclusion {
        timeline.append(
            TimelineItem(type: .conclusion, phase: conclusion, cycleIndex: nil, setIndex: nil)
        )
    }

    return timeline
}
