# Risk and reward • 0.3.0

The old opener could roll two fast attackers, then three enemies in the next fight. Gear could grant 14 damage before rarity scaling against a starting attack of 12. A 5.5× legendary multiplier, 22% compounded growth per act, a fast sword, Wrath and offensive relics amplified each other. Large health rolls also made Bloodstone, Ancient Fang and percentage healing particularly efficient. A boss could award gold, boon, gear, skill, relic and ultimate together. Winning early often decided the run.

## Combat and routes

- Start at 100 HP and 12 damage with Shield Block and Pummel. Act 1 opens with one Bonecrawler. The next combat at depth 1 teaches interrupting a single Hexer. Later normals use two opponents and elites use three. First attacks move from random 1.9–3.8 seconds plus 0.45 per enemy to 3 seconds plus 1.6 per enemy. Repeat periods remain 2.9/3.8/4.8 seconds with ±0.25 jitter. Physical block still prevents 80%. Magic still deals 1.55× and can be interrupted.
- Depth d is zero-based. Replace 65 + 11 × fight count HP with (50 + 4d) × S, where S = 1 + 0.17 × (act − 1). Elite HP multiplier falls from 1.35 to 1.08. Hit damage moves from 5 + 1.3 × fight count to 5 + 0.48d + 1.25 × (act − 1), multiplied by 1.12 for elites. Taking more fights no longer scales the boss. Boss HP is 360 × S instead of 3× normal. Alternating physical and magical attacks still cost 52% and 44% of maximum HP before mitigation. Enrage starts at 25%, raises damage 12% and shortens the interval from 6 to 4.8 seconds.
- Mirrored lanes give two forward links per room until the boss. Campfires sit on an outer lane at depths 4 and 8. The middle lane can lead away from recovery. No backtracking. The optional shrine trade changes from 10 HP for 30 gold to 10 HP for 18–45, disabled at 10 HP or less.
- Gold remains 15/35/60 for normal/elite/boss. Items cost 20 + 15 per tier, resale half rounded down. Normals award a boon or a 25% equipment draft. Elites award gear plus one remaining regular skill, dropping the boon and 65% relic roll. The first boss gives gold, one gear draft and a permanent choice of ultimate for the run, with no free heal. Later bosses also offer any remaining skill and an unowned relic. There is no passive victory heal without a relic.
- Crystal Hollow offers a capped 30% rest or +1 damage for this run, down from +3. Swapping gear cannot restore health.

## Equipment rolls

Percent per offered item before luck. Shops and chests use the normal table at the current depth. The last row group caps rarity growth.

| Act and source | Common | Uncommon | Rare | Epic | Legendary |
|---|---:|---:|---:|---:|---:|
| 1 depths 0–2 |75|25|0|0|0|
| 1 later |45|40|15|0|0|
| 1 elite |25|45|27|3|0|
| 1 boss |0|25|60|15|0|
| 2 normal |25|45|27|3|0|
| 2 elite |10|35|45|9|1|
| 2 boss |0|10|55|32|3|
| 3 normal |15|40|36|9|0|
| 3 elite |6|25|49|17|3|
| 3 boss |0|6|46|42|6|
| 4+ normal |10|30|44|16|0|
| 4+ elite |4|18|47|26|5|
| 4+ boss |0|4|36|51|9|

Dragon’s Eye has a 15% chance to move up one eligible tier through Epic only. Boons use 75/25 in Act 1 and 45/40/15 afterward. Damage base drops from 2 to 1. Health, healing, rage, cooldown and armor bases stay 6/10/1/2/2. Tier multipliers change from 1/1.7/2.5/3.8/5.5 to 1/1.3/1.7/2.2/2.2 with ±15% rolled variation and integer rounding. Rage from boons caps at +4 per swing, cooldown reduction at 25% instead of 40%, armor at 25% instead of 45%.

Three distinct slots are sampled from six. Helmet, chest, shield and cape start at 5/9/4/3 HP with Pummel, Execute, Block duration and Slam bonuses respectively. Shoulders grant +1 damage and Cleave. Each armor trait gives 4 + 2 × tier percent. Sword damage by tier is 1/1/2/3/3, axe adds 2 and polearm adds 1. Intervals are 0.9/1.02/0.96 seconds, previously 0.9/1.25/1.1. Common weapons roll one trait, others two, each 3 + tier through 6 + 2 × tier percent. Matching bonuses add to a 25% cap.

Wrath changes from +50% damage and +30% speed to +30% and +20% for eight seconds. Minimum swing interval is 0.75 seconds. Ultimate cooldown only advances in combat. Bloodrage extends Wrath by two seconds per kill up to four instead of six. Worldbreaker adds 20% attack power per Whirlwind pulse instead of 35%. Storm interrupts active casts. Their signature affixes are 12% instead of 25/30/30%. Spellbreaker subtracts two seconds from Slam on interrupt and Endless Rage subtracts three seconds from ordinary skills on ultimate use, replacing resets. Last Stand reduces damage by 15% below 30% HP, Reprisal boosts the next auto after a block by 40% without stacking, and Quickstep subtracts one second from the ultimate cooldown on a manual interrupt.

Bloodstone heals 2 per kill instead of 5. Ancient Fang heals 2% of actual damage up to 5 per fight instead of uncapped 3%. Other relics retain their values and cannot be duplicated.

## Simulation

Godot 4.5.1, 300 seeds per policy (101–400), three acts, 1,800 sequences per revision. Run `godot --headless -s tests/balance.gd` after import. For the baseline copy just that script into a clean checkout of cc6c35b, import, then append `-- legacy`. [Before](tests/results/before.txt) and [after](tests/results/after.txt) include per-depth survivors/entrants, mean remaining HP including deaths, entry damage, max HP, wallet, elite wins/attempts, total income, healing, camp visits/rests, offered rarities and earliest equipped legendary act.

| Policy | First boss wins before → after | Second | Third |
|---|---:|---:|---:|
| Recovery |254 → 193|249 → 118|247 → 66|
| Combat |164 → 140|124 → 50|81 → 22|
| Elite |226 → 173|212 → 83|204 → 31|
| Merchant |218 → 173|206 → 100|189 → 53|
| Skilled |266 → 276|262 → 253|261 → 205|
| Average |241 → 196|229 → 99|213 → 45|

The average policy reached boss one 298 times versus 264. Mean entry damage dropped from 65.73 to 16.20 and maximum HP from 201.3 to 118.4. Average remaining HP fell from 82.8 to 29.0. All six policies first equipped a legendary in Act 2 instead of Act 1. The combat policy’s 22 third-boss wins and the skilled policy’s 205 suggest testing recovery access and counter difficulty with people before further tuning.

These are simulations, not human clear rates. They use production maps and loot, fixed 100 ms combat steps, 77% counter accuracy or 96% for skilled play, a skill damage proxy and an eight-second ultimate approximation in later acts. They omit exact animation queues, relics, affix and cooldown interactions, shrine trades and inventory sales. The model prioritizes damage and healing and cannot establish parity between builds.

## Art and verification

[Start, rare and legendary](tests/progression/comparison.png) are adjacent 480×800 captures of main.tscn. [All frames](tests/progression/) include individual slots, inventory, map, camp, both boss choices and Chromium. The rendered test supplies deterministic equipment and room states, including a complete legendary set for inspection. This is not a claim that one run dropped all those items. Browser frames use ordinary gameplay.

The new transparent atlas is original vector artwork authored for this project in [warrior_art.gd](scripts/warrior_art.gd). Regenerate with `godot --headless -s scripts/warrior_art.gd` then import. No external assets or new third-party licensing terms were added. Existing gear, legendary weapons, portraits and camp art retain their original terms. The HUD portrait remains static.

Clean import and single-threaded Web release export passed. Run both `tests/cartoon_live_smoke.gd` and `tests/progression.gd` with `godot --fixed-fps 30 -s` either headless or on a display. Both passed headless and rendered using Compatibility on Mesa llvmpipe. An earlier run warned about ObjectDB instances on shutdown. Giving the audio mixer time to release voices cleared that warning in the final rendered run. Chromium WebGL 2 verified the starter, block, boon, shrine, merchant, elite, gear comparison, equip, skill and next combat. Physical phones and long human runs remain untested.
