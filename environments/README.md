# Dungeon environments

Run `godot environments/showcase.tscn` to select Left, Fork, Right or Biome. For the plain demo run `godot environments/demo.tscn` from the project root. Left continues in the same room style. Right simulates a boss exit and switches between the cave and the Forgotten Crypt. Tap the chest to reveal the routes again. The demo uses the existing Warrior and has no combat or reward logic.

## Lead integration

1. In `build_room()`, instantiate `res://environments/dungeon.tscn` as an identity child of the game root in place of the old room geometry, camera and lights. Keep the hero creation. Set the game's camera reference to `room.camera`. Keep actors as siblings of the room. The scene owns the current orthographic camera and uses CanvasLayer 5 for prompts and fades.
2. Use `room.hero_spawn()` for home and `room.enemy_spawns(count)[i]` in `next_wave()`. Call `room.add_shadow(actor)` once per actor. Keep the initial direct wave start.
3. After victory, wait for the attack tween to finish. Leave combat inactive. To gate the existing upgrade UI behind a chest, call `room.show_chest()` and present the choices on `chest_opened`. Keep all reward decisions in the game.
4. In `reward()`, hide and disable the choice buttons and call `room.show_paths()` instead of immediately starting the next wave. Connect these signals once during setup.

```gdscript
room.path_selected.connect(func(side: int):
    var destination = &"crypt" if wave % 10 == 0 else room.biome
    room.transition_to(hero, side, destination)
)
room.encounter_ready.connect(next_wave)
```

The example keeps the crypt after the first boss. The caller can map either route to a different encounter. Keep the hero alive and give the room exclusive control of its transform until arrival. Avoid HUD controls over the doors and chest during selection.

## API after entering the tree

- `load_biome(id) -> bool` accepts &"cave" or &"crypt", clears prompts and resets the chest. Invalid or busy requests return false. The default is cave. `biome_loaded(id)` fires on every room setup, including initial ready and the covered part of travel.
- `hero_spawn() -> Vector3` and `enemy_spawns(count) -> Array[Vector3]` return local floor positions for the current game's zero to three enemies.
- `show_paths(single_side: int = 0)` presents a fork by default. Pass -1 or +1 for a single left or right route. The single route uses a dedicated painting, mirrored for left travel. Each control is 96×96. `path_selected(side)` emits once per selection with -1 for left or +1 for right.
- `transition_to(hero, side, destination = &"") -> bool` starts travel, retaining the current biome by default. Returns false on invalid or overlapping requests. Listen for `transition_started(side)` and `encounter_ready()`. A changed destination uses a violet fade and slower reveal.
- `show_chest()` offers one chest per room. Tap it or call `open_chest()`. Signals `chest_opening()` and `chest_opened()` bracket the animation. Wait for completion before showing paths.

## Art and performance

Original AI-generated cave and crypt paintings created for this project with OpenAI image generation. No third-party art packs, fonts or attribution requirements were introduced. The Warrior comes from the repository. Chest, arrows, shadows and effects use Godot primitives and procedural gradients.

The 1024×1536 paintings sit behind 3D actors, a drifting noise fog sheet and two layers of independently moving painted cutouts. The single-route painting loads on demand. A short crossfade hides layout changes. The new cave, passage, sanctum, bank and shrine artwork was generated for this project with OpenAI image generation. The staging assumes the project's 480×800 portrait stretch and fixed viewing angle. No free camera or floor physics. Two shadowless directional lights, one local chest light, 42 ambient CPU particles and 32 burst particles. Screenshots are excluded from Godot import via .gdignore.

## Verification

Run `godot --headless --import`, then `godot --headless --fixed-fps 30 --script environments/smoke.gd`. Expect `PASS dungeon smoke`. For screenshots remove `--headless` and append `-- --capture`. Use the repository Web preset with Godot 4.5.1 and its non-threaded release template. The standard export still launches main.tscn.
