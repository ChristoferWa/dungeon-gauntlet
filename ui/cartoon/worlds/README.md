# Into the Depths • presentation handoff

The integration owner mounts one catalog above gameplay on a persistent 480×800 UI layer. Keep it alive across runs. Its child mixer caches the 16 Vorbis streams when mounted, so mount at startup. No changes to the game entry point are required by the component itself.

```gdscript
const Worlds = preload("res://ui/cartoon/worlds/catalog.gd")
var chapters := Worlds.new()

func mount_chapters(layer:Control, combat_audio:Node) -> void:
    layer.add_child(chapters)
    chapters.audio.bind_combat(combat_audio) # after ui/combat_audio.gd is ready
    chapters.completed.connect(on_presentation_closed)
    chapters.skipped.connect(on_presentation_closed)
    chapters.menu_requested.connect(return_to_menu)
    chapters.new_run_requested.connect(start_new_run)
```

Supply those callbacks in the host. A transition emits exactly one of `completed(kind)` or `skipped(kind)`. Use the callback to release the host input gate and display the already selected state. Gate gameplay shortcuts and pause combat updates in the host while a page is open. Leave the presentation layer processing. Calling `clear()` or replacing a page cancels it silently.

| Gameplay has already decided | Call |
|---|---|
| First entry or act changed | `chapters.set_world_audio(id,false)` then `chapters.show_intro(id,act)` once |
| Ordinary fight, room or map | `chapters.set_world_audio(id,false)` only |
| Boss | `chapters.set_world_audio(id,true)` then `chapters.show_boss_intro(id,boss_name)` |
| Boss resolved | `chapters.set_world_audio(id,false)` then `chapters.show_boss_defeated(id,boss_name)` |
| After defeated page closes | Show the next unlocked intro or call `chapters.show_victory(summary)` after Act 5 |
| Options | `chapters.show_settings(id)` |
| Leave run | `chapters.clear()` and `chapters.set_world_audio("",false)` |

Transition kinds are `intro`, `boss`, `defeated` and `settings`. The first three last 2.38 seconds and allow skipping. Settings closes with Done. Victory closes through the two dedicated request signals. No presentation advances the dungeon, awards loot or modifies player state.

## Map and rooms

Use IDs `cave`, `crypt`, `forge`, `frost`, `abyss` in act order. Replace the opaque background on the existing map screen with `Worlds.backdrop(map_screen,id)` or use `Worlds.map_texture(id)` directly on a dimmed TextureRect. Keep the existing graph above it, including its destination signal and `graph.display(dungeon.snapshot())`. No gameplay data belongs to the atlas.

Call `Worlds.room_header(room_screen,id,room_kind)` after the background. Use `campfire`, `shop`, `treasure` or `event`. The returned mouse-transparent Control occupies the top 414 pixels. Replace the old header art and title. Keep the existing lower panel, choices, prices, event copy, Risk & Reward callbacks and other interactions. The review images isolate the header to show where host content goes.

## Victory data

Supply only tracked keys. Omitted values are hidden. Use `encounters` for the cleared count, `acts` for completed acts, `gold` for total collected, `relics` for the count, `duration` for formatted elapsed time, `gear` for the final slot-to-item dictionary passed to Stage.dress and `equipment` for an array of equipped display names. This example uses existing gear and relics.

```gdscript
var names := []
for item in gear.values():
    if not item.is_empty():
        names.append(item.name)
chapters.show_victory({"gear":gear,"equipment":names,"relics":owned_relics.size()})
```

## Sound

The mixer waits for a pressed key, touch or mouse button. If mounted during the user gesture, call `chapters.audio.unlock()` from that gesture. Repeated unlocks are harmless. The silent boss stem starts with the score and fades up at boss entry. World changes crossfade over 750 ms. Repeated calls with unchanged parameters leave the playheads alone.

`chapters.set_audio_settings({"master":1.0,"music":0.8,"effects":1.0,"mute":false})` accepts partial updates. Gains are linear from 0 to 1. Settings persist in user://depths.cfg. Master and mute operate on the Master bus. Route any extra effects to DepthsEffects. Binding the existing combat voices preserves their sound generation and relative levels. Music uses DepthsMusic.

## Evidence

[Chapter reel with audio](review/chapters.mp4) • [Boss](review/boss.webp) • [Defeated](review/defeated.webp) • [Victory](review/victory.webp) • [Audio settings](review/settings.webp)

The gallery is a standalone Godot harness. It traverses generated maps with seed 71 and uses generated boss loot with seed 73 for the victory example. Counts reflect the test traversal. No completed player save was used. The reel combines viewport frames with an offline mix of the same cues, scores and environmental loops. Review files are excluded from Godot import.

| World | Intro | Map | Camp | Shop | Treasure | Mystery | Music | Ambience |
|---|---|---|---|---|---|---|---|---|
| cave | [View](review/cave-intro.webp) | [View](review/cave-map.webp) | [View](review/cave-campfire.webp) | [View](review/cave-shop.webp) | [View](review/cave-treasure.webp) | [View](review/cave-event.webp) | [OGG](../../../audio/worlds/cave.ogg) | [OGG](../../../audio/worlds/cave_air.ogg) |
| crypt | [View](review/crypt-intro.webp) | [View](review/crypt-map.webp) | [View](review/crypt-campfire.webp) | [View](review/crypt-shop.webp) | [View](review/crypt-treasure.webp) | [View](review/crypt-event.webp) | [OGG](../../../audio/worlds/crypt.ogg) | [OGG](../../../audio/worlds/crypt_air.ogg) |
| forge | [View](review/forge-intro.webp) | [View](review/forge-map.webp) | [View](review/forge-campfire.webp) | [View](review/forge-shop.webp) | [View](review/forge-treasure.webp) | [View](review/forge-event.webp) | [OGG](../../../audio/worlds/forge.ogg) | [OGG](../../../audio/worlds/forge_air.ogg) |
| frost | [View](review/frost-intro.webp) | [View](review/frost-map.webp) | [View](review/frost-campfire.webp) | [View](review/frost-shop.webp) | [View](review/frost-treasure.webp) | [View](review/frost-event.webp) | [OGG](../../../audio/worlds/frost.ogg) | [OGG](../../../audio/worlds/frost_air.ogg) |
| abyss | [View](review/abyss-intro.webp) | [View](review/abyss-map.webp) | [View](review/abyss-campfire.webp) | [View](review/abyss-shop.webp) | [View](review/abyss-treasure.webp) | [View](review/abyss-event.webp) | [OGG](../../../audio/worlds/abyss.ogg) | [OGG](../../../audio/worlds/abyss_air.ogg) |

[Source and redistribution terms](../../../audio/worlds/ASSETS.md) • [Boss layer](../../../audio/worlds/siege.ogg)

## Verification

Godot 4.5.1 stable, Compatibility, Mesa llvmpipe on Linux, 480×800. Clean import from a fresh checkout passed in 29.293 s. Release Web export passed in 13.787 s with thread support disabled. The full PCK measured 14,896,632 bytes. The atlas imported to 471,286 bytes and the 16 mono 24 kHz Vorbis files total 836,218 source bytes. Timings are build measurements on the cloud machine.

The gallery passed with Dummy audio. It checked the pre-interaction gate, preference reload in a fresh mixer, all three sliders, loop flags, skip and automatic completion. Twelve rapid pairs of world switches settled to three loop players plus one cue player. FFprobe confirmed matching music and ambience lengths of 24, 32, 16, 28 and 20 seconds respectively. The virtual display reported unsupported V-Sync. Physical mobile unlock, listening tests against live combat and browser performance remain unverified.

Reproduce in a disposable profile because the gallery exercises preference writes. Provide a working graphical display for the last command.

```sh
mkdir -p build/web build/gallery/frames
godot --headless --import
godot --headless --export-release Web build/web/index.html
DEPTHS_OUTPUT="$PWD/build/gallery" godot --fixed-fps 24 --audio-driver Dummy --script ui/cartoon/worlds/review.gd
```
