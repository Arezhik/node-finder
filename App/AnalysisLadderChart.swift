import Accessibility
import Charts
import NodeFinderCore
import SwiftUI

/// Charge-ladder line chart. Gaps break the line. Click selects; there is no hover label.
struct AnalysisLadderChart: View {
    let steps: [AnalysisStepInput]
    let metric: AnalysisMetric
    let calledNodeID: String?
    let suggestedNodeID: String?
    let calledNodeCharge: Double?
    let suggestedNodeCharge: Double?
    let nodeIsCalled: Bool
    let selectedID: String?
    var plotHeight: CGFloat = 230
    var onSelect: (String) -> Void

    @Environment(\.colorScheme) private var colorScheme
    @FocusState private var isFocused: Bool
    @State private var focusedID: String?

    private var points: [LadderChartPoint] {
        AnalysisSeries.ladderPoints(
            steps: steps,
            metric: metric,
            calledNodeID: calledNodeID,
            suggestedNodeID: suggestedNodeID
        )
    }

    private var band: NodeBand? {
        AnalysisSeries.nodeBand(
            steps: steps,
            calledNodeCharge: calledNodeCharge,
            suggestedNodeCharge: suggestedNodeCharge
        )
    }

    private var caption: String {
        AnalysisCaption.make(band: band, metric: metric, hasMarkedNode: nodeIsCalled)
    }

    private var plotted: [LadderChartPoint] {
        points.filter { $0.value != nil }
    }

    private var hasData: Bool {
        AnalysisSeries.metricHasData(points: points)
    }

    var body: some View {
        if hasData {
            VStack(alignment: .leading, spacing: 6) {
                chart
                if let skippedNote {
                    AnalysisSkipNote(text: skippedNote, identifier: AnalysisID.ladderSkippedNote)
                }
            }
        } else {
            AnalysisEmptyPlot(line: emptyLine, identifier: AnalysisID.ladderEmpty)
        }
    }

    private var chart: some View {
        GeometryReader { geo in
            Chart {
                bandMarks(plotWidth: geo.size.width)
                ForEach(plotted) { (point: LadderChartPoint) in
                    lineMark(point)
                    pointMark(point)
                    if point.isNode {
                        nodeLabel(point)
                    }
                }
            }
            .chartLegend(.hidden)
            .chartXScale(domain: xDomain)
            .chartYScale(domain: yDomain)
            .chartXAxis { xAxis }
            .chartYAxis { yAxis }
            .chartXAxisLabel(position: .bottom, alignment: .center) {
                Text(AnalysisCopy.axisCharge)
                    .accessibilityHidden(true)
            }
            .chartYAxisLabel(position: .leading, alignment: .center) {
                Text(AnalysisCopy.yAxisTitle(metric: metric))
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
            .animation(.easeInOut(duration: 0.3), value: metric)
        }
        .frame(height: plotHeight)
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
        .accessibilityLabel(AnalysisCopy.cardTitle(metric: metric))
        .accessibilityValue(caption)
        .accessibilityChartDescriptor(descriptor)
        .accessibilityChildren {
            ForEach(plotted) { (point: LadderChartPoint) in
                Text(voiceOver(point))
                    .accessibilityIdentifier(AnalysisID.ladderPoint(point.id))
                    .accessibilityAddTraits(point.id == selectedID ? .isSelected : [])
            }
        }
    }

    private var xAxis: some AxisContent {
        AxisMarks(values: points.map(\.charge)) { value in
            AxisGridLine()
            AxisTick()
            AxisValueLabel {
                if let charge = value.as(Double.self) {
                    Text(LadderNumber.charge(charge))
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
                    Text(AnalysisCopy.axisValue(number, metric: metric))
                        .accessibilityHidden(true)
                }
            }
        }
    }

    @ChartContentBuilder
    private func bandMarks(plotWidth: CGFloat) -> some ChartContent {
        if let band {
            let span = AnalysisAxis.bandSpan(
                band: band,
                charges: points.map(\.charge),
                domain: xDomain,
                plotWidth: plotWidth
            )
            RectangleMark(
                xStart: .value("Charge", span.start),
                xEnd: .value("Charge", span.end),
                yStart: .value("Low", yDomain.lowerBound),
                yEnd: .value("High", yDomain.upperBound)
            )
            .foregroundStyle(Color.accentColor.opacity(0.13))
            .annotation(position: .bottom) {
                Text(AnalysisCopy.flatBandLabel)
                    .font(.system(size: 10, weight: .regular, design: .monospaced))
                    .foregroundStyle(ShellColor.muted)
                    .accessibilityHidden(true)
                    .accessibilityIdentifier(AnalysisID.flatBand)
            }
        }
    }

    @ChartContentBuilder
    private func lineMark(_ point: LadderChartPoint) -> some ChartContent {
        if let value = point.value {
            LineMark(
                x: .value("Charge", point.charge),
                y: .value(AnalysisCopy.yAxisTitle(metric: metric), value),
                series: .value("Segment", point.segment)
            )
            .foregroundStyle(Color.primary)
            .lineStyle(StrokeStyle(lineWidth: 1.8))
            .interpolationMethod(.linear)
        }
    }

    @ChartContentBuilder
    private func pointMark(_ point: LadderChartPoint) -> some ChartContent {
        if let value = point.value {
            PointMark(
                x: .value("Charge", point.charge),
                y: .value(AnalysisCopy.yAxisTitle(metric: metric), value)
            )
            .symbolSize(1)
            .foregroundStyle(Color.clear)
            .annotation(position: .overlay) {
                glyph(for: point)
            }
        }
    }

    @ChartContentBuilder
    private func nodeLabel(_ point: LadderChartPoint) -> some ChartContent {
        if let value = point.value {
            PointMark(
                x: .value("Charge", point.charge),
                y: .value(AnalysisCopy.yAxisTitle(metric: metric), value)
            )
            .opacity(0)
            .annotation(position: .top, spacing: 6) {
                Text(AnalysisCopy.nodeAnnotation(isCalled: nodeIsCalled))
                    .font(.system(size: 11, weight: .semibold))
                    .padding(.horizontal, 6)
                    .padding(.vertical, 2)
                    .background(Color.accentColor, in: Capsule())
                    .foregroundStyle(AnalysisPalette.nodeText(colorScheme))
                    .accessibilityIdentifier(AnalysisID.nodeLabel)
            }
        }
    }

    private func glyph(for point: LadderChartPoint) -> some View {
        let selected = point.id == selectedID
        let focused = isFocused && point.id == focusedID
        return ZStack {
            if focused {
                Circle()
                    .stroke(Color.accentColor, lineWidth: 2)
                    .frame(width: 22, height: 22)
            }
            if selected {
                Circle()
                    .fill(AnalysisPalette.selectionFill(colorScheme))
                    .frame(width: 17, height: 17)
                Circle()
                    .stroke(Color.accentColor, lineWidth: 2)
                    .frame(width: 17, height: 17)
            }
            if point.isNode {
                Circle()
                    .fill(ShellColor.sheet)
                    .frame(width: 14, height: 14)
                Circle()
                    .fill(Color.accentColor)
                    .frame(width: 11, height: 11)
            } else {
                Circle()
                    .fill(ShellColor.sheet)
                    .frame(width: 10, height: 10)
                Circle()
                    .fill(Color.primary)
                    .frame(width: 7.6, height: 7.6)
            }
        }
        .allowsHitTesting(false)
    }

    private var xDomain: ClosedRange<Double> {
        AnalysisAxis.chargeDomain(points.map(\.charge))
    }

    private var yDomain: ClosedRange<Double> {
        AnalysisAxis.valueDomain(plotted.compactMap(\.value))
    }

    private var emptyLine: String {
        switch metric {
        case .group:
            AnalysisCopy.emptyGroup
        case .sd:
            AnalysisCopy.emptySD
        case .fps, .es:
            AnalysisCopy.emptyShots
        }
    }

    private var skippedNote: String? {
        let missing = points.filter { $0.value == nil }
        guard plotted.count >= 2, !missing.isEmpty else { return nil }
        let noun = AnalysisCopy.skippedNoun(metric: metric)
        if missing.count == 1, let charge = missing.first?.charge {
            return AnalysisCopy.skippedOne(charge: LadderNumber.charge(charge), noun: noun)
        }
        return AnalysisCopy.skippedMany(count: missing.count, noun: noun)
    }

    private var initialFocusID: String? {
        if let selectedID, plotted.contains(where: { $0.id == selectedID }) {
            return selectedID
        }
        if let node = plotted.first(where: \.isNode) {
            return node.id
        }
        return plotted.first?.id
    }

    private func voiceOver(_ point: LadderChartPoint) -> String {
        guard let value = point.value else { return "" }
        return AnalysisCopy.ladderPointVoiceOver(
            charge: point.charge,
            metric: metric,
            value: value,
            isNode: point.isNode,
            isSuggestedNode: point.isNode && !nodeIsCalled,
            inFlatPair: inFlatPair(point.charge),
            isSelected: point.id == selectedID
        )
    }

    private func inFlatPair(_ charge: Double) -> Bool {
        guard let band else { return false }
        return abs(charge - band.firstCharge) <= 0.001 || abs(charge - band.nodeCharge) <= 0.001
    }

    private var descriptor: LadderChartDescriptor {
        LadderChartDescriptor(
            title: AnalysisCopy.cardTitle(metric: metric),
            summary: caption,
            metric: metric,
            xDomain: xDomain,
            yDomain: yDomain,
            points: plotted.compactMap { point in
                guard let value = point.value else { return nil }
                return LadderChartDescriptor.Point(x: point.charge, y: value, label: voiceOver(point))
            }
        )
    }

    private func nearestID(at location: CGPoint, proxy: ChartProxy, in geometry: GeometryProxy) -> String? {
        let origin = AnalysisPlot.plotOrigin(proxy: proxy, geometry: geometry)
        let x = location.x - origin.x
        let y = location.y - origin.y
        var bestID: String?
        var bestDistance = CGFloat.greatestFiniteMagnitude
        for point in plotted {
            guard let value = point.value,
                  let px = proxy.position(forX: point.charge),
                  let py = proxy.position(forY: value) else { continue }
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
            focusedID = plotted.first?.id
            return .handled
        case .end:
            focusedID = plotted.last?.id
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
        let ids = plotted.map(\.id)
        guard !ids.isEmpty else { return }
        let current = focusedID.flatMap { ids.firstIndex(of: $0) } ?? (delta > 0 ? -1 : 0)
        let next = min(max(current + delta, 0), ids.count - 1)
        focusedID = ids[next]
    }
}

enum AnalysisAxis {
    static func chargeDomain(_ charges: [Double]) -> ClosedRange<Double> {
        guard let low = charges.min(), let high = charges.max() else { return 0...1 }
        let span = high - low
        let pad = span > 0.000_1 ? span * 0.08 : 0.2
        return (low - pad)...(high + pad)
    }

    static func valueDomain(_ values: [Double]) -> ClosedRange<Double> {
        guard let low = values.min(), let high = values.max() else { return 0...1 }
        let span = high - low
        if span < 0.000_001 {
            let pad = max(abs(high) * 0.15, 1)
            return (low - pad)...(high + pad)
        }
        let pad = span * 0.15
        return (low - pad)...(high + pad)
    }

    static func tickValues(in domain: ClosedRange<Double>) -> [Double] {
        let span = domain.upperBound - domain.lowerBound
        guard span > 0, span.isFinite else { return [domain.lowerBound] }
        let step = niceStep(span / 4.5)
        guard step > 0 else { return [domain.lowerBound] }
        var cursor = ceil((domain.lowerBound / step) - 0.000_001) * step
        var ticks: [Double] = []
        while cursor <= domain.upperBound + step * 0.001, ticks.count < 8 {
            ticks.append(cursor)
            cursor += step
        }
        return ticks.isEmpty ? [domain.lowerBound] : ticks
    }

    static func niceStep(_ raw: Double) -> Double {
        guard raw > 0, raw.isFinite else { return 1 }
        let exponent = floor(log10(raw))
        let magnitude = pow(10, exponent)
        let residual = raw / magnitude
        let nice: Double
        if residual <= 1 {
            nice = 1
        } else if residual <= 2 {
            nice = 2
        } else if residual <= 2.5 {
            nice = 2.5
        } else if residual <= 5 {
            nice = 5
        } else {
            nice = 10
        }
        return nice * magnitude
    }

    static func bandSpan(
        band: NodeBand,
        charges: [Double],
        domain: ClosedRange<Double>,
        plotWidth: CGFloat
    ) -> (start: Double, end: Double) {
        let span = max(domain.upperBound - domain.lowerBound, 0.000_1)
        let width = max(plotWidth, 1)
        let maxPad = (10 / width) * span
        let previous = charges.filter { $0 < band.firstCharge - 0.000_5 }.max() ?? band.firstCharge
        let next = charges.filter { $0 > band.nodeCharge + 0.000_5 }.min() ?? band.nodeCharge
        let startPad = min(max((band.firstCharge - previous) / 2, 0), maxPad)
        let endPad = min(max((next - band.nodeCharge) / 2, 0), maxPad)
        return (band.firstCharge - startPad, band.nodeCharge + endPad)
    }
}

enum AnalysisPlot {
    /// Plot-area origin in the overlay's coordinate space.
    /// `ChartProxy.plotFrame` is an `Anchor<CGRect>` resolved by the overlay geometry.
    static func plotOrigin(proxy: ChartProxy, geometry: GeometryProxy) -> CGPoint {
        guard let anchor = proxy.plotFrame else { return .zero }
        return geometry[anchor].origin
    }
}

struct LadderChartDescriptor: AXChartDescriptorRepresentable {
    struct Point: Sendable {
        var x: Double
        var y: Double
        var label: String
    }

    var title: String
    var summary: String
    var metric: AnalysisMetric
    var xDomain: ClosedRange<Double>
    var yDomain: ClosedRange<Double>
    var points: [Point]

    func makeChartDescriptor() -> AXChartDescriptor {
        let yTitle = AnalysisCopy.yAxisTitle(metric: metric)
        let metric = metric
        let xAxis = AXNumericDataAxisDescriptor(
            title: AnalysisCopy.axisCharge,
            range: xDomain,
            gridlinePositions: []
        ) { value in
            LadderNumber.charge(value)
        }
        let yAxis = AXNumericDataAxisDescriptor(
            title: yTitle,
            range: yDomain,
            gridlinePositions: []
        ) { value in
            AnalysisCopy.axisValue(value, metric: metric)
        }
        let series = AXDataSeriesDescriptor(
            name: title,
            isContinuous: true,
            dataPoints: points.map { point in
                AXDataPoint(x: point.x, y: point.y, label: point.label)
            }
        )
        return AXChartDescriptor(
            title: title,
            summary: summary,
            xAxis: xAxis,
            yAxis: yAxis,
            series: [series]
        )
    }
}
