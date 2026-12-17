# Changelog

All notable changes to this app. Format: https://keepachangelog.com/en/1.1.0/ Versions: https://semver.org/

## [Unreleased]

## [0.4.0] - 2026-12-16 (build 7)
### Added
- Phase 4 PR B: Analysis page with Swift Charts (FPS, SD, ES and Group by charge with the node and flat pair, AMP force and SD scatter, seating card placeholder, click a point to open the load). (#6)

## [0.3.1] - 2026-12-16 (build 6)
### Added
- Phase 4 PR A: analysis chart data in NodeFinderCore (ladder series per metric, node band, AMP vs SD points, plot rules, caption).

## [0.3.0] - 2026-12-15 (build 5)
### Added
- Phase 3 PR C: log a ladder, part 2 (cards view and switcher, node badge and lines, load inspector with shot exclusion, AMP warning and Call node, Edit Step, minimum size).

## [0.2.0] - 2026-12-15 (build 4)
### Added
- Phase 3 PR B: log a ladder, part 1 (cartridge list, New Cartridge, Start a Charge Ladder, Log Group with Garmin import and shot picker, Rows view, deletes).

## [0.1.2] - 2026-12-14 (build 3)
### Fixed
- Phase 3 PR A: Garmin Xero .xlsx import engine, AMP list parser and schema V3 (ladder AMP threshold, lot text fields); no visible change.

## [0.1.1] - 2026-12-14 (build 2)
### Fixed
- Phase 2: data model and statistics (SwiftData models, mean, SD, ES and node rule); no visible change.
- Signed CI builds with the sandbox entitlements as one universal build, and the data store is now an explicit NodeFinder.store.

## [0.1.0] - 2026-12-13 (build 1)

### Added

- Initial Node Finder shell for macOS 15: a sandboxed, offline window with a sidebar, a page, and an inspector. (build 1)
