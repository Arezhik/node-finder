#!/usr/bin/env bash
# verify-linux.sh: Linux-host verification for the Node Finder repo.
#
# Usage (from the repo root):
#   scripts/verify-linux.sh
#
# Regenerates App/NodeFinder.xcodeproj with XcodeGen when a binary is available,
# fails if that changes the checked-in project, checks the version files agree,
# then runs strict swift test and swift build. When swift is not on PATH, it
# prints those commands and exits 0. Missing xcodegen is not a failure: GitHub
# Actions Linux containers do not have this binary.
set -euo pipefail

REPO="$(cd "$(dirname "$0")/.." && pwd)"
cd "$REPO"

if [ "${1:-}" = "-h" ] || [ "${1:-}" = "--help" ]; then
  awk 'NR > 1 && /^#/ { sub(/^# ?/, ""); print; next } NR > 1 { exit }' "$0"
  exit 0
fi

if [ "$#" -gt 0 ]; then
  echo "verify-linux: unexpected extra arguments: $*" >&2
  exit 1
fi

echo "verify-linux: scope check (Swift Charts in App/ only, no network code)"
if grep -R -n -E 'import Network|URLSession|NWConnection|NWBrowser' App Sources --include='*.swift'; then
  echo "verify-linux: network code is out of scope" >&2
  exit 1
fi
if grep -R -n -E 'import Charts' Sources --include='*.swift'; then
  echo "verify-linux: Swift Charts belongs in App/ views only" >&2
  exit 1
fi
if grep -q 'com.apple.security.network' App/NodeFinder.entitlements; then
  echo "verify-linux: network entitlements are out of scope" >&2
  exit 1
fi

DEFAULT_XCODEGEN="/workspace/macos-dev-test/projects/mkv-forge/icon/tools/XcodeGen-2.48.0/.build/x86_64-unknown-linux-gnu/release/xcodegen"
XCODEGEN_BIN=""
if [ -n "${XCODEGEN:-}" ] && [ -x "${XCODEGEN}" ]; then
  XCODEGEN_BIN="$XCODEGEN"
elif command -v xcodegen >/dev/null 2>&1; then
  XCODEGEN_BIN="$(command -v xcodegen)"
elif [ -x "$DEFAULT_XCODEGEN" ]; then
  XCODEGEN_BIN="$DEFAULT_XCODEGEN"
fi

SPEC="$REPO/App/project.yml"
if [ -n "$XCODEGEN_BIN" ]; then
  echo "verify-linux: generating Xcode project from $SPEC"
  (
    cd "$REPO/App"
    "$XCODEGEN_BIN" generate --spec "$SPEC"
  )
  if [ ! -f "$REPO/App/NodeFinder.xcodeproj/project.pbxproj" ]; then
    echo "verify-linux: xcodegen did not write App/NodeFinder.xcodeproj" >&2
    exit 1
  fi
  if grep -q 'TEMP_' "$REPO/App/NodeFinder.xcodeproj/project.pbxproj"; then
    echo "verify-linux: project.pbxproj contains TEMP_ object IDs" >&2
    exit 1
  fi
  if ! git diff --exit-code -- App/NodeFinder.xcodeproj; then
    echo "verify-linux: xcodegen changed the checked-in Xcode project. Commit the regenerated project." >&2
    exit 1
  fi
else
  echo "verify-linux: xcodegen not found; skipping XcodeGen." >&2
  echo "verify-linux: set XCODEGEN to an executable binary, or install xcodegen on PATH." >&2
  echo "verify-linux: GitHub Actions Linux containers do not have xcodegen; continuing." >&2
fi

echo "verify-linux: running scripts/bump-version.sh --check"
bash "$REPO/scripts/bump-version.sh" --check

if command -v swift >/dev/null 2>&1; then
  echo "verify-linux: running swift test"
  swift test -Xswiftc -strict-concurrency=complete -Xswiftc -warnings-as-errors
  echo "verify-linux: running swift build"
  swift build -Xswiftc -strict-concurrency=complete -Xswiftc -warnings-as-errors
else
  cat <<'EOF'
verify-linux: swift is not on PATH.
GitHub Actions will run these commands from the repo root:
  swift test -Xswiftc -strict-concurrency=complete -Xswiftc -warnings-as-errors
  swift build -Xswiftc -strict-concurrency=complete -Xswiftc -warnings-as-errors
EOF
fi

echo "verify-linux: all checks passed"
