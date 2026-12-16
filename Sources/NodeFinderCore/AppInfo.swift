/// Identity strings for Node Finder. No AppKit, SwiftUI, or SwiftData.
/// `marketingVersion` and `buildNumber` stay in lockstep with App/project.yml.
public enum AppInfo: Sendable {
    public static let name = "Node Finder"
    public static let bundleIdentifier = "com.arezhik.NodeFinder"
    public static let marketingVersion = "0.2.0"
    public static let buildNumber = 4

    public static var versionLabel: String {
        "\(marketingVersion) (\(buildNumber))"
    }
}
