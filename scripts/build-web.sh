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
"$editor" --headless --path . --editor --import --quit
timeout 60 "$editor" --headless --path . --script tests/cartoon_live_smoke.gd
"$editor" --headless --path . --export-release Web build/web/index.html
test -s build/web/index.html
test -s build/web/index.wasm
