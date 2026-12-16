import SwiftUI

enum ShellColor {
    static let paper = Color("Paper")
    static let sheet = Color("Sheet")
    static let ink = Color("Ink")
    static let muted = Color("Muted")
    static let line = Color("Line")
    static let brass = Color("BrassSoft")
}

/// One empty state: a 40 pt symbol hidden from VoiceOver, a serif title, and a secondary line.
struct ShellEmptyState: View {
    let symbolName: String
    let title: String
    let line: String
    let accessibilityIdentifier: String
    let accessibilityLabel: String

    var body: some View {
        ContentUnavailableView {
            Label {
                Text(title)
                    .font(.system(size: 20, weight: .regular, design: .serif))
                    .foregroundStyle(ShellColor.ink)
            } icon: {
                Image(systemName: symbolName)
                    .font(.system(size: 40, weight: .ultraLight))
                    .foregroundStyle(ShellColor.muted)
                    .accessibilityHidden(true)
            }
        } description: {
            Text(line)
                .font(.system(size: 13))
                .foregroundStyle(ShellColor.muted)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(accessibilityLabel)
        .accessibilityIdentifier(accessibilityIdentifier)
    }
}
