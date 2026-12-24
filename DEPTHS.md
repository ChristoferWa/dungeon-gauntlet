# Into the Depths · v0.5.0 release candidate

This candidate combines environments #20, atmosphere #21, progression #22 and monsters #23 on v0.4.0. The game loads the production catalogs directly. It carries remaining HP, gear, relics and abilities through the boss reward sequence, then ends with [victory and run options](tests/depths/victory.png) after Act 5.

## Live gameplay

All images below come from the main scene. The capture fixture selects connected boss and elite routes and accelerates boss deaths through the gameplay hit handler. Each pair of elite captures shows the full ordinary roster. A separate automated player completed the campaign using normal gameplay actions.

| World | Dedicated boss arena | Elite groups |
| --- | --- | --- |
| Hollow Caverns | [Broodmother](tests/depths/cave.png) | [First](tests/depths/cave-elite-0.png) · [Second](tests/depths/cave-elite-1.png) |
| Forgotten Crypt | [Bone King](tests/depths/crypt.png) | [First](tests/depths/crypt-elite-0.png) · [Second](tests/depths/crypt-elite-1.png) |
| The Molten Forge | [Infernal Smith](tests/depths/forge.png) | [First](tests/depths/forge-elite-0.png) · [Second](tests/depths/forge-elite-1.png) |
| Frostbound Citadel | [Frozen Warlord](tests/depths/frost.png) | [First](tests/depths/frost-elite-0.png) · [Second](tests/depths/frost-elite-1.png) |
| The Abyss | [The Abyssal King](tests/depths/abyss.png) | [First](tests/depths/abyss-elite-0.png) · [Second](tests/depths/abyss-elite-1.png) |

[Web intro](tests/depths/intro.png) · [Map](tests/depths/map.png) · [Audio settings](tests/depths/audio.png) · [Shield Block](tests/depths/block.png) · [Reward](tests/depths/reward.png)

## Timing investigation

The original smoke test failed at fixed 60 FPS and uncapped. Waiting 28 rendered frames allowed 933 ms at 30 FPS and only 467 ms at 60 FPS. The first auto attack is due at 700 ms and contact follows a 190 ms approach and 200 ms swing. Pummel can queue behind that attack. Frame-count assertions sampled before the expected events.

The test exposed a second risk. Timer expiry and contact callbacks were rounded to render frames. Combat counters, cooldowns and hero attack tweens now advance on the same 60 Hz physics clock. The live test waits for observable state with simulation deadlines. A separate test checks exact ticks with Pummel queued at first contact.

| Render mode | Attack starts | First damage | Pummel damage | Live combat |
| --- | --- | --- | --- | --- |
| Fixed 30 | 42 | 65 | 105 | Passed |
| Fixed 60 | 42 | 65 | 105 | Passed |
| Uncapped | 42 | 65 | 105 | Passed |

## Release checks

- Godot 4.5.1 stable on Linux passed clean import, character, environment, cartoon, visual, progression, armory and live combat suites. The Web build checks script and runtime error logs.
- The automated player used seed 711, chose legal routes, equipped offered items and used unlocked skills. At 30 and 60 FPS it reached victory in 50 rooms and 27 fights with 127.19 HP left. It used no injected damage, forced loot or extra healing.
- The map fixture produced 522 layouts across 1,000 seeds. It checked forward reachability, repeat rejection, recovery, roster identity, carried state, the first ultimate, final rewards and reset. The original progression tests cover rarity and legendary restrictions.
- All 20 ordinary paintings and five boss paintings matched their world catalog. The 24 unique actor IDs include a shared Grave Hexer. The adapter uses 18 individual illustrations and six existing illustrated profiles, including the crowned Bone King. The legacy 3D rigs stayed hidden. The capture checks covered profile textures, cast and strike animation, counter labels and boss death.
- The armory suite found 66 distinct designs. Rendered checks included attached weapon and armor layers, block, interrupts, ultimates and 24 effect sprites. No equipment definitions or loot weights changed.
- The game selects music and ambience at world entry, raises the boss stem for boss combat and restores the normal mix for rewards. Native tests checked playback position, cues, fades, menu cleanup and saved settings in a new mixer. The map Audio control exposes master, music, effects and mute.
- Touch testing caught a page being removed during input dispatch. Pages now hide and free at frame end. Chromium also exposed audible output after a mute toggle. The mixer now applies gain before mute and zeros gain while muted.

Chromium reached the reward screen after a touch-driven fight with no console or page errors. The Web Audio probe recorded peak levels of 0.122 on the map, zero across 20 muted samples and 0.088 after unmuting.

The non-threaded release produced a 19,760,940-byte PCK and 38,034,280-byte WASM file. The Chromium loader hid after 4.46 seconds over localhost with software WebGL. This single measurement includes browser startup of the game and depends on host load.

## Reproduction and limits

Run `bash scripts/build-web.sh` for the headless checks and single-threaded Web release. Run `python tests/web_portrait.py build/web` with Playwright and Chromium for the local touch and audio probe. Use `godot --fixed-fps 30 -s tests/depths.gd -- --capture` with a display to write Linux captures to /tmp. Use `tests/adventure.gd` for the normal-action campaign and `tests/contact_timing.gd` for the clock comparison.

The Linux renderer used Mesa llvmpipe. The rendered armory benchmark took 22.2 ms for 1,000 cached legendary dress calls. These are CPU timings for cached calls. Physical phone GPU performance, iOS Safari and speaker quality remain unverified. The Chromium portrait check uses a 390 × 844 touch viewport with letterboxing around the 480 × 800 game. Browser coverage stops after the opening fight. The full campaign ran natively.

## Simulated balance

The fixed-step proxy in `tests/balance.gd` ran seeds 101–1100 for each strategy on each revision. The baseline script only changed its sample count, loop bound and boss counters to cover five acts. Its fourth and fifth bosses are the old repeating encounters. Each cell gives v0.4.0 → this branch. Clears are cumulative out of 1,000 starts. Damage is the mean for runs reaching that boss, so later samples can be small. These are simulations, not human playtests.

| Strategy | Act 1 | Act 2 | Act 3 | Act 4 | Act 5 | Damage at first boss | Damage at last boss |
| --- | --- | --- | --- | --- | --- | --- | --- |
| rest | 680 → 686 | 436 → 444 | 252 → 237 | 146 → 146 | 71 → 61 | 16.14 → 16.25 | 25.18 → 25.83 |
| combat | 457 → 432 | 181 → 164 | 85 → 76 | 32 → 26 | 10 → 8 | 16.94 → 16.98 | 30.86 → 30.00 |
| elite | 606 → 562 | 277 → 252 | 91 → 69 | 17 → 30 | 4 → 2 | 15.98 → 16.04 | 23.75 → 25.00 |
| shop | 593 → 644 | 323 → 385 | 168 → 196 | 88 → 95 | 45 → 41 | 16.56 → 16.32 | 24.52 → 24.79 |
| skilled | 908 → 900 | 836 → 834 | 691 → 682 | 598 → 597 | 441 → 425 | 16.04 → 16.13 | 24.52 → 24.92 |
| average | 649 → 677 | 361 → 411 | 185 → 186 | 81 → 98 | 28 → 37 | 16.03 → 16.09 | 24.36 → 25.20 |

Shop-focused play gained 5.1 percentage points at the first boss and 6.2 at the second. Elite-focused play lost 4.4 points at the first. Average play gained 5.0 points at the second. Skilled completion fell from 44.1% to 42.5%. First-boss mean damage moved by at most 0.24. Route access warrants further playtesting, especially shop access and elite recovery. No combat or reward buffs were applied.
