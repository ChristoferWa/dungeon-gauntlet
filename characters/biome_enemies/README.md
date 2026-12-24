# Into the Depths • illustrated fighters

![Roster](review/collection.jpg)

| Act | Hero scale comparison | Three enemies | Motion |
|---|---|---|---|
| Hollow Caverns | [Broodmother](review/boss0.png) | [Combat](review/combat0.png) | [GIF](review/motion0.gif) |
| Forgotten Crypt | [Bone King](review/boss1.png) | [Combat](review/combat1.png) | [GIF](review/motion1.gif) |
| The Molten Forge | [The Infernal Smith](review/boss2.png) | [Combat](review/combat2.png) | [GIF](review/motion2.gif) |
| Frostbound Citadel | [The Frozen Warlord](review/boss3.png) | [Combat](review/combat3.png) | [GIF](review/motion3.gif) |
| The Abyss | [The Abyssal King](review/boss4.png) | [Combat](review/combat4.png) | [GIF](review/motion4.gif) |

## Integration for the stage owner

Based on v0.4.0 at 0f29041. Shared scripts and gameplay are unchanged. The gallery runs independently.

1. In main.gd pass the stable ID or English display name to the enemy branch of CartoonLayer.attach. Keep the existing Warrior path and the live stage flag. Preserve encounter placement, warnings, hit scheduling and cleanup.
2. In characters/cartoon_layer.gd preload res://characters/biome_enemies/adapter.gd as Enemies. Replace only the enemy fighter allocation with the call below. Keep the existing body, anchor and base assignments and exit cleanup. Use width 0 for catalog sizes or a positive stage width for perspective. Handle an empty result before accessing the sprite.

```gdscript
fighter = Enemies.attach(stage, kind, Vector2(placement.x, placement.y))
```

3. In CartoonLayer.animate after the dead guard, route catalog fighters as follows. Keep stage.gd unchanged. The adapter delegates idle, hit and die to the existing stage. Calling the adapter recursively from Stage.animate would break that delegation.

```gdscript
if fighter.has("profile"):
    Enemies.play(stage, fighter, move)
    return
```

4. For timed actions pass the positive visual duration in seconds as argument four and the aim point relative to the enemy anchor in stage units (+Y up) as argument five. The default is (-190, 64). Attack winds up for 28% or 44% for heavy actors. Cast winds up for 55%. The following 20% is the strike, followed by recovery. A slash cues physical actions and a rotating sigil cues interruptible casts. Send idle on cancellation. Hit flashes during an action. Die terminates the presentation. Keep the existing UI warnings above the viewport. No animation applies damage or decides whether interruption succeeds.
5. progression/dungeon_map.gd can reference Catalog.ACTS by zero-based act index. The final ID is the boss. Keep encounter selection in gameplay. No loot.gd hook is needed.

## Contract

Catalog.lookup(key) accepts snake_case or display names, including the optional leading The. Unknown keys return an empty dictionary. The returned id and name identify the actor. body is a cached Texture2D. width is its nominal pixel width on the 480×800 stage. Height follows the texture aspect ratio. attachments lists stage hand items and supplemental crown or hover rune keys. motion selects quick, heavy or hover. effect and color select the accent artwork and tint. boss_fx specifies the optional rotating seal. kind is the legacy atlas index or -1. Never use the stage's internal fighter.kind for gameplay identity.

The adapter returns a normal stage fighter dictionary with profile, cue and fx. The stage supplies breathing and hovering. New weapons are painted into the silhouettes. Legacy weapons pivot separately. Seals rotate behind the body. Two reusable effect sprites per actor avoid particle emitters, threads and per-frame texture loads. The review directory is excluded from Godot imports.

## Reproduce from the project root

```sh
godot --headless --import
godot --rendering-method gl_compatibility --audio-driver Dummy --fixed-fps 12 --script characters/biome_enemies/review.gd
bash characters/biome_enemies/package.sh
```

Use a graphical display for the second command. Packaging uses ImageMagick and FFmpeg. Each act produces 64 frames showing idle, attack, cast, hit and death. The GIFs are reduced to 300×500. The collection groups cropped viewport captures at native scale.

## Sources and rights

The 18 transparent WebP bodies were generated for this project with [OpenAI image generation](https://openai.com/policies/terms-of-use/). Applicable OpenAI output terms apply. No external art packs or third-party licenses were added. Original sheet IDs and row-major order follow.

- a44d30e1-e3bd-40f9-a1ee-3ff17f0ae651 — venom_spider, restless_specter, skeletal_reaper, flame_imp, molten_golem, forge_guardian, fire_elemental, infernal_smith, frost_wolf.
- 97117b14-c6a1-4259-9fb1-d35b0d27ca57 — frozen_guard, ice_elemental, frost_mage, frozen_warlord, void_stalker, corrupted_knight, abyssal_caster, shadow_beast, abyssal_king.

ImageMagick isolated the sprites and encoded WebP at quality 94. Six original SVGs were authored directly for this project. The project retains its existing distribution terms. No separate open-source license is asserted. Existing party.webp, beasts.webp, gear.webp, nodes.webp, hall.webp and the modular hero come from the base commit. See [cartoon asset credits](../../ui/cartoon/README.md) and [Lilita One OFL 1.1](../../ui/cartoon/art/OFL.txt) for the sheet lettering.

## Runtime art inventory

| File | Dimensions | Bytes |
|---|---|---:|
| abyssal_caster.webp | 365x380 | 76422 |
| abyssal_king.webp | 380x363 | 78894 |
| corrupted_knight.webp | 380x326 | 64166 |
| fire_elemental.webp | 348x380 | 70010 |
| flame_imp.webp | 380x358 | 72316 |
| forge_guardian.webp | 380x368 | 66452 |
| frost_mage.webp | 380x375 | 77352 |
| frost_wolf.webp | 380x362 | 68542 |
| frozen_guard.webp | 380x367 | 72456 |
| frozen_warlord.webp | 380x325 | 75020 |
| ice_elemental.webp | 380x360 | 82118 |
| infernal_smith.webp | 380x354 | 65464 |
| molten_golem.webp | 380x338 | 63192 |
| restless_specter.webp | 351x380 | 62236 |
| shadow_beast.webp | 379x380 | 69484 |
| skeletal_reaper.webp | 380x376 | 71676 |
| venom_spider.webp | 380x338 | 61498 |
| void_stalker.webp | 380x346 | 64416 |
| comet.svg | 130x88 | 226 |
| crown.svg | 100x62 | 349 |
| rune.svg | 112x112 | 236 |
| shards.svg | 128x100 | 235 |
| slash.svg | 152x132 | 156 |
| splash.svg | 120x100 | 301 |

## Verification and limits

- Godot 4.5.1 stable f62fdbde1, OpenGL Compatibility on Mesa llvmpipe. All five acts passed the review script at 12 fixed FPS. It checks display-name round trips, textures, viewport dimensions, saved captures and death flags. Reviewed the lineups, weapon and crown placement, and selected action frames. Runtime art totals 1,263,217 source bytes excluding import metadata and existing resources.
- The existing headless tests/cartoon_live_smoke.gd passed at the documented 30 fixed FPS. Initial runs without fixed timing and at 60 FPS failed automatic attack and Pummel contact assertions that sample specific frames. The smoke test exercises the unchanged live game.
- Captures use the shared hall and a stationary hero for scale. Dedicated arenas, live warning overlap, gameplay synchronization, mobile hardware and Web export still need integration testing. No enrage variant is included.
