import Foundation

/// User-facing Analysis page copy and accessibility identifiers.
/// No AppKit, SwiftUI, or SwiftData. The middle dot is U+00B7, matching LadderCopy.
public enum AnalysisCopy {
    public static let sidebarRow = "Analysis"
    public static let headerTitle = "Analysis"
    public static let ladderCardLabel = "Latest ladder"
    public static let flatBandLabel = "FLAT"
    public static let nodeAnnotation = "Node"
    public static let suggestedNodeAnnotation = "Suggested node"
    public static let captionNoNode = "No flat spot found in this ladder yet."
    public static let captionOtherMetrics = "Same ladder, other yardstick. The FPS rule is what calls the node."
    public static let captionHint = "Click a point to open the load."
    public static let seatingTitle = "Seating depth"
    public static let seatingLabel = "Group by off lands"
    public static let ampTitle = "AMP force and SD"
    public static let ampLabel = "Highest case peak per load"
    public static let legendLoad = "Load"
    public static let emptyTitle = "Not enough to plot"
    public static let emptySeating = "No seating depth test is logged for this cartridge."
    public static let emptyGroup = "No group sizes are logged in this ladder."
    public static let emptySD = "Each charge needs at least two shots for SD."
    public static let emptyShots = "No shots are kept in this ladder."
    public static let emptyAMP = "No AMP peaks are logged in this ladder."
    public static let pageNoCartridgeTitle = "Choose a Cartridge"
    public static let pageNoCartridgeLine = "Select a cartridge in the sidebar to see its charts."
    public static let pageNoLadderTitle = "Not enough to plot"
    public static let pageNoLadderLine = "Log a charge ladder to compare FPS, SD and AMP force for this cartridge."
    public static let inspectorEmptyTitle = "No Load Selected"
    public static let inspectorEmptyLine = "Click a point in a chart to see that load."

    public static let axisCharge = "Charge (gr)"
    public static let axisFPS = "FPS"
    public static let axisSD = "SD (fps)"
    public static let axisES = "ES (fps)"
    public static let axisGroup = "Group (in)"
    public static let axisOffLands = "Off lands (in)"
    public static let axisAMP = "AMP peak (lbf)"

    public static let segmentFPS = "FPS"
    public static let segmentSD = "SD"
    public static let segmentES = "ES"
    public static let segmentGroup = "Group"

    public static let nounGroupSize = "group size"
    public static let nounSD = "SD"
    public static let nounKeptShots = "kept shots"
    public static let nounAMPPeak = "AMP peak"

    public static let dot = "\u{00B7}"

    public static func headerMeta(date: String, distance: String, charges: Int) -> String {
        let chargeLabel = charges == 1 ? "1 charge" : "\(charges) charges"
        return "Latest ladder \(dot) \(date) \(dot) \(distance) \(dot) \(chargeLabel)"
    }

    public static func cardTitle(metric: AnalysisMetric) -> String {
        switch metric {
        case .fps:
            "FPS by charge"
        case .sd:
            "SD by charge"
        case .es:
            "ES by charge"
        case .group:
            "Group by charge"
        }
    }

    public static func yAxisTitle(metric: AnalysisMetric) -> String {
        switch metric {
        case .fps:
            axisFPS
        case .sd:
            axisSD
        case .es:
            axisES
        case .group:
            axisGroup
        }
    }

    public static func nodeAnnotation(isCalled: Bool) -> String {
        isCalled ? nodeAnnotation : suggestedNodeAnnotation
    }

    public static func captionRise(first: String, node: String, rise: String) -> String {
        "\(first) and \(node) stay close, then \(rise) rises. That flat is the node."
    }

    public static func captionNoRise(first: String, node: String) -> String {
        "\(first) and \(node) stay close. That flat is the node."
    }

    public static func flagLine(lbf: Double) -> String {
        "Flag \(wholeNumber(lbf)) lbf"
    }

    public static func legendFlagged(lbf: Double) -> String {
        "Flagged: peak at or above \(wholeNumber(lbf)) lbf"
    }

    public static func skippedOne(charge: String, noun: String) -> String {
        "\(charge) gr has no \(noun) and is not plotted."
    }

    public static func skippedMany(count: Int, noun: String) -> String {
        "\(count) charges have no \(noun) and are not plotted."
    }

    public static func tooFewStepsLine(plottableCount: Int) -> String {
        "Log shots for at least two charges to draw the charts. This ladder has \(plottableCount)."
    }

    public static func skippedNoun(metric: AnalysisMetric) -> String {
        switch metric {
        case .group:
            nounGroupSize
        case .sd:
            nounSD
        case .fps, .es:
            nounKeptShots
        }
    }

    /// Ladder and group points. Parts are appended only when they apply.
    /// Group reads "group 0.39 inches". FPS, SD and ES spell out feet per second.
    public static func ladderPointVoiceOver(
        charge: Double,
        metric: AnalysisMetric,
        value: Double,
        isNode: Bool,
        isSuggestedNode: Bool,
        inFlatPair: Bool,
        isSelected: Bool
    ) -> String {
        var parts = ["\(LadderNumber.charge(charge)) grains"]
        switch metric {
        case .group:
            parts.append("group \(groupInches(value)) inches")
        case .fps:
            parts.append("\(wholeNumber(value)) feet per second")
        case .sd:
            parts.append("\(oneDecimal(value)) feet per second")
        case .es:
            parts.append("\(wholeNumber(value)) feet per second")
        }
        if isNode {
            parts.append(isSuggestedNode ? "suggested node" : "node")
        }
        if inFlatPair {
            parts.append("flat pair")
        }
        if isSelected {
            parts.append("selected")
        }
        return parts.joined(separator: ", ")
    }

    /// AMP scatter point. ", flagged" and ", selected" are added only when true.
    public static func ampPointVoiceOver(
        charge: Double,
        sd: Double,
        maxAmp: Double,
        flagged: Bool,
        isSelected: Bool
    ) -> String {
        var text = "\(LadderNumber.charge(charge)) grains, SD \(oneDecimal(sd)) feet per second, AMP peak \(wholeNumber(maxAmp)) pounds-force"
        if flagged {
            text += ", flagged"
        }
        if isSelected {
            text += ", selected"
        }
        return text
    }

    public static func axisValue(_ value: Double, metric: AnalysisMetric) -> String {
        switch metric {
        case .fps, .es:
            wholeNumber(value)
        case .sd:
            oneDecimal(value)
        case .group:
            groupInches(value)
        }
    }

    public static func wholeNumber(_ value: Double) -> String {
        String(Int(value.rounded()))
    }

    public static func oneDecimal(_ value: Double) -> String {
        String(format: "%.1f", locale: Locale(identifier: "en_US_POSIX"), value)
    }

    public static func groupInches(_ value: Double) -> String {
        String(format: "%.2f", locale: Locale(identifier: "en_US_POSIX"), value)
    }
}

public enum AnalysisID {
    public static let page = "nodeFinder.analysis.page"
    public static let headerTitle = "nodeFinder.analysis.header.title"
    public static let headerMeta = "nodeFinder.analysis.header.meta"
    public static let metricPicker = "nodeFinder.analysis.metricPicker"
    public static let caption = "nodeFinder.analysis.caption"
    public static let ladderChart = "nodeFinder.analysis.ladderChart"
    public static let nodeLabel = "nodeFinder.analysis.ladderChart.nodeLabel"
    public static let flatBand = "nodeFinder.analysis.ladderChart.flatBand"
    public static let ladderSkippedNote = "nodeFinder.analysis.ladderChart.skippedNote"
    public static let ladderEmpty = "nodeFinder.analysis.ladderChart.emptyState"
    public static let seatingChart = "nodeFinder.analysis.seatingChart"
    public static let seatingEmpty = "nodeFinder.analysis.seatingChart.emptyState"
    public static let ampChart = "nodeFinder.analysis.ampChart"
    public static let ampFlagLine = "nodeFinder.analysis.ampChart.flagLine"
    public static let ampLegend = "nodeFinder.analysis.ampChart.legend"
    public static let ampSkippedNote = "nodeFinder.analysis.ampChart.skippedNote"
    public static let ampEmpty = "nodeFinder.analysis.ampChart.emptyState"
    public static let pageEmpty = "nodeFinder.page.analysis.emptyState"

    public static func metricSegment(_ metric: AnalysisMetric) -> String {
        "nodeFinder.analysis.metricPicker.\(metric.rawValue)"
    }

    public static func ladderPoint(_ loadID: String) -> String {
        "nodeFinder.analysis.ladderChart.point.\(loadID)"
    }

    public static func ampPoint(_ loadID: String) -> String {
        "nodeFinder.analysis.ampChart.point.\(loadID)"
    }
}
