# Into the Depths • environment kit

The [overview](review/overview.jpg) runs from Hollow Caverns through The Abyss, one column per act. Rows are ordinary variants 0–3 and the boss. Each link below opens the same slot across all five worlds.

[0](review/worlds_0.jpg) · [1](review/worlds_1.jpg) · [2](review/worlds_2.jpg) · [3](review/worlds_3.jpg) · [Bosses](review/worlds_boss.jpg) · [Motion](review/effects.mp4)

| World | ID | 0 | 1 | 2 | 3 | Boss |
|---|---|---|---|---|---|---|
| Hollow Caverns | cave | Crystal Chamber | Underground River | Abandoned Mine | Mushroom Grotto | Broodmother's Nest |
| Forgotten Crypt | crypt | Ancient Catacombs | Hall of Forgotten Kings | Haunted Burial Chamber | Ruined Chapel | Bone King's Throne |
| The Molten Forge | forge | Lava Crossing | Abandoned Smithy | Chain Chamber | Furnace Hall | Infernal Forge |
| Frostbound Citadel | frost | Frozen Courtyard | Icebound Armory | Glacial Bridge | Abandoned Royal Hall | Frozen Throne |
| The Abyss | abyss | Shattered Reality | Portal Chamber | Floating Ruins | Chamber of Shadows | Abyssal Throne |

## Gameplay integration

In the gameplay branch preload the catalog at script scope. Call the adapter in next_wave after the room finishes loading, with the selected world and ordinary index supplied by gameplay.

```gdscript
const Arenas = preload("res://environments/biomes/catalog.gd")

func apply_arena(world_id: StringName, arena_index: int) -> void:
    if not Arenas.present(room, cartoon_canvas, world_id, arena_index, room_kind == "boss"):
        push_error("Unknown arena %s / %d" % [world_id, arena_index])
```

The live v0.4.0 dungeon owns the backdrop. Keep its legacy cave/crypt encounter setup separate until gameplay extends its ID checks, enemy tables and transitions. Calling load_biome or changing layout overwrites the painting. Reapply after those operations. The adapter cancels the legacy fade, replaces the room dust with a sibling immediately behind the fighter viewport and leaves camera, HUD and actors alone. When returning to legacy scenery remove BiomeEffects from the stage parent, show and restart room.dust, restore backdrop.pixel_size to room.HEIGHT / float(room.CARTOON_HALL.get_height()) and reload the legacy room. The standalone showcase can instead pass the selected texture to both arena mesh materials and replace its gold motes with the overlay.

Static methods accept StringName IDs. arena_count returns four or zero. arena_texture(id, index) and boss_texture(id) load a single Texture2D on demand. environment_effects(id) returns a fresh Node2D for a 480×800 canvas. Invalid lookups return null. Each overlay updates up to 30 times per second with 36 motes and no gameplay RNG.

## Source and usage

OpenAI ImageGen generated five original five-panel paintings for this assignment from text descriptions of the listed landmarks, palettes and combat constraints. ImageMagick split the panels, trimmed borders and resampled each panel to 480×800 WebP. Source panels were approximately 307×1024 before trimming. No third-party stock artwork or separately licensed asset packs were used. Generated artwork is supplied for this project under the applicable OpenAI output terms. No separate public redistribution license is granted here. Review renders also contain the existing project assets and retain their existing rights.

The 25 source textures total 1,647,906 bytes. A single decoded RGBA8 painting occupies about 1.46 MiB without mipmaps. The all-resources Web preset bundles all paintings even though runtime loads are per room. The review folder has a .gdignore.

## Reproduce

Run from the project root with Godot 4.5.1 and a graphical display for capture.

```sh
godot --headless --import
godot --audio-driver Dummy --fixed-fps 15 --script environments/biomes/capture.gd -- --motion
mkdir -p build/web
godot --headless --export-release Web build/web/index.html
```

The fixture enters the live game with its own save path, stages two enemies or one boss and writes full-size WebPs under review. The optional motion flag writes 45 PNG frames per world to user://. Cave uses the existing Broodmother and other bosses use the Bone King for size checks.

## Verification notes

Godot 4.5.1 stable (f62fdbde1) completed a fresh headless import and a non-threaded Web release export. The export listed all 25 texture imports. Imported textures totaled 1,504,340 bytes, and the complete game pack was 14,973,404 bytes. The capture ran with Compatibility on Mesa llvmpipe under Xvfb, which warned that V-Sync changes were unsupported. No physical phone or mobile browser performance measurements were taken.

The review keeps the live HUD's act and encounter values from the fixture. They do not indicate the intended progression. The gameplay branch must supply those values and call the adapter. The animation shows one simultaneous three-second sample from each world.
