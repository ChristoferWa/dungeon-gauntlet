# Character art and gear

[Paths & Power equipment, trials, effects and review gallery](../ui/visuals/README.md)

[Visual overhaul comparisons and measurements](VISUALS.md)

[Concept sheet](review/concepts.png) · [Knight](review/knight.png) · [Cleaver](review/gear1.png) · [Rune set](review/gear2.png) · [Contact](review/contact.png) · [Bone collapse](review/bones.png) · [Casting](review/casting.png)

Run `godot characters/preview.tscn`. The top arrows change actors. Turn the model to inspect the back, choose an animation or press Reset to respawn. The six Knight buttons cycle through equipped models and an empty slot. Attack temporarily brings in a Bonecrawler at the game's 1.1 unit spacing. Reset restores the default equipment. Exiled Champion and Dark Templar are concept directions only.

## Integration

Keep using the existing adapter. Add one actor to the scene and call setup once. The existing game spawns the new models through the original names.

```gdscript
var knight = preload("res://character_actor.gd").new()
add_child(knight)
knight.setup("Warrior")
knight.equip("weapon", "eclipse")
knight.contact.connect(on_melee_contact)
knight.attack()
```

| Original setup argument | Model |
| --- | --- |
| Warrior | Dungeon Knight |
| Skeleton | [Bonecrawler](review/bonecrawler.png) |
| Guard | [Crypt Guard](review/crypt_guard.png) |
| Necromancer | [Grave Hexer](review/grave_hexer.png) |
| Bone King | [Bone King](review/bone_king.png) |

All model names also work directly, including [Flesh Hound](review/flesh_hound.png) and [Broodmother](review/broodmother.png). The lead can add these to encounter selection. Unknown names fall back to Bonecrawler. Boss scale is 1.55. Local forward is +Z. The Knight starts facing -Z.

- `idle()`, `walk()`, `run()` select looping poses. The caller moves the root and should call idle on arrival.
- `attack()` plays one strike. The Knight expects the caller to handle the approach, as main.gd does. `contact` fires once at 0.20 seconds for an uninterrupted melee strike. Main already resolves damage on its own timer. Avoid double damage if migrating to this signal. The event is a pose marker, not a collision test.
- The legacy adapter finds the first living sibling hero for enemy melee. `attack_toward(target)` explicitly selects a visual melee target and moves only the inner rig. It samples the position once. With concurrent attackers or moving targets some overlap or misses are possible. The game owns damage timing. Grave Hexer uses `cast()` instead of melee and emits no melee contact.
- `cast()` raises the focus and emits magic. `hit()` recoils. `die()` cancels active actions and starts a terminal collapse. Wait for `death_finished` before freeing to see the full effect. Boss sequences take up to 2.7 seconds. A wave change can remove them earlier.
- `equip(slot, item_id) -> bool` replaces actual mesh children on a live humanoid. Use an empty item ID to clear. Invalid requests return false without replacing anything. The catalog targets Knight proportions. Monster-specific equipment fitting is outside the preview. Beast rigs have no equipment sockets.

| Slot | Item IDs in preview order |
| --- | --- |
| weapon | dawn, cleaver, eclipse, flamefang, bloodrage, worldbreaker, deathbringer, spear, eye_of_the_storm, glaive |
| helmet | crest, barbute, horns |
| shoulders | mantle, spikes, wings |
| chest | cuirass, obsidian |
| shield | kite, ward |
| cape | crimson, violet |

Eclipse and the last armor items in each row form the violet rune set with pulsing accents and weapon motes. Gameplay decides rarity, ownership and stats. No item data is persisted.

## Art and performance

Original three-hero concept sheet generated with OpenAI image generation for this project. All other review PNGs are Godot viewport captures. No third-party model, texture, animation or font files are bundled. The review directory is excluded from Godot import.

Original sculpted profiles use smooth normals with separate cap normals, vertex colors, material masks and a shared 128×128 brush texture. The look approximates painted surfaces procedurally. Meshes are built at setup or equipment change and grouped by moving part. Knight and Guard sleeves use two-bone skinning with a blended elbow. Rigid items follow the forearm. Capes use four linked bones with continuous weights and delayed swing. The remaining joints use pivots, including the Knight knees. No finger rig, foot IK or physical cloth simulation. Magic uses 11 CPU particles per persistent emitter and 38 per burst. Clipping is possible at extreme poses. Device performance has not been profiled.

## Reproduce checks

Run from the root with Godot 4.5.1 and the non-threaded Web release template.

```sh
godot --headless --import
godot --headless --fixed-fps 60 --script characters/smoke.gd
godot --headless --fixed-fps 60 --quit-after 600
godot --audio-driver Dummy --fixed-fps 30 --script characters/capture.gd
mkdir -p build/web
godot --headless --export-release Web build/web/index.html
```

Clean import, headless smoke, rendered smoke and Web release export passed. The smoke checks setup aliases, input-independent animation calls, contact timing window and weapon reach, gear replacement, return to origin, and death completion. Screenshots captured on Mesa llvmpipe Compatibility with a V-Sync warning. Export verified locally. Browser execution and physical mobile testing remain outstanding.
