# Node Finder agent notes

Node Finder is a single-app repo. The Mac app is `App/`. Shared logic that must build on Linux is the Swift package `NodeFinderKit` (`Sources/NodeFinderCore`, `Sources/NodeFinderImport`, `Tests/NodeFinderCoreTests`, `Tests/NodeFinderImportTests`). There is no dependency on media-forge.

## Layout

- `App/project.yml` is the source of truth for `App/NodeFinder.xcodeproj`. Never hand-edit `project.pbxproj`. Regenerate with XcodeGen (`scripts/verify-linux.sh` does this and fails if the project changes).
- The package is named `NodeFinderKit`, not `NodeFinder`. The Xcode project and the package must not share a name.
- Core code has no AppKit, SwiftUI, or SwiftData. NodeFinderModels is the Apple-only SwiftData target (empty on Linux via canImport). NodeFinderImport is the Linux-built target with the CoreXLSX dependency (exact 0.14.2). Core stays dependency-free. The app target holds the SwiftUI shell.

## Checks

From the repo root:

```sh
scripts/verify-linux.sh
```

That runs XcodeGen, `scripts/bump-version.sh --check`, then `swift test` and `swift build` with strict concurrency and warnings as errors.

Version strings live in `App/project.yml`, `App/NodeFinder.xcodeproj/project.pbxproj`, and `CHANGELOG.md`. Keep them together. `scripts/bump-version.sh --check` fails when they disagree.

## Scope that stays out until a later phase

Charts use Swift Charts on the Analysis page only (App/ views; chart data in NodeFinderCore AnalysisSeries), no network code, no Settings scene, no Help-menu extras, no license file, no release workflow, and no UI tests. Garmin Xero import lives in NodeFinderImport. Do not insert sample SwiftData rows. The shell always opens on Charge ladder. Page selection is not persisted.

## Secrets

Do not commit API keys, tokens, or signing certificates. The app is ad-hoc signed (`CODE_SIGN_IDENTITY` is `-`) and sandboxed. The only file entitlement is user-selected read/write.
