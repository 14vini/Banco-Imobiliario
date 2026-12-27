#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT_DIR"

PROJECT="BancoImo.xcodeproj"
SCHEME="BancoImo"
BUNDLE_ID="com.kauaVinicius.BancoImo"
DERIVED_DATA="${DERIVED_DATA:-.build_derived}"
DEFAULT_SIM_NAME="${SIMULATOR_NAME:-BancoImo Test iPhone 17}"
MODE="${1:-all}"

resolve_simulator_id() {
  if [[ -n "${SIMULATOR_ID:-}" ]]; then
    echo "$SIMULATOR_ID"
    return 0
  fi

  local id
  id="$(xcrun simctl list devices available | awk -v name="$DEFAULT_SIM_NAME" '
    index($0, name " (") {
      if (match($0, /\([0-9A-F-]{36}\)/)) {
        print substr($0, RSTART + 1, RLENGTH - 2)
        exit
      }
    }
  ')"

  if [[ -z "$id" ]]; then
    id="$(xcrun simctl list devices available | awk '
      /iPhone/ && /\(Booted\)/ {
        if (match($0, /\([0-9A-F-]{36}\)/)) {
          print substr($0, RSTART + 1, RLENGTH - 2)
          exit
        }
      }
    ')"
  fi

  if [[ -z "$id" ]]; then
    id="$(xcrun simctl list devices available | awk '
      /iPhone/ {
        if (match($0, /\([0-9A-F-]{36}\)/)) {
          print substr($0, RSTART + 1, RLENGTH - 2)
          exit
        }
      }
    ')"
  fi

  if [[ -z "$id" ]]; then
    echo "No available iPhone simulator found. Run: xcrun simctl list devices available" >&2
    return 1
  fi
  echo "$id"
}

run_hygiene() {
  echo "==> Checking git diff whitespace/conflict markers"
  git diff --check

  echo "==> Checking Swift file headers, #Preview blocks, and required docs"
  python3 - <<'PY'
from pathlib import Path
import sys

required_docs = [
    "AGENTS.md",
    "docs/ARCHITECTURE.md",
    "docs/DECISIONS.md",
    "docs/DOMAIN.md",
    "docs/WORKFLOW.md",
]
missing_docs = [d for d in required_docs if not Path(d).is_file()]

files = sorted(Path("BancoImo").rglob("*.swift")) + sorted(Path("BancoImoTests").rglob("*.swift"))
missing_header = []
missing_preview = []

for f in files:
    text = f.read_text(encoding="utf-8")
    head = "\n".join(text.splitlines()[:6])
    if not (f"//  {f.name}" in head and "Created by" in head):
        missing_header.append(str(f))
    if ("struct " in text or "final class " in text) and ": View" in text and "#Preview" not in text:
        missing_preview.append(str(f))

print(f"Swift files checked: {len(files)}")
if missing_docs:
    print("Missing workflow docs:", missing_docs, file=sys.stderr)
if missing_header:
    print("Missing Xcode header:", missing_header, file=sys.stderr)
if missing_preview:
    print("View files missing #Preview:", missing_preview, file=sys.stderr)

if missing_docs or missing_header or missing_preview:
    sys.exit(1)
PY
}

run_build() {
  echo "==> Building $SCHEME (generic iOS Simulator)"
  xcodebuild -project "$PROJECT" -scheme "$SCHEME" \
    -destination 'generic/platform=iOS Simulator' \
    -derivedDataPath "$DERIVED_DATA" build
}

run_test() {
  local sim_id
  sim_id="$(resolve_simulator_id)"
  echo "==> Running XCTest suite on simulator $sim_id"
  xcodebuild -project "$PROJECT" -scheme "$SCHEME" \
    -destination "platform=iOS Simulator,id=$sim_id" \
    -derivedDataPath "$DERIVED_DATA" test
}

run_visual() {
  local appearance="${2:-both}"
  local sim_id
  local app_path="$DERIVED_DATA/Build/Products/Debug-iphonesimulator/BancoImo.app"
  local shots_dir="$DERIVED_DATA/qa_shots"

  sim_id="$(resolve_simulator_id)"
  mkdir -p "$shots_dir"

  echo "==> Building for simulator $sim_id"
  xcodebuild -project "$PROJECT" -scheme "$SCHEME" \
    -destination "platform=iOS Simulator,id=$sim_id" \
    -derivedDataPath "$DERIVED_DATA" build

  xcrun simctl boot "$sim_id" 2>/dev/null || true
  xcrun simctl install "$sim_id" "$app_path"

  capture_theme() {
    local theme="$1"
    xcrun simctl ui "$sim_id" appearance "$theme"
    xcrun simctl terminate "$sim_id" "$BUNDLE_ID" 2>/dev/null || true
    xcrun simctl launch "$sim_id" "$BUNDLE_ID" >/dev/null
    sleep 2.2
    xcrun simctl io "$sim_id" screenshot "$shots_dir/launch_${theme}.png"
    echo "Captured $shots_dir/launch_${theme}.png"
  }

  case "$appearance" in
    light|dark) capture_theme "$appearance" ;;
    both)
      capture_theme dark
      capture_theme light
      ;;
    *)
      echo "Usage: $0 visual [dark|light|both]" >&2
      return 1
      ;;
  esac
}

case "$MODE" in
  hygiene) run_hygiene ;;
  build)   run_build ;;
  test)    run_test ;;
  visual)  run_visual "$@" ;;
  quick)
    run_hygiene
    run_build
    ;;
  all)
    run_hygiene
    run_build
    run_test
    ;;
  *)
    echo "Usage: $0 [hygiene|build|test|quick|all|visual [dark|light|both]]" >&2
    exit 1
    ;;
esac
