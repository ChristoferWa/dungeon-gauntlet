# v0.2.3 live combat review

| Production before | Approved #14 | Web release after |
|---|---|---|
| ![Netlify](before.png) | ![Reference](../../ui/cartoon/review/combat.png) | ![WebGL](web.png) |

Only the center image above is a showcase. The first room actually rolls Bonecrawler and Flesh Hound. The reference has a caster, example health and navigation controls. The game keeps its own wave, health, Rage, inventory, cooldowns and progression.

## Playable main.tscn at 480×800

| Start | Map | First combat |
|---|---|---|
| ![Menu](menu.png) | ![Map](map.png) | ![Combat](combat.png) |
| Auto-attack | Shield Block | Pummel |
| ![Auto](auto.png) | ![Guard](block.png) | ![Strike](pummel.png) |
| Death | Upgrade | Inventory |
| ![Death](death.png) | ![Boons](upgrade.png) | ![Bag](inventory.png) |
| Equipped axe | Broodmother | Bone King |
| ![Equipment](equipment.png) | ![Cave boss](boss.png) | ![Crypt boss](king.png) |
| Crypt elite | Interrupt | Wrath |
| ![Elite](crypt.png) | ![Interrupt](interrupt.png) | ![Wrath](wrath.png) |
| Whirlwind | Chromium Pummel | Chromium rewards |
| ![Whirlwind](whirlwind.png) | ![Web attack](web-pummel.png) | ![Web rewards](web-reward.png) |

## Reproduce

Run from the root with Godot 4.5.1 and the Web non-threaded release template installed.

```sh
godot --headless --editor --import --quit
godot --headless --fixed-fps 30 --script tests/cartoon_live_smoke.gd
godot --resolution 480x800 --audio-driver Dummy --fixed-fps 30 --script tests/cartoon_live_smoke.gd -- --capture
mkdir -p build/web
godot --headless --export-release Web build/web/index.html
python3 -m http.server 8080 --directory build/web
```

Omit `--capture` to run the rendered assertions without replacing native images. The headless gate checks actor visibility, texture identity, input and game state. Only the rendered test checks pixels. It pauses the simulation, toggles each body alone and compares the final window readbacks. An opaque overlay or a hidden sprite fails this check. A separate actor-tree check rejects visible legacy models. The review directory is excluded from Godot import and export with `.gdignore`.

For the Web check use a fresh 480×800 touch context in Chromium. Tap Start New Run, the middle entrance node, Shield Block and Pummel. Check the console during the fight and wait for the blessing cards. The Web captures here came from a locally served release. The before image came directly from https://dunggaunt.netlify.app/.

The live smoke drives the real menu, map, initial fight and victory without adjusting damage, HP or attack timers. Later coverage uses fixtures. It returns to the map, adds a seeded loot-generator axe to the bag, taps through equip, advances the graph to the last row and taps the boss. The crypt, interrupt window and both mutually exclusive ultimate states are set up separately. These demonstrate rendering and event handling, not a complete multi-act playthrough.

## Presentation

The approved stage owns an independent orthographic world on layer 0. The room remains behind it and the HUD on layer 1 owns target input. The original actor nodes stay hidden from creation and provide the original gameplay transforms, equipment validation and death completion signals. Register future enemies explicitly in `characters/cartoon_layer.gd` and supply atlas regions in `ui/cartoon/skin.gd`. The stage's demo partner hit is disabled in live mode. Only gameplay triggers damage reactions.

The knight and undead reuse the project's PR #14 artwork. Bone King uses the larger armored undead region as in the original live mapping. Weapons use the existing family and legendary illustrations with additional tints. Armor changes retain their stats and inventory representation. The body illustration has fixed armor. The new `ui/cartoon/art/beasts.webp` is original OpenAI-generated art for this project, packed as a 1024×512 transparent atlas. No third-party pack or attribution requirement was added.
