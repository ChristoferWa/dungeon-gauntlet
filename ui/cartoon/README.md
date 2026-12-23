# Dungeon Gauntlet • Cartoon fantasy design review

Run from the repository root in Godot 4.5.1 Compatibility.

```sh
godot --resolution 480x800 ui/cartoon/showcase.tscn
godot --resolution 480x800 ui/cartoon/characters.tscn
```

The navigation strip at the bottom belongs to the review tool. Enter the dungeon, tap both starter abilities, pause, inspect loot, follow a gold route, open the chest or choose one ultimate. The ability book has a button to demonstrate lock, cooldown and Rage states. The character page lets you select a fighter, swap the hero's weapon and trigger a motion. Tap Idle to reset after death.

The showcase is isolated from live play pending review. It uses a private instance of the existing map generator, a seeded loot example and the game's relic catalog. Timer loops, prices, health changes, equipment actions, shop choices and rewards demonstrate presentation. They never update a real run or a save file.

## Rendered gallery

[Watch the 480×800 preview](review/preview.mp4)

| Screen | Godot captures |
| --- | --- |
| Start and combat | [Menu](review/menu.png) · [HUD](review/combat.png) |
| Abilities | [All nine](review/abilities.png) · [Cooldown, lock and Rage](review/states.png) |
| Choices | [Three upgrades](review/upgrades.png) · [Relics](review/relics.png) · [Ultimates](review/ultimate.png) |
| Equipment | [Inventory](review/inventory.png) · [Comparison](review/comparison.png) |
| Route | [Map](review/map.png) · [Merchant](review/merchant.png) · [Campfire](review/campfire.png) |
| Treasure | [Closed](review/treasure.png) · [Opening](review/opened.png) |
| End screens | [Boss victory](review/victory.png) · [Run summary](review/summary.png) |
| Character study | [Knight](review/characters.png) · [Skeleton](review/enemy1.png) · [Guard](review/enemy2.png) · [Caster](review/enemy3.png) · [Toon shader](review/toon.png) |

## Character recommendation

Use the illustrated version for this fixed camera. The helmet, face, cape and enemy shapes stay legible in the combat capture. A SubViewport holds an orthographic Camera3D, a painted wall and receding floor, sparks, contact shadows and layered Sprite3D actors. The comparison uses the game's existing Knight geometry, a two-step toon lighting shader and expanded inverted hull. Its silhouette reads less clearly at combat scale, particularly around the arms and shield.

This is a motion prototype. Each illustrated body uses a single painted pose. Weapon, shield, cast, swing ribbon and body transforms animate separately. The hero demonstrates sword, axe and polearm. Swapping all armor layers, turning to other camera angles, matching live melee timing and full skeletal motion would need further work. Keep the existing live actor in place during review. The presentation's display names are local examples.

## Integration after approval

No changes to main, the current ability scripts, character adapter, economy, progression, export settings or deployment. The showcase owns the demo navigation. Instantiate individual components from this folder inside the existing game after review. Unless otherwise specified, add each component and set its size before configuring it.

- **hud.gd** accepts set_hero({hp, maximum, rage, act, encounter, gold}, instant). Add each enemy once with add_enemy(position), then update_enemy(index, name, hp_fraction, seconds, counter). Use negative seconds to hide the warning. Pass block or interrupt from the existing telegraph. Connect command(action) for inventory, pause and ability IDs.
- **loadout.gd** accepts set_loadout(entries, extent). Entries contain id, optional locked and ultimate flags. Keep the existing unlock indices and supply only the chosen ultimate. Start with block and pummel. The gallery also includes blood_strike and thunder_clap for review. Call slots[id].update_state(seconds_left, total, normalized_rage, blocked) from the authoritative timers. Connect requested(id) to the existing action mapping. The skill also supports configure and set_locked. Allocate space for wrapping if using more than six buttons.
- **reward.gd** accepts one configure(offer) per fresh card, then emits selected(id). It reads the loot generator's id, name, numeric rarity and value, or a preformatted stat and tier string. Optional effect and art override the defaults. Legendary highlights and the NinePatchRect frame are independent of the icon. Use 144×334 for three cards.
- **inventory.gd** uses display(gear_by_slot, backpack, relic_ids, gold) or compare(new_item, equipped_item, effect_text_by_id) on separate instances. Connect inspected(item), relic_requested(id) and item_action(action, item). Route the latter through the game's ownership, confirmation and resale checks. Positive interval changes are slower and shown in red. Pass the lead developer's legendary descriptions for live use. Items share family or slot art except where a dedicated illustration exists.
- **map.gd** accepts display(dungeon_map.snapshot()). The component only emits destination_requested(id) for available nodes. Validate with the original enter method and refresh from the next snapshot. Defer replacing the control from a button callback.
- **showcase.gd** contains the example compositions for encounters, relics, end screens and menu. Replace the local example events with game-owned callbacks when approved. The current item actions only report the choice. Navigation does not simulate progression.

## Source and redistribution

| Files | Source and author | Terms |
| --- | --- | --- |
| All WebP files in [art](art) | Original illustrations generated for this project with [OpenAI image generation](https://openai.com/policies/terms-of-use/). Generated sheets were sliced or packed for Godot. | Project-generated output under the applicable OpenAI terms. The user owns the output as between the user and OpenAI and may publish and redistribute it. No third-party art pack attribution required. No claim of exclusivity. |
| LilitaOne-Regular.ttf | [Lilita One](https://github.com/google/fonts/tree/main/ofl/lilitaone), Juan Montoreano, 2011 | Unmodified font. SIL OFL 1.1 permits commercial use and source redistribution with the copyright and license. Reserved name Lilita. [Full notice](art/OFL.txt) also included in the exported LilitaLicense resource. |
| Nine-patch, glow, cooldown masks, trails, shaders, controls and preview | Original implementation for Dungeon Gauntlet in this directory | No third-party dependencies beyond Godot and the font above. Review PNGs and MP4 are captures of these assets. |
| 3D comparison and shadows | Existing [actor](../../characters/actor.gd), [armory](../../equipment/armory.gd) and [radial texture](../../environments/radial.gd) from this repository | Original project resources referenced in place. No third-party knight, weapon or King model was imported. |

The art folder contains individual 256×256 transparent ability and boon images, a coin, two 4×4 atlases for equipment, relics and map symbols, one four-character sheet, four painted scenes in places.webp and the arena in hall.webp. See [skin.gd](skin.gd) for the name and region tables.

### Alternatives reviewed

- [KayKit Adventurers](https://kaylousberg.itch.io/kaykit-adventurers), [Skeletons](https://kaylousberg.itch.io/kaykit-skeletons) and [Dungeon](https://kaylousberg.itch.io/kaykit-dungeon-remastered) by Kay Lousberg, and [Quaternius modular outfits](https://quaternius.com/packs/modularcharacteroutfitsfantasy.html) advertise CC0. Their low-poly geometry or different rig would require additional matching work.
- [OpenGameArt Animated Knight](https://opengameart.org/content/animated-knight) lists CC BY and CC BY-SA options. [Game-icons.net](https://game-icons.net/) offers attributed symbols. The painted hero and illustrated actions were a closer stylistic match. No files from these sources were copied.
- Kenney's UI, RPG and particle pages returned HTTP 403. No asset or license claim is based on those pages. No purchases.

## Validation and limits

Godot 4.5.1 stable, Compatibility renderer, Linux Mesa llvmpipe. Clean import from the staged repository passed. Cartoon smoke passed headless and rendered. The existing visual, character and dungeon suites passed headless. All 16 pages were exercised at 480×800 with synthetic mouse taps. The rendered runs reported the driver's unsupported V-Sync warning. No browser runtime, physical touchscreen, device frame rate or GPU memory testing.

The non-threaded Web release export passed. The pack went from 17,903,344 bytes on the first import to 12,022,240 bytes with quality 0.92 lossy texture imports. WASM was 38,034,280 bytes. The entire art directory including font and metadata is about 3.08 MB. The existing all-resources preset includes the new showcase assets even while the live scene is unchanged. The review directory is ignored. Canvas draw calls in sampled frames were 57 for the HUD, 55 for cards, 82 for inventory and 68 for the map. These counts exclude the separate 3D viewport. The clip is 192 frames at a fixed 20 fps, not a performance benchmark.

```sh
godot --headless --import
for suite in ui/cartoon ui/visuals characters environments; do
  godot --headless --fixed-fps 30 --script "$suite/smoke.gd"
done
godot --resolution 480x800 --audio-driver Dummy --fixed-fps 20 --script ui/cartoon/smoke.gd
godot --resolution 480x800 --audio-driver Dummy --fixed-fps 20 --script ui/cartoon/capture.gd
mkdir -p /tmp/toon build/web
godot --resolution 480x800 --audio-driver Dummy --fixed-fps 20 --script ui/cartoon/capture.gd -- --film
ffmpeg -framerate 20 -i /tmp/toon/%03d.png -c:v libx264 -pix_fmt yuv420p -crf 18 -movflags +faststart ui/cartoon/review/preview.mp4
godot --headless --export-release Web build/web/index.html
```
