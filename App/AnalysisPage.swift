import NodeFinderCore
import NodeFinderModels
import SwiftData
import SwiftUI

enum AnalysisPalette {
    static func danger(_ scheme: ColorScheme) -> Color {
        if scheme == .dark {
            return Color(red: 229.0 / 255.0, green: 138.0 / 255.0, blue: 128.0 / 255.0)
        }
        return Color(red: 168.0 / 255.0, green: 50.0 / 255.0, blue: 42.0 / 255.0)
    }

    static func selectionFill(_ scheme: ColorScheme) -> Color {
        ShellColor.brass.opacity(scheme == .dark ? 0.18 : 0.14)
    }

    static func nodeText(_ scheme: ColorScheme) -> Color {
        scheme == .dark ? ShellColor.sheet : .white
    }
}

struct AnalysisCard<Content: View>: View {
    let title: String
    let label: String
    let identifier: String
    @ViewBuilder var content: () -> Content

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(alignment: .firstTextBaseline) {
                Text(title)
                    .font(.system(size: 15, weight: .regular, design: .serif))
                    .foregroundStyle(ShellColor.ink)
                Spacer(minLength: 8)
                Text(label)
                    .font(.system(size: 12))
                    .foregroundStyle(ShellColor.muted)
            }
            content()
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(ShellColor.sheet, in: RoundedRectangle(cornerRadius: 10))
        .overlay {
            RoundedRectangle(cornerRadius: 10)
                .stroke(ShellColor.line, lineWidth: 1)
        }
        .accessibilityIdentifier(identifier)
    }
}

struct AnalysisEmptyPlot: View {
    let line: String
    let identifier: String
    var minHeight: CGFloat = 96

    var body: some View {
        VStack(spacing: 4) {
            Text(AnalysisCopy.emptyTitle)
                .font(.system(size: 16, weight: .regular, design: .serif))
                .foregroundStyle(ShellColor.ink)
            Text(line)
                .font(.system(size: 13))
                .foregroundStyle(ShellColor.muted)
                .multilineTextAlignment(.center)
        }
        .padding(12)
        .frame(maxWidth: .infinity, minHeight: minHeight)
        .overlay {
            RoundedRectangle(cornerRadius: 8)
                .stroke(ShellColor.line, style: StrokeStyle(lineWidth: 1, dash: [5, 4]))
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(AnalysisCopy.emptyTitle). \(line)")
        .accessibilityIdentifier(identifier)
    }
}

struct AnalysisSkipNote: View {
    let text: String
    let identifier: String

    var body: some View {
        Text(text)
            .font(.system(size: 12))
            .foregroundStyle(ShellColor.muted)
            .frame(maxWidth: .infinity, alignment: .leading)
            .accessibilityIdentifier(identifier)
    }
}

/// Analysis page: latest-ladder charts, an empty seating card, and the AMP scatter.
struct AnalysisPage: View {
    let cartridge: Cartridge?
    let ladder: LoadTest?
    @Binding var metric: AnalysisMetric
    @Binding var selectedStepID: PersistentIdentifier?
    var onSelectLoad: (PersistentIdentifier) -> Void

    var body: some View {
        GeometryReader { proxy in
            let wide = proxy.size.width >= 640
            let plotHeight: CGFloat = proxy.size.height < 560 ? 200 : 230
            if let cartridge {
                if let ladder {
                    populated(
                        cartridge: cartridge,
                        ladder: ladder,
                        wide: wide,
                        plotHeight: plotHeight,
                        width: proxy.size.width,
                        height: proxy.size.height
                    )
                } else {
                    pageEmpty(
                        title: AnalysisCopy.pageNoLadderTitle,
                        line: AnalysisCopy.pageNoLadderLine
                    )
                }
            } else {
                pageEmpty(
                    title: AnalysisCopy.pageNoCartridgeTitle,
                    line: AnalysisCopy.pageNoCartridgeLine
                )
            }
        }
    }

    private var selectedToken: String? {
        selectedStepID.map { LadderModelToken.string(for: $0) }
    }

    private func populated(
        cartridge: Cartridge,
        ladder: LoadTest,
        wide: Bool,
        plotHeight: CGFloat,
        width: CGFloat,
        height: CGFloat
    ) -> some View {
        let steps = AnalysisChartData.steps(for: ladder)
        let enough = AnalysisSeries.hasEnoughToPlot(steps: steps)
        return ScrollView {
            VStack(alignment: .leading, spacing: 12) {
                header(cartridge: cartridge, ladder: ladder, steps: steps, showSwitcher: enough)
                if enough {
                    caption(steps: steps, ladder: ladder)
                    ladderCard(steps: steps, ladder: ladder, plotHeight: plotHeight)
                    if wide {
                        HStack(alignment: .top, spacing: 12) {
                            seatingCard(tall: true)
                            ampCard(steps: steps, ladder: ladder, tall: true)
                        }
                    } else {
                        seatingCard(tall: false)
                        ampCard(steps: steps, ladder: ladder, tall: false)
                    }
                } else {
                    let count = AnalysisSeries.plottedStepCount(steps: steps)
                    let line = AnalysisCopy.tooFewStepsLine(plottableCount: count)
                    ShellEmptyState(
                        symbolName: ShellPage.analysis.emptySymbolName,
                        title: AnalysisCopy.emptyTitle,
                        line: line,
                        accessibilityIdentifier: AnalysisID.pageEmpty,
                        accessibilityLabel: "\(AnalysisCopy.emptyTitle). \(line)"
                    )
                    .frame(maxWidth: .infinity, minHeight: max(height - 180, 220))
                }
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 16)
            .frame(width: width, alignment: .leading)
        }
        .accessibilityIdentifier(AnalysisID.page)
    }

    private func pageEmpty(title: String, line: String) -> some View {
        ShellEmptyState(
            symbolName: ShellPage.analysis.emptySymbolName,
            title: title,
            line: line,
            accessibilityIdentifier: AnalysisID.pageEmpty,
            accessibilityLabel: "\(title). \(line)"
        )
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private func header(
        cartridge: Cartridge,
        ladder: LoadTest,
        steps: [AnalysisStepInput],
        showSwitcher: Bool
    ) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(cartridge.name)
                .font(.system(size: 11, weight: .regular, design: .monospaced))
                .textCase(.uppercase)
                .foregroundStyle(.secondary)
            if showSwitcher {
                ViewThatFits(in: .horizontal) {
                    HStack(alignment: .firstTextBaseline, spacing: 12) {
                        titleText
                        Spacer(minLength: 8)
                        metricPicker
                    }
                    VStack(alignment: .leading, spacing: 8) {
                        titleText
                        metricPicker
                    }
                }
            } else {
                titleText
            }
            Text(metaLine(ladder: ladder, steps: steps))
                .font(.system(size: 13))
                .foregroundStyle(ShellColor.muted)
                .accessibilityIdentifier(AnalysisID.headerMeta)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var titleText: some View {
        Text(AnalysisCopy.headerTitle)
            .font(.system(size: 24, weight: .regular, design: .serif))
            .foregroundStyle(ShellColor.ink)
            .accessibilityIdentifier(AnalysisID.headerTitle)
            .accessibilityAddTraits(.isHeader)
    }

    private var metricPicker: some View {
        Picker(AnalysisCopy.headerTitle, selection: $metric) {
            Text(AnalysisCopy.segmentFPS)
                .tag(AnalysisMetric.fps)
                .accessibilityIdentifier(AnalysisID.metricSegment(.fps))
            Text(AnalysisCopy.segmentSD)
                .tag(AnalysisMetric.sd)
                .accessibilityIdentifier(AnalysisID.metricSegment(.sd))
            Text(AnalysisCopy.segmentES)
                .tag(AnalysisMetric.es)
                .accessibilityIdentifier(AnalysisID.metricSegment(.es))
            Text(AnalysisCopy.segmentGroup)
                .tag(AnalysisMetric.group)
                .accessibilityIdentifier(AnalysisID.metricSegment(.group))
        }
        .pickerStyle(.segmented)
        .labelsHidden()
        .fixedSize()
        .accessibilityIdentifier(AnalysisID.metricPicker)
    }

    private func metaLine(ladder: LoadTest, steps: [AnalysisStepInput]) -> String {
        let date = ladder.date.map { LadderHeaderLine.date($0) } ?? ""
        let distance = ladder.distance.map { LadderNumber.yards($0) } ?? ""
        return AnalysisCopy.headerMeta(
            date: date,
            distance: distance,
            charges: AnalysisChartData.chargeCount(steps: steps)
        )
    }

    private func caption(steps: [AnalysisStepInput], ladder: LoadTest) -> some View {
        let band = AnalysisSeries.nodeBand(
            steps: steps,
            calledNodeCharge: ladder.calledNode?.charge,
            suggestedNodeCharge: ladder.suggestedNode?.charge
        )
        let sentence = AnalysisCaption.make(
            band: band,
            metric: metric,
            hasMarkedNode: AnalysisChartData.isCalledNode(ladder)
        )
        return VStack(alignment: .leading, spacing: 2) {
            Text(sentence)
                .font(.system(size: 13))
                .foregroundStyle(ShellColor.ink)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityIdentifier(AnalysisID.caption)
            Text(AnalysisCopy.captionHint)
                .font(.system(size: 13))
                .foregroundStyle(ShellColor.muted)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func ladderCard(steps: [AnalysisStepInput], ladder: LoadTest, plotHeight: CGFloat) -> some View {
        AnalysisCard(
            title: AnalysisCopy.cardTitle(metric: metric),
            label: AnalysisCopy.ladderCardLabel,
            identifier: AnalysisID.ladderChart
        ) {
            AnalysisLadderChart(
                steps: steps,
                metric: metric,
                calledNodeID: AnalysisChartData.calledNodeID(for: ladder),
                suggestedNodeID: AnalysisChartData.suggestedNodeID(for: ladder),
                calledNodeCharge: ladder.calledNode?.charge,
                suggestedNodeCharge: ladder.suggestedNode?.charge,
                nodeIsCalled: AnalysisChartData.isCalledNode(ladder),
                selectedID: selectedToken,
                plotHeight: plotHeight,
                onSelect: { token in
                    select(token: token, ladder: ladder)
                }
            )
        }
    }

    private func seatingCard(tall: Bool) -> some View {
        AnalysisCard(
            title: AnalysisCopy.seatingTitle,
            label: AnalysisCopy.seatingLabel,
            identifier: AnalysisID.seatingChart
        ) {
            AnalysisEmptyPlot(
                line: AnalysisCopy.emptySeating,
                identifier: AnalysisID.seatingEmpty,
                minHeight: tall ? 200 : 96
            )
        }
    }

    private func ampCard(steps: [AnalysisStepInput], ladder: LoadTest, tall: Bool) -> some View {
        AnalysisCard(
            title: AnalysisCopy.ampTitle,
            label: AnalysisCopy.ampLabel,
            identifier: AnalysisID.ampChart
        ) {
            AnalysisAmpChart(
                steps: steps,
                ampFlagLbf: ladder.ampFlagLbf,
                selectedID: selectedToken,
                emptyMinHeight: tall ? 200 : 96,
                onSelect: { token in
                    select(token: token, ladder: ladder)
                }
            )
        }
    }

    private func select(token: String, ladder: LoadTest) {
        guard let id = AnalysisChartData.identifier(for: token, in: ladder) else { return }
        onSelectLoad(id)
    }
}
