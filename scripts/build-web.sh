#!/usr/bin/env bash
set -euo pipefail
version=4.5.1
base="https://github.com/godotengine/godot-builds/releases/download/${version}-stable"
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
curl -fsSL "$base/Godot_v${version}-stable_linux.x86_64.zip" -o "$tmp/editor.zip"
unzip -q "$tmp/editor.zip" -d "$tmp"
curl -fsSL "$base/Godot_v${version}-stable_export_templates.tpz" -o "$tmp/templates.zip"
unzip -q "$tmp/templates.zip" -d "$tmp"
mkdir -p "$HOME/.local/share/godot/export_templates/${version}.stable" build/web
cp "$tmp/templates/web_nothreads_release.zip" "$HOME/.local/share/godot/export_templates/${version}.stable/"
editor="$tmp/Godot_v${version}-stable_linux.x86_64"
chmod +x "$editor"
# Godot can report script errors while returning a successful process status.
"$editor" --headless --path . --editor --import --quit 2>&1 | tee "$tmp/import.log"
! grep -q 'ERROR:' "$tmp/import.log" || exit 1
for rate in 30 60 uncapped; do
  args=()
  if [[ "$rate" != uncapped ]]; then args=(--fixed-fps "$rate"); fi
  for test in cartoon_live_smoke contact_timing; do
    log="$tmp/$test-$rate.log"
    timeout 60 "$editor" --headless --path . "${args[@]}" --script "tests/$test.gd" 2>&1 | tee "$log"
    ! grep -q 'ERROR:' "$log" || exit 1
  done
  grep -q 'Live cartoon smoke passed' "$tmp/cartoon_live_smoke-$rate.log"
done
timeout 60 "$editor" --headless --path . --script tests/world_audio.gd 2>&1 | tee "$tmp/audio.log"
! grep -q 'ERROR:' "$tmp/audio.log" || exit 1
grep -q 'World audio failed = false' "$tmp/audio.log"
timeout 60 "$editor" --headless --fixed-fps 30 --path . --script tests/progression.gd 2>&1 | tee "$tmp/progression.log"
! grep -q "ERROR:" "$tmp/progression.log" || exit 1
grep -q "Progression checks failed = false" "$tmp/progression.log"
timeout 60 "$editor" --headless --fixed-fps 30 --path . --script tests/armory.gd 2>&1 | tee "$tmp/armory.log"
! grep -q "ERROR:" "$tmp/armory.log" || exit 1
grep -q "Armory checks failed = false" "$tmp/armory.log"
timeout 60 "$editor" --headless --fixed-fps 30 --path . --script tests/depths.gd 2>&1 | tee "$tmp/depths.log"
! grep -q "ERROR:" "$tmp/depths.log" || exit 1
grep -q "Depths failed = false" "$tmp/depths.log"
timeout 120 "$editor" --headless --fixed-fps 30 --path . --script tests/adventure.gd 2>&1 | tee "$tmp/adventure.log"
! grep -q "ERROR:" "$tmp/adventure.log" || exit 1
grep -q "victory rooms 50" "$tmp/adventure.log"
"$editor" --headless --path . --export-release Web build/web/index.html 2>&1 | tee "$tmp/export.log"
! grep -q "ERROR:" "$tmp/export.log" || exit 1
test -s build/web/index.html
test -s build/web/index.wasm
