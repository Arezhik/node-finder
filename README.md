# node-finder

Mac app for helping accurize load rounds.

## Build

Node Finder is a native macOS 15 app. Open `App/NodeFinder.xcodeproj` and run the NodeFinder scheme. The Xcode project is generated from `App/project.yml` with XcodeGen. Do not edit `project.pbxproj` by hand.

Shared types and the Linux tests live in the `NodeFinderKit` package (`Sources/NodeFinderCore`). The app is sandboxed, offline, and ad-hoc signed. Version 0.1.0 (build 1).

On Linux, from the repo root:

```sh
scripts/verify-linux.sh
```

That regenerates the Xcode project, checks it matches what is checked in, and runs `swift test` and `swift build` with strict concurrency and warnings as errors.
