#!/usr/bin/env bash
# Run after tests/armory.gd -- --capture with the engine at 30 fixed FPS.
set -euo pipefail
out=tests/armory
montage "$out"/{start,early,mid,epic,legendary}.png -tile 5x1 -geometry +2+0 -background '#101127' "$out/progression.png"
preview() {
  local name=$1
  shift
  local inputs=()
  for clip in "$@"; do inputs+=(-framerate 30 -i "/tmp/motion/$clip%02d.png"); done
  ffmpeg -y -loglevel error "${inputs[@]}" -filter_complex "hstack=inputs=$#:shortest=1,crop=iw:360:0:180,fps=15,scale=iw*0.75:ih*0.75" -c:v libwebp_anim -quality 83 -loop 0 "$out/$name.webp"
}
preview strikes sword_bloodrage axe_worldbreaker polearm_storm
preview counters shield_round shield_runic pummel
preview ultimates Wrath Whirlwind
preview skills Cleave Execute Slam
