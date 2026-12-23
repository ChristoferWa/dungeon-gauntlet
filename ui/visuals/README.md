# Paths & Power art kit

Run `godot --resolution 480x800 ui/visuals/preview.tscn` with Godot 4.5.1. Use Back and Next to browse 13 pages. Tap cards and available map nodes to see their IDs. On the armory and ultimate pages cycle weapons and rarity, attack or toggle the effect. Run `godot characters/preview.tscn` to change actors, rotate, swap armor and try all seven motions.

The model and material changes load through the existing character adapter. The new controls, trail adapter and ultimate effects are opt-in. The main game still uses its existing UI, SVGs and combat rules. All preview choices, prices, stats and map connections are mock data.

## Godot viewport comparisons

The baseline used main at 238b007. Each image is 480×800. The last three comparisons pair the original in-game UI with isolated replacement components.

| View | Before | New | Visible 3D draws before → after | Primitives before → after |
|---|---|---|---|---|
| Knight with sword | [Before](review/before_sword.png) | [New](review/after_sword.png) | 16 → 16 | 9,644 → 9,724 |
| Axe | [Before](review/before_axe.png) | [New](review/after_axe.png) | 16 → 16 | 9,588 → 9,860 |
| Bonecrawler | [Before](review/before_bonecrawler.png) | [New](review/after_bonecrawler.png) | 9 → 9 | 4,820 → 5,696 |
| Crypt Guard | [Before](review/before_crypt_guard.png) | [New](review/after_crypt_guard.png) | 15 → 15 | 9,128 → 10,072 |
| Grave Hexer | [Before](review/before_grave_hexer.png) | [New](review/after_grave_hexer.png) | 11 → 11 | 5,152 → 5,488 |
| Flesh Hound | [Before](review/before_flesh_hound.png) | [New](review/after_flesh_hound.png) | 7 → 7 | 4,198 → 4,966 |
| Bone King | [Before](review/before_bone_king.png) | [New](review/after_bone_king.png) | 14 → 14 | 9,220 → 10,128 |
| Broodmother | [Before](review/before_broodmother.png) | [New](review/after_broodmother.png) | 11 → 11 | 1,872 → 4,032 |
| Combat | [Before](review/before_combat.png) | [New](review/after_combat.png) | 38 → 38 | 17,336 → 19,060 |
| Buttons | [HUD](review/before_combat.png) | [Loadout](review/abilities.png) | | |
| Upgrade cards | [Before](review/before_reward.png) | [New](review/reward.png) | | |
| Equipment | [Before](review/before_gear.png) | [New](review/gear.png) | | |

New presentations without direct equivalents in the baseline include [polearm](review/model_spear.png), [map](review/map.png), [merchant](review/shop.png), [camp](review/camp.png), [treasure](review/treasure.png), [boss choice](review/boss.png), [persistent Wrath](review/wrath.png) and [Whirlwind](review/whirlwind.png).

Browse [inventory](review/inventory.png), [upgrade illustrations](review/upgrades.png), [Flamefang](review/model_flamefang.png), [Worldbreaker](review/model_worldbreaker.png), [Bloodrage](review/model_bloodrage.png), [Eye of the Storm](review/model_eye_of_the_storm.png) and [Deathbringer](review/model_deathbringer.png).

## Actor integration

Keep the existing setup, equip, attack, hit, die and contact connections. The melee anticipation and strike still take 0.08 + 0.12 seconds. The existing articulated rig, skinned sleeves and cape remain. Polearms use the one-handed shield stance. Some large axe heads overlap the silhouette from oblique views.

```gdscript
knight.equip_visual("weapon", "eye_of_the_storm", "legendary")
var effects = preload("res://characters/ultimates.gd").new()
knight.add_child(effects)
effects.impact.connect(on_visual_pulse)
effects.start_whirlwind()
# Call effects.stop() when the authoritative effect ends.
```

- See [all slot IDs](../../characters/README.md) and [weapon families](../../equipment/forge.gd). Use common, uncommon, rare, epic or legendary for any slot. Invalid combinations return false. An empty ID clears the slot.
- The weapon attachment is `knight.weapon`. Its Marker3D children BladeRoot and BladeTip are also exposed as blade_root and blade_tip. For ordinary strikes change the lead developer's WeaponTrail preload to `res://equipment/trail.gd` to sample the new markers with the existing configure and stop_recording calls. The old script uses fixed lengths.
- Attach one effects node after setup. Call start_wrath(), start_whirlwind() or stop(). Listen for started(id), ended(id) and impact(index). These visual pulses never apply damage. Each active effect records its own trail. Avoid duplicating the regular trail and overlapping attack or approach tweens during the spin.

## UI integration

Instantiate scripts under `res://ui/visuals/`, add as children and size before configuring. See [preview.gd](preview.gd) for complete data examples.

```gdscript
var bar = preload("res://ui/visuals/loadout.gd").new()
add_child(bar)
bar.size = Vector2(456, 92)
bar.set_loadout([{"id":"block"}, {"id":"pummel"}], 76)
bar.requested.connect(on_ability_requested)
bar.slots.block.update_state(seconds_left, seconds_total, rage_fraction, blocked)
```

- Replace the whole loadout when unlocks change. Pass only the chosen ultimate. Each entry takes id and optional locked and ultimate flags. A button supports set_locked(bool) and update_state(left, total, rage_fraction, blocked). The caller supplies normalized Rage and availability. IDs are block, pummel, cleave, execute, slam, wrath, whirlwind, blood_strike and thunder_clap.
- reward_card.gd at 144×304 accepts configure({id, name, rarity, stat, effect}) and emits selected(id). Supply optional art key or texture. Ability improvements reuse the corresponding painted ability with a separate frame. style.gd accepts an _improvement suffix. Keep text short.
- equipment_card.gd at width 356 accepts configure(item, equipped). Supply id, name, type, rarity, stats (numeric dictionary), optional affixes and bonuses (string arrays), legendary (string) and art or texture. Equipped takes name and stats. Use a ScrollContainer for long lists.
- dungeon_map.gd accepts set_graph(entries, connections, scroll_offset). Each entry has a unique string id, kind, at (Vector2 pixel center) and state. Pass directed pairs of known IDs. Kinds are entrance, combat, elite, treasure, shop, campfire, mystery and boss. Call set_state(id, state) with visited, current, available or unavailable. Only available buttons emit destination_requested(id). The caller controls progression.
- encounter.gd at 480×800 accepts configure(kind, title, options) and emits chosen(id). Treasure and boss accept up to three reward dictionaries. Shop and camp accept up to three {id, art, name, detail, disabled} entries. Rebuild screens deferred from selection handlers.

## Validation

Godot 4.5.1 Compatibility on Linux Mesa llvmpipe. Clean staged import, all three headless and rendered smoke suites, both capture scripts and non-threaded Web release export passed. The baseline reward capture logged an ObjectDB leak on shutdown. Final rendered runs logged the driver's unsupported V-Sync warning. No browser runtime, physical touch, device FPS or GPU memory measurements. The visual smoke simulates mouse clicks, checks locked and cooldown states, graph input, 50 weapon and tier combinations, pulses and restoration.

```sh
godot --headless --import
for suite in characters environments ui/visuals; do
  godot --headless --fixed-fps 60 --script "$suite/smoke.gd"
  godot --audio-driver Dummy --fixed-fps 30 --resolution 480x800 --script "$suite/smoke.gd"
done
godot --fixed-fps 30 --resolution 480x800 --script ui/visuals/compare.gd
godot --fixed-fps 30 --resolution 480x800 --script ui/visuals/capture.gd
mkdir -p build/web
godot --headless --export-release Web build/web/index.html
```

Only run compare.gd with `-- --before` against the original checkout with the script copied in. The review folder is ignored by Godot. The staged export produced a 9,028,908-byte pack and 38,034,280-byte WASM. Source art directory about 2.42 MB including metadata. Viewport counters at capture time showed 43 canvas draws for map, 143 for equipment, 202 for three rewards and 348 for the full ability gallery. The inventory gallery peaked at 416. Avoid rendering every gallery in gameplay. Armory, Wrath and Whirlwind used 18, 22 and 24 visible 3D draws respectively. Fixed timestep captures measure scene complexity only.

## Sources and licenses

- Original project geometry and code extended in this branch. Existing project cave and crypt paintings and radial falloff are reused. The 50 WebP files in assets/power were created with OpenAI image generation for this project, including individual 256×256 illustrations sliced from sheets, two painted material atlases and three portrait scenes. No third-party game artwork was copied. Eclipse shares the Bloodrage inventory illustration. Several armor variants share slot art.
- [Cinzel](https://github.com/google/fonts/tree/main/ofl/cinzel), copyright 2020 The Cinzel Project Authors. Unmodified variable font bundled under [SIL OFL 1.1](../../assets/power/OFL.txt), permitting commercial bundling, redistribution and modification subject to the license. CinzelLicense.tres also carries the notice in the export.
- Reviewed Quaternius [Knight](https://quaternius.com/packs/knightcharacter.html), [RPG Characters](https://quaternius.com/packs/rpgcharacters.html), [Fantasy Props](https://quaternius.com/packs/fantasypropsmegakit.html) and [Modular Fantasy Outfits](https://quaternius.com/packs/modularcharacteroutfitsfantasy.html). The pack pages link [CC0](https://creativecommons.org/publicdomain/zero/1.0/). The proportions, scenery focus or rig conversion cost favored retaining the existing actor sockets and adding original geometry and painted materials. No external models or purchased packs are included.
