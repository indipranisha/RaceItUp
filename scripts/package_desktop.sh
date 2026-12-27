#!/usr/bin/env bash
# Release host: macOS with Godot templates from setup.sh build and NSIS 3.
set -euo pipefail
cd "$(dirname "$0")/.."
bash scripts/fmod_setup.sh
g="$PWD/.tools/Godot.app/Contents/MacOS/Godot"
version=$(awk -F'"' '/^config\/version=/{print $2}' game/project.godot)
out="$PWD/dist/$version"
work=$(mktemp -d "$PWD/.tools/stage.XXXXXX")
mkdir -p "$out" "$work/dist/windows" "$work/scripts" "$work/mac/RaceItUp" "$work/linux/RaceItUp"
"$g" --headless --path game --script ../scripts/boot_logo.gd
"$g" --path game --headless --import
"$g" --path game --headless --export-release macOS "$work/mac/RaceItUp/RaceItUp.app"
bash scripts/macos/embed_update_agent.sh "$work/mac/RaceItUp/RaceItUp.app"
bash scripts/verify_mac_bundle.sh "$work/mac/RaceItUp/RaceItUp.app"
ditto -c -k --keepParent "$work/mac/RaceItUp" "$out/RaceItUp-macOS.zip"
mkdir -p "$out/RaceItUp"
ditto "$work/mac/RaceItUp/RaceItUp.app" "$out/RaceItUp/RaceItUp.app"
"$g" --path game --headless --export-release Linux "$work/linux/RaceItUp/RaceItUp.x86_64"
cp game/assets/icon.svg "$work/linux/RaceItUp/raceitup.svg"
COPYFILE_DISABLE=1 tar -czf "$out/RaceItUp-Linux-x86_64.tar.gz" -C "$work/linux" RaceItUp
"$g" --path game --headless --export-release Windows "$work/dist/windows/RaceItUp.exe"
mkdir -p "$work/branding/icons"
cp branding/icons/RaceItUp.ico "$work/branding/icons/"
cp scripts/windows.nsi "$work/scripts/windows.nsi"
makensis "$work/scripts/windows.nsi"
cp "$work/dist/RaceItUp-Setup.exe" "$out/"
unzip -tq "$out/RaceItUp-macOS.zip"
tar -tzf "$out/RaceItUp-Linux-x86_64.tar.gz"
if command -v 7zz >/dev/null; then
  7zz t "$out/RaceItUp-Setup.exe"
  7zz x -r -so "$out/RaceItUp-Setup.exe" RaceItUp.new | cmp - "$work/dist/windows/RaceItUp.exe"
fi
python3 tests/package_parity.py "$work"
echo "Packages built in $out from $work"
