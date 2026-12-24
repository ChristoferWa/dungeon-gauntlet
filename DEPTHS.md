# Five-act gameplay integration

This branch is based on v0.4.0 at `0f29041`. It keeps the application version unchanged. The following captures come from the playable main scene with Agent 1's catalog at `23ec72a` and Agent 4's presentation at `d9f84bd`. The fixture selects each boss node after entering a connected route, applies lethal damage through the gameplay hit handler and waits for death and rewards. The encounter count therefore reflects five fights. Later illustrations remain outstanding.

| Act | World | Boss and gameplay capture |
| --- | --- | --- |
| 1 | Hollow Caverns | [Broodmother](tests/depths/cave.png) |
| 2 | Forgotten Crypt | [Bone King](tests/depths/crypt.png) |
| 3 | The Molten Forge | [Infernal Smith](tests/depths/forge.png) |
| 4 | Frostbound Citadel | [Frozen Warlord](tests/depths/frost.png) |
| 5 | The Abyss | [The Abyssal King](tests/depths/abyss.png) |

[Web intro](tests/depths/intro.png) · [Web map](tests/depths/map.png) · [Victory and run options](tests/depths/victory.png)

## Integration contract

- `progression/worlds.gd` returns the one-based act definition, ordered roster, profiles, attack names and stable IDs. The two physical front-line alternatives use the same timing budget. Heavy uses the standard physical counter timing. Life, damage, loot, healing, gear and relic formulas remain unchanged.
- The ten rows keep their encounter mix. Linked rows mirror together, with additional forks around treasure, shops and mystery events. Every lane keeps a forward edge. The center usually offers a way around an outside elite. The first fight, two campfire windows and final elite versus recovery decision remain. Adjacent rows draw from disjoint arena pairs, rotated by seed and act. Skipping rooms can revisit a painting.
- Agent 1 owns `environments/biomes/catalog.gd`. The adapter calls the published `present(room, stage, biome_id, variant, boss)`, which installs the appropriate texture and effects behind the fighters. Ordinary indices are 0–3. Boss uses a dedicated texture and ignores the -1 sentinel. Without the catalog, the original hall remains with a warning. Integrate the environment branch before release.
- Agent 2 owns `characters/biome_enemies/catalog.gd`. The provisional adapter expects static `enemy_texture(id)` and optional `portrait_texture(id)` returning Texture2D. Confirm the API when published. IDs come directly from the roster or boss field. Existing v0.4.0 sprites remain for known kinds, including the legacy Bone King. Unavailable new illustrations show an explicit text diagnostic. No replacement artwork ships. Gameplay still drives swing, hit, counter and death events. Verify every illustration and portrait before release.
- The optional Agent 4 catalog at `ui/cartoon/worlds/catalog.gd` mounts once. Map generation and biome selection precede `world_changed(definition)`, which selects world audio and opens the intro. The overlay blocks map selection. Closing or skipping the boss intro starts combat, so the counter window cannot expire during the title card. After rewards, the defeated page closes before the next act or victory. Map backgrounds, campfire headers and victory use the catalog. Other room panels keep the original controls. Integrate the atmosphere branch separately.
- Boss rewards finish before progression. The last boss sets `completed`, `phase = "victory"` and `final_stats` with act, encounters, HP and gold. These stay in memory until a new run.

## Verification

Godot 4.5.1 stable, Linux, clean imports of the standalone and combined trees. Standalone headless live combat, progression including rarity restrictions, armory, character, environment, cartoon and visual tests passed. The new depths fixture passed on both trees. It generated 522 distinct layouts across 1,000 seeds, checked forward reachability, deterministic arenas, rosters, reward transitions, HP, equipment, relics, ultimate, victory and reset. The combined run also compared all 20 ordinary textures and five boss textures with the catalog.

The rendered live combat suite and five-act capture passed with Mesa llvmpipe. With both companion branches installed, the headless suites also passed. The live smoke test taps Skip for the intro and boss page. The progression fixture checks that the defeated page holds the current act until closed, then exercises the menu and reset. The combined non-threaded Web release ran in Chromium through menu, map, combat and reward with no console or page errors. The standalone Web export also reached rewards, but the strict console check failed on the missing biome catalog warning and its push_warning trace. No script exception occurred. The Web build script now checks import, test and export logs for errors.

Run `godot --headless --import`, then `godot --headless --fixed-fps 30 -s tests/depths.gd`. For captures run `godot --fixed-fps 30 -s tests/depths.gd -- --capture` with a display. PNGs go to /tmp on Linux.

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
