import NodeFinderCore
import NodeFinderModels
import SwiftData

/// Maps the latest ladder into the chart inputs from NodeFinderCore.
@MainActor
enum AnalysisChartData {
    static func steps(for ladder: LoadTest) -> [AnalysisStepInput] {
        ladder.loads.map { load in
            AnalysisStepInput(
                id: LadderModelToken.string(for: load.persistentModelID),
                charge: load.charge,
                shots: load.shots.map { shot in
                    ShotSample(fps: shot.fps, isExcluded: shot.isExcluded)
                },
                groupSize: load.groupSize,
                ampPeaks: load.ampPeaks.map(\.peakLbf)
            )
        }
    }

    static func calledNodeID(for ladder: LoadTest) -> String? {
        ladder.calledNode.map { LadderModelToken.string(for: $0.persistentModelID) }
    }

    static func suggestedNodeID(for ladder: LoadTest) -> String? {
        ladder.suggestedNode.map { LadderModelToken.string(for: $0.persistentModelID) }
    }

    static func isCalledNode(_ ladder: LoadTest) -> Bool {
        ladder.calledNode != nil
    }

    static func identifier(for token: String, in ladder: LoadTest) -> PersistentIdentifier? {
        ladder.loads.first { load in
            LadderModelToken.string(for: load.persistentModelID) == token
        }?.persistentModelID
    }

    static func chargeCount(steps: [AnalysisStepInput]) -> Int {
        steps.reduce(into: 0) { count, step in
            if step.charge != nil {
                count += 1
            }
        }
    }
}
