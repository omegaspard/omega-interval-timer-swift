import SwiftUI

struct ContentView: View {
    @StateObject private var vm = TimerViewModel()

    @State private var introName = "Introduction"
    @State private var introDuration = "10"
    @State private var p1Name = "Phase 1"
    @State private var p1Duration = "30"
    @State private var p2Name = "Phase 2"
    @State private var p2Duration = "60"
    @State private var p3Name = "Phase 3"
    @State private var p3Duration = "90"
    @State private var sets = "2"
    @State private var cycles = "2"
    @State private var conclusionName = "Conclusion"
    @State private var conclusionDuration = "15"

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 12) {
                Text("Compteur a rebours sequentiel")
                    .font(.title2)
                    .bold()

                GroupBox("Configuration") {
                    VStack(spacing: 8) {
                        nameDurationRow("Intro", name: $introName, duration: $introDuration)
                        nameDurationRow("Phase 1", name: $p1Name, duration: $p1Duration)
                        nameDurationRow("Phase 2", name: $p2Name, duration: $p2Duration)
                        nameDurationRow("Phase 3", name: $p3Name, duration: $p3Duration)
                        nameDurationRow("Conclusion", name: $conclusionName, duration: $conclusionDuration)
                        simpleRow("Sets", value: $sets)
                        simpleRow("Cycles", value: $cycles)

                        HStack(spacing: 8) {
                            Button("Appliquer", action: applyConfig)
                            Button("Preset", action: applyPreset)
                        }
                    }
                }

                GroupBox("Execution") {
                    VStack(alignment: .leading, spacing: 8) {
                        let current = vm.state.timeline.indices.contains(vm.state.currentIndex) ? vm.state.timeline[vm.state.currentIndex] : nil
                        Text("Phase: \(current?.phase.name ?? "Aucune")")
                        Text("Temps restant: \(formatTime(vm.state.remainingSec))")
                        Text("Set: \(current?.setIndex.map(String.init) ?? "-") | Cycle: \(current?.cycleIndex.map(String.init) ?? "-")")
                        ProgressView(value: vm.progress())
                        Text("Progression globale: \(Int(vm.progress() * 100))%")
                        if vm.state.isFinished {
                            Text("Termine").bold().foregroundStyle(.green)
                        }
                        HStack(spacing: 8) {
                            Button((!vm.state.isRunning || vm.state.isPaused) ? "Start" : "Pause") { vm.startPause() }
                            Button("Reset") { vm.reset() }
                            Button("Next") { vm.next() }
                        }
                    }
                }
            }
            .padding(16)
        }
    }

    private func applyConfig() {
        vm.applyConfig(
            introName: introName,
            introDuration: parseInt(introDuration),
            p1Name: p1Name,
            p1Duration: max(1, parseInt(p1Duration, fallback: 30)),
            p2Name: p2Name,
            p2Duration: max(1, parseInt(p2Duration, fallback: 60)),
            p3Name: p3Name,
            p3Duration: max(1, parseInt(p3Duration, fallback: 90)),
            sets: max(1, parseInt(sets, fallback: 2)),
            cycles: max(1, parseInt(cycles, fallback: 2)),
            conclusionName: conclusionName,
            conclusionDuration: parseInt(conclusionDuration)
        )
    }

    private func applyPreset() {
        let preset = defaultWorkoutConfig()
        introName = preset.intro?.name ?? "Introduction"
        introDuration = String(preset.intro?.durationSec ?? 0)
        p1Name = preset.phases[0].name
        p1Duration = String(preset.phases[0].durationSec)
        p2Name = preset.phases[1].name
        p2Duration = String(preset.phases[1].durationSec)
        p3Name = preset.phases[2].name
        p3Duration = String(preset.phases[2].durationSec)
        sets = String(preset.sets)
        cycles = String(preset.cycles)
        conclusionName = preset.conclusion?.name ?? "Conclusion"
        conclusionDuration = String(preset.conclusion?.durationSec ?? 0)
        vm.applyPreset()
    }

    @ViewBuilder
    private func nameDurationRow(_ label: String, name: Binding<String>, duration: Binding<String>) -> some View {
        HStack {
            TextField("\(label) nom", text: name)
                .textFieldStyle(.roundedBorder)
            TextField("sec", text: duration)
                .textFieldStyle(.roundedBorder)
                .frame(width: 90)
                .keyboardType(.numberPad)
        }
    }

    @ViewBuilder
    private func simpleRow(_ label: String, value: Binding<String>) -> some View {
        HStack {
            Text(label)
            TextField(label, text: value)
                .textFieldStyle(.roundedBorder)
                .frame(width: 90)
                .keyboardType(.numberPad)
        }
    }

    private func parseInt(_ raw: String, fallback: Int = 0) -> Int {
        Int(raw) ?? fallback
    }

    private func formatTime(_ seconds: Int) -> String {
        let safe = max(0, seconds)
        let mm = safe / 60
        let ss = safe % 60
        return String(format: "%02d:%02d", mm, ss)
    }
}

#Preview {
    ContentView()
}
