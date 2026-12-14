/// Identity strings for Node Finder. No AppKit, SwiftUI, or SwiftData.
public enum AppInfo: Sendable {
    public static let name = "Node Finder"
    public static let bundleIdentifier = "com.arezhik.NodeFinder"
    public static let marketingVersion = "0.1.0"
    public static let buildNumber = 1

    public static var versionLabel: String {
        "\(marketingVersion) (\(buildNumber))"
    }
}
