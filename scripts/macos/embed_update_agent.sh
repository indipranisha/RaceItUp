#!/bin/bash
# Build the real network process before sealing the local app.
set -euo pipefail
app=${1:?Expected a local macOS export}
src=$(cd "$(dirname "$0")" && pwd)
codesign -dv "$app" 2>&1 | grep '^Signature=adhoc$' >/dev/null
agent="$app/Contents/Helpers/RaceItUp Update Agent"
mkdir -p "$(dirname "$agent")"
xcrun clang -Os -Wall -Wextra -Wno-deprecated-declarations -arch arm64 -arch x86_64 \
  -mmacosx-version-min=10.12 "$src/update_agent.c" -lcurl \
  -Xlinker -sectcreate -Xlinker __TEXT -Xlinker __info_plist -Xlinker "$src/update_agent.plist" -o "$agent"
codesign --force --sign - --options runtime --identifier org.raceitup.game.update-agent "$agent"
codesign --verify --strict "$agent"
