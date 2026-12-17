import Accessibility
import Charts
import NodeFinderCore
import SwiftUI

/// Highest case peak versus sample SD. Flagged loads are triangles.
struct AnalysisAmpChart: View {
    let steps: [AnalysisStepInput]
    let ampFlagLbf: Double
    let selectedID: String?
    var emptyMinHeight: CGFloat = 96
    var onSelect: (String) -> Void

    @Environment(\.colorScheme) private var colorScheme
    @FocusState private var isFocused: Bool
    @State private var focusedID: String?

    private var points: [AmpSDPoint] {
        AnalysisSeries.ampSDPoints(steps: steps, ampFlagLbf: ampFlagLbf)
    }

    private var ordered: [AmpSDPoint] {
        points.sorted { lhs, rhs in
            if lhs.sd == rhs.sd {
                return lhs.id < rhs.id
            }
            return lhs.sd < rhs.sd
        }
    }

    var body: some View {
        if let emptyLine {
            AnalysisEmptyPlot(line: emptyLine, identifier: AnalysisID.ampEmpty, minHeight: emptyMinHeight)
        } else {
            VStack(alignment: .leading, spacing: 6) {
                chart
                if let skippedNote {
                    AnalysisSkipNote(text: skippedNote, identifier: AnalysisID.ampSkippedNote)
                }
                legend
            }
        }
    }

    private var chart: some View {
        Chart {
            RuleMark(y: .value("Flag", ampFlagLbf))
                .foregroundStyle(danger)
                .lineStyle(StrokeStyle(lineWidth: 1, dash: [4, 3]))
                .annotation(position: .top, alignment: .trailing) {
                    Text(AnalysisCopy.flagLine(lbf: ampFlagLbf))
                        .font(.system(size: 11, weight: .regular, design: .monospaced))
                        .foregroundStyle(danger)
                        .accessibilityIdentifier(AnalysisID.ampFlagLine)
                }
            ForEach(points) { (point: AmpSDPoint) in
                pointMark(point)
            }
        }
        .chartLegend(.hidden)
        .chartXScale(domain: xDomain)
        .chartYScale(domain: yDomain)
        .chartXAxis { xAxis }
        .chartYAxis { yAxis }
        .chartXAxisLabel(position: .bottom, alignment: .center) {
            Text(AnalysisCopy.axisSD)
                .accessibilityHidden(true)
        }
        .chartYAxisLabel(position: .leading, alignment: .center) {
            Text(AnalysisCopy.axisAMP)
                .accessibilityHidden(true)
        }
        .chartOverlay { (proxy: ChartProxy) in
            GeometryReader { overlayGeo in
                Rectangle()
                    .fill(Color.clear)
                    .contentShape(Rectangle())
                    .onTapGesture { location in
                        guard let token = nearestID(at: location, proxy: proxy, in: overlayGeo) else {
                            return
                        }
                        onSelect(token)
                    }
                    .accessibilityHidden(true)
            }
        }
        .frame(height: 200)
        .focusable()
        .focused($isFocused)
        .onChange(of: isFocused) { _, focused in
            if focused {
                focusedID = initialFocusID
            }
        }
        .onKeyPress(phases: .down) { press in
            handleKey(press)
        }
        .accessibilityElement(children: .contain)
        .accessibilityLabel(AnalysisCopy.ampTitle)
        .accessibilityValue(AnalysisCopy.ampLabel)
        .accessibilityChartDescriptor(descriptor)
        .accessibilityChildren {
            ForEach(ordered) { (point: AmpSDPoint) in
                Text(voiceOver(point))
                    .accessibilityIdentifier(AnalysisID.ampPoint(point.id))
                    .accessibilityAddTraits(point.id == selectedID ? .isSelected : [])
            }
        }
    }

    private var xAxis: some AxisContent {
        AxisMarks(values: xTicks) { value in
            AxisGridLine()
            AxisTick()
            AxisValueLabel {
                if let number = value.as(Double.self) {
                    Text(AnalysisCopy.wholeNumber(number))
                        .accessibilityHidden(true)
                }
            }
        }
    }

    private var yAxis: some AxisContent {
        AxisMarks(position: .leading, values: AnalysisAxis.tickValues(in: yDomain)) { value in
            AxisGridLine()
            AxisValueLabel {
                if let number = value.as(Double.self) {
                    Text(AnalysisCopy.wholeNumber(number))
                        .accessibilityHidden(true)
                }
            }
        }
    }

    @ChartContentBuilder
    private func pointMark(_ point: AmpSDPoint) -> some ChartContent {
        PointMark(
            x: .value("SD", point.sd),
            y: .value("AMP", point.maxAmp)
        )
        .symbol(point.flagged ? .triangle : .circle)
        .symbolSize(point.flagged ? 90 : 64)
        .foregroundStyle(point.flagged ? danger : ShellColor.ink)
        .annotation(position: .overlay) {
            if point.id == selectedID || (isFocused && point.id == focusedID) {
                selectionRing(focused: isFocused && point.id == focusedID)
            }
        }
    }

    private func selectionRing(focused: Bool) -> some View {
        ZStack {
            if focused {
                Circle()
                    .stroke(Color.accentColor, lineWidth: 2)
                    .frame(width: 22, height: 22)
            }
            Circle()
                .fill(AnalysisPalette.selectionFill(colorScheme))
                .frame(width: 17, height: 17)
            Circle()
                .stroke(Color.accentColor, lineWidth: 2)
                .frame(width: 17, height: 17)
        }
        .allowsHitTesting(false)
    }

    private var legend: some View {
        HStack(spacing: 16) {
            HStack(spacing: 6) {
                Circle()
                    .fill(ShellColor.ink)
                    .frame(width: 8, height: 8)
                    .accessibilityHidden(true)
                Text(AnalysisCopy.legendLoad)
            }
            HStack(spacing: 6) {
                Image(systemName: "triangle.fill")
                    .font(.system(size: 9))
                    .foregroundStyle(danger)
                    .accessibilityHidden(true)
                Text(AnalysisCopy.legendFlagged(lbf: ampFlagLbf))
            }
        }
        .font(.system(size: 12))
        .foregroundStyle(ShellColor.muted)
        .accessibilityElement(children: .combine)
        .accessibilityIdentifier(AnalysisID.ampLegend)
    }

    private var danger: Color {
        AnalysisPalette.danger(colorScheme)
    }

    private var emptyLine: String? {
        guard points.isEmpty else { return nil }
        let charged = steps.filter { $0.charge != nil }
        let anyPeak = charged.contains { !$0.ampPeaks.isEmpty }
        if !anyPeak {
            return AnalysisCopy.emptyAMP
        }
        return AnalysisCopy.emptySD
    }

    private var skippedNote: String? {
        guard points.count >= 2 else { return nil }
        let plottedIDs = Set(points.map(\.id))
        var missingPeak: [Double] = []
        var missingSD: [Double] = []
        for step in steps {
            guard let charge = step.charge, !plottedIDs.contains(step.id) else { continue }
            if step.ampPeaks.max() == nil {
                missingPeak.append(charge)
            } else {
                missingSD.append(charge)
            }
        }
        var sentences: [String] = []
        if let sentence = skipSentence(charges: missingPeak, noun: AnalysisCopy.nounAMPPeak) {
            sentences.append(sentence)
        }
        if let sentence = skipSentence(charges: missingSD, noun: AnalysisCopy.nounSD) {
            sentences.append(sentence)
        }
        guard !sentences.isEmpty else { return nil }
        return sentences.joined(separator: " ")
    }

    private func skipSentence(charges: [Double], noun: String) -> String? {
        switch charges.count {
        case 0:
            return nil
        case 1:
            return AnalysisCopy.skippedOne(charge: LadderNumber.charge(charges[0]), noun: noun)
        default:
            return AnalysisCopy.skippedMany(count: charges.count, noun: noun)
        }
    }

    private var xTickMax: Double {
        let peak = points.map(\.sd).max() ?? 0
        return max(8, ceil(peak / 2) * 2)
    }

    private var xTicks: [Double] {
        Array(stride(from: 0.0, through: xTickMax, by: 2.0))
    }

    private var xDomain: ClosedRange<Double> {
        -0.5...(xTickMax + 0.5)
    }

    private var yDomain: ClosedRange<Double> {
        let values = points.map(\.maxAmp) + [ampFlagLbf]
        return AnalysisAxis.valueDomain(values)
    }

    private var initialFocusID: String? {
        if let selectedID, ordered.contains(where: { $0.id == selectedID }) {
            return selectedID
        }
        return ordered.first?.id
    }

    private func voiceOver(_ point: AmpSDPoint) -> String {
        AnalysisCopy.ampPointVoiceOver(
            charge: point.charge,
            sd: point.sd,
            maxAmp: point.maxAmp,
            flagged: point.flagged,
            isSelected: point.id == selectedID
        )
    }

    private var descriptor: AmpChartDescriptor {
        AmpChartDescriptor(
            xDomain: xDomain,
            yDomain: yDomain,
            points: ordered.map { point in
                AmpChartDescriptor.Point(
                    x: point.sd,
                    y: point.maxAmp,
                    label: voiceOver(point)
                )
            }
        )
    }

    private func nearestID(at location: CGPoint, proxy: ChartProxy, in geometry: GeometryProxy) -> String? {
        let origin = AnalysisPlot.plotOrigin(proxy: proxy, geometry: geometry)
        let x = location.x - origin.x
        let y = location.y - origin.y
        var bestID: String?
        var bestDistance = CGFloat.greatestFiniteMagnitude
        for point in points {
            guard let px = proxy.position(forX: point.sd),
                  let py = proxy.position(forY: point.maxAmp) else { continue }
            let distance = hypot(px - x, py - y)
            if distance <= 24, distance < bestDistance {
                bestID = point.id
                bestDistance = distance
            }
        }
        return bestID
    }

    private func handleKey(_ press: KeyPress) -> KeyPress.Result {
        switch press.key {
        case .leftArrow:
            moveFocus(-1)
            return .handled
        case .rightArrow:
            moveFocus(1)
            return .handled
        case .home:
            focusedID = ordered.first?.id
            return .handled
        case .end:
            focusedID = ordered.last?.id
            return .handled
        case .return, .space:
            if let focusedID {
                onSelect(focusedID)
            }
            return .handled
        case .escape:
            isFocused = false
            return .handled
        default:
            return .ignored
        }
    }

    private func moveFocus(_ delta: Int) {
        let ids = ordered.map(\.id)
        guard !ids.isEmpty else { return }
        let current = focusedID.flatMap { ids.firstIndex(of: $0) } ?? (delta > 0 ? -1 : 0)
        let next = min(max(current + delta, 0), ids.count - 1)
        focusedID = ids[next]
    }
}

struct AmpChartDescriptor: AXChartDescriptorRepresentable {
    struct Point: Sendable {
        var x: Double
        var y: Double
        var label: String
    }

    var xDomain: ClosedRange<Double>
    var yDomain: ClosedRange<Double>
    var points: [Point]

    func makeChartDescriptor() -> AXChartDescriptor {
        let xAxis = AXNumericDataAxisDescriptor(
            title: AnalysisCopy.axisSD,
            range: xDomain,
            gridlinePositions: []
        ) { value in
            AnalysisCopy.wholeNumber(value)
        }
        let yAxis = AXNumericDataAxisDescriptor(
            title: AnalysisCopy.axisAMP,
            range: yDomain,
            gridlinePositions: []
        ) { value in
            AnalysisCopy.wholeNumber(value)
        }
        let series = AXDataSeriesDescriptor(
            name: AnalysisCopy.ampTitle,
            isContinuous: false,
            dataPoints: points.map { point in
                AXDataPoint(x: point.x, y: point.y, label: point.label)
            }
        )
        return AXChartDescriptor(
            title: AnalysisCopy.ampTitle,
            summary: AnalysisCopy.ampLabel,
            xAxis: xAxis,
            yAxis: yAxis,
            series: [series]
        )
    }
}
