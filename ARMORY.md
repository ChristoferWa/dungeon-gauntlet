# Dungeon Gauntlet 0.4.0 • Modular equipment

The hero begins with a worn iron sword and wooden buckler. Each earned design changes the combat sprite, paper doll, bag icon and comparison art. Tap an equipped item on the map or in a shop to move it back into the bag when space is available. Empty weapon and shield slots restore the starter art. Other empty slots disappear.

![Starting, early, mid-run, epic and legendary warriors](tests/armory/progression.png)

## Collection

66 distinct designs across six equipment slots. Each design has one fixed rarity. The [catalog](equipment/designs.gd) maps permanent visual keys to illustrated tiles. Three weapon families share the weapon slot.

| Family | Count | Common | Uncommon | Rare | Epic | Legendary |
|---|---:|---|---|---|---|---|
| Swords | 10 | Worn Iron Sword, Steel Longsword | Knight’s Broadsword, Crescent Blade | Runic Greatsword, Frostbite | Emberblade, Soulreaver, Dawnbringer | Bloodrage |
| Axes | 8 | Rusted Hatchet, Iron Battleaxe | Twin Moon Axe, Executioner’s Axe | Frostcleaver, Skullsplitter | Infernal Reaver | Worldbreaker |
| Polearms | 8 | Wooden Spear, Iron Pike | Halberd, Crescent Glaive | Royal Partisan, Soulpiercer | Dragonfang | Eye of the Storm |
| Shields | 10 | Wooden Buckler, Plank Shield | Rivet Roundshield, Iron Kite | Knight’s Tower, Lioncrest | Boneguard, Runic Bulwark, Dragonhide | Reprisal |
| Helmets | 8 | Leather Hood, Iron Cap | Sentry Helm, Knight’s Helm | Horned Helm, Winged Helm | Dreadskull | Spellbreaker’s Crown |
| Shoulders | 8 | Leather Guards, Iron Plates | Steel Pauldrons, Layered Guards | Spineguards, Bone Mantle | Royal Pauldrons | Pauldrons of Endless Rage |
| Chest | 8 | Leather Vest, Brigandine | Chainmail, Iron Breastplate | Knight’s Plate, Royal Harness | Runic Cuirass | Last Stand |
| Capes | 6 | Traveler’s Rags, Trail Cape | Battle Cloak | Royal Embroidery | Shadowweave | Quickstep |

![Inventory artwork grouped by family and rarity](tests/armory/collection.png)

## Gameplay review

- Compare [starter](tests/armory/start.png), [early](tests/armory/early.png), [traveler](tests/armory/traveler.png), [sentry](tests/armory/sentry.png), [mid-run](tests/armory/mid.png), [mixed](tests/armory/mixed.png), [rare](tests/armory/rare.png), [epic](tests/armory/epic.png) and [legendary](tests/armory/legendary.png).
- Inspect the [matching inventory](tests/armory/inventory.png) and [Frostcleaver versus Worldbreaker](tests/armory/compare.png).
- Watch [sword, axe and polearm attacks](tests/armory/strikes.webp), [two blocks and Pummel](tests/armory/counters.webp), [Cleave, Execute and Shield Slam](tests/armory/skills.webp) and [Wrath and Whirlwind](tests/armory/ultimates.webp).
- Follow the Chromium run through [treasure comparison](tests/armory/web-offer.png), [equip](tests/armory/web-equipped.png), [unequip](tests/armory/web-removed.png) and [combat after re-equipping](tests/armory/web-combat.png).

The desktop test runs the actual main.tscn and equips seeded loot directly. It holds the first encounter’s idle pose and HUD for consistent side-by-side inspection. The act shown on those frames is the test scene, not the drop source. The animation sequences use real gameplay commands against a boss. The browser run used normal gameplay and no item fixtures.

## Integration

- The existing actor validates slot, legacy model ID and tier. On the layered hero it skips building hidden armor meshes and emitters. Gameplay IDs and legendary mechanics stay compatible. The design selector uses a hash of the existing loot RNG state before stat rolls. It consumes no additional draws. Rarity and family determine the eligible pool.
- The item stores visual_id, icon_id and effect_id separately from stats. The same cached atlas provides fitted combat layers and cropped icons. The inventory instantiates the same portrait stage. Comparing items does not dress the live hero.
- The torso carries cape, body, far shoulder, chest, helmet, near shoulder and shield. The hand carries the weapon with its grip at (18, 142) in a 160-unit frame. Swaps reuse sprite nodes. Swords sweep, axes wind up further and polearms thrust. Counter and contact timings are unchanged.
- Common through Rare have no persistent effects. Epic gems pulse. Legendary pieces add moving glyphs and three small motes each, with different palettes and paths. Bloodrage, Worldbreaker and Eye of the Storm tint the existing trail. Cast cancellation flashes the crown and ultimate activation lights the pauldrons. Wrath warms armor and weapon while Whirlwind spins the equipped rig.

## Measurements and tests

Godot 4.5.1 Compatibility, 480 × 800 portrait. Clean import, headless and rendered gameplay smoke, progression and armory tests passed. Mesa llvmpipe rendered the desktop frames. The release Web export passed with threads disabled. Chromium with SwiftShader reported WebGL 2 and a single-threaded build. The first Chromium attempt had no WebGL context on the old display. Retrying on the active virtual display succeeded.

All 66 designs were produced by real loot rolls and had distinct, nonempty image data. The tests exercise every layer, both shoulders, unequip, sale, discard, inspection, reset, inventory agreement, effects, counters and attack contact. The progression suite checks Act 1 exclusions with maximum luck. The 1,800-sequence simulation output matched the committed 0.3.0 results byte for byte.

| Measurement | Result |
|---|---:|
| Transparent PNG atlas | 2,016 × 2,016, 1,016,098 bytes |
| Tile | 224 × 224 |
| Imported texture | 871 KiB on disk |
| RGBA8 pixels before driver overhead | 15.5 MiB |
| Clean Web pack | 13,450,608 bytes, up 563,368 from 0.3.0 |
| WebAssembly | 38,034,280 bytes |
| Full legendary outfit | 24 effect sprites per stage |
| 1,000 repeated cached full-outfit dress calls | 24.6 ms in the rendered test, 72.2 ms in the final headless run |

The timing measures reapplying a cached outfit on this cloud computer. It excludes drawing, initial loading and switching to uncached effects. Physical phone performance and every possible mixed set remain unverified. The illustrated HUD portrait is static. Browser verification covered a common shield, while legendary interactions were verified in the desktop renderer. The review media directory is excluded from Godot import and export.

## Art sources and reproduction

The new designs, alternate shoulder pieces and effect marks are original vector paths authored for this project in [warrior_art.gd](scripts/warrior_art.gd). The body reuses this repository’s previous warrior drawing. No external equipment art, fonts or new third-party licenses were introduced. Existing game assets retain their original terms. The sheet uses the existing Lilita One font under the [SIL Open Font License](ui/cartoon/art/OFL.txt).

Run from the imported project root with Godot 4.5.1. The committed atlas is ready for export. The first two commands regenerate it when the source paths change.

```sh
godot --headless -s scripts/warrior_art.gd
godot --headless --editor --import --quit
godot --headless --fixed-fps 30 -s tests/cartoon_live_smoke.gd
godot --headless --fixed-fps 30 -s tests/progression.gd
godot --headless --fixed-fps 30 -s tests/armory.gd
godot --headless -s tests/balance.gd
godot --fixed-fps 30 -s tests/armory.gd -- --capture
godot -s tests/collection.gd
bash scripts/armory_previews.sh
```

The last three commands require a display, ImageMagick and FFmpeg with animated WebP support. Capture writes temporary frames under /tmp/motion. The build script runs the three headless gameplay suites before export.
