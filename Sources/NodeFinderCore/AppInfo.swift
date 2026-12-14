/// Identity strings for Node Finder. No AppKit, SwiftUI, or SwiftData.
public enum AppInfo: Sendable {
    public static let name = "Node Finder"
    public static let bundleIdentifier = "com.arezhik.NodeFinder"
    public static let marketingVersion = "0.1.1"
    public static let buildNumber = 2

    public static var versionLabel: String {
        "\(marketingVersion) (\(buildNumber))"
    }
}
