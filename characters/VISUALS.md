# Visual overhaul review

The left column of images shows main at 3f2836f (v0.0.8). The right column uses the feature branch. These are Godot 4.5.1 viewport captures with the Compatibility renderer. The first fight runs the real main scene with its HUD and actor scaling. The individual models use the same turntable and camera settings on both branches.

| View | Before | After |
| --- | --- | --- |
| game | ![Before](review/v8/before_game.png) | ![After](review/v8/after_game.png) |
| dungeon knight | ![Before](review/v8/before_dungeon_knight.png) | ![After](review/v8/after_dungeon_knight.png) |
| bonecrawler | ![Before](review/v8/before_bonecrawler.png) | ![After](review/v8/after_bonecrawler.png) |
| flesh hound | ![Before](review/v8/before_flesh_hound.png) | ![After](review/v8/after_flesh_hound.png) |
| grave hexer | ![Before](review/v8/before_grave_hexer.png) | ![After](review/v8/after_grave_hexer.png) |
| crypt guard | ![Before](review/v8/before_crypt_guard.png) | ![After](review/v8/after_crypt_guard.png) |
| cave single | ![Before](review/v8/before_cave_single.png) | ![After](review/v8/after_cave_single.png) |
| cave double | ![Before](review/v8/before_cave_double.png) | ![After](review/v8/after_cave_double.png) |
| crypt single | ![Before](review/v8/before_crypt_single.png) | ![After](review/v8/after_crypt_single.png) |
| crypt double | ![Before](review/v8/before_crypt_double.png) | ![After](review/v8/after_crypt_double.png) |

## Playing the previews

- Run `godot characters/preview.tscn`. Turn the model, cycle each Knight slot and select Attack to see the weapon contact pose against a Bonecrawler. [Equipment and character API](README.md)
- Run `godot environments/showcase.tscn`. Use the bottom controls to change the route layout and biome. Tap a route to travel and open the chest to restore the controls. [Environment API](../environments/README.md)
- Run `godot --audio-driver Dummy --fixed-fps 30 --script characters/comparison.gd` to refresh the after images. To repeat the baseline, copy the comparison script into a clean checkout of 3f2836f, create characters/review/v8, import and append `-- --before`. The script saves PNGs after drawing and prints visible viewport statistics.

## Cost and scope

| Visible viewport | Before calls | After calls | Before primitives | After primitives |
| --- | ---: | ---: | ---: | ---: |
| Opening fight | 32 | 39 | 6,004 | 17,840 |
| Knight turntable | 14 | 16 | 3,084 | 9,644 |
| Bonecrawler turntable | 9 | 9 | 2,032 | 4,820 |
| Crypt Guard turntable | 15 | 15 | 3,536 | 9,128 |
| Grave Hexer turntable | 9 | 11 | 2,160 | 5,152 |
| Flesh Hound turntable | 7 | 7 | 1,720 | 4,198 |

Godot visible 3D counters on Mesa llvmpipe. These are single-frame scene counts. The fixed simulation rate is independent of real-time performance. The richer geometry costs more vertices. Each skinned sleeve remains one surface. The two cutout textures have 512-pixel import limits and mipmaps. The fog uses one unlit quad. No new shadow maps or dynamic lights. First use of a single route may pause on slower devices while its texture loads.

Clean headless import, both smoke scripts headless and rendered, both previews and the non-threaded release Web export passed. The local build produced a 1.3 MiB PCK and 37 MiB WASM. The software display reported unsupported V-Sync. Browser execution, physical mobile frame time and thermal behavior remain unverified.

The detailed pass covers the Knight and the first four smaller enemies. Bone King shares the new skull, ribs, robes and cape. Broodmother keeps its previous silhouette with the shared shading improvements. The fixed-camera scenery uses 2.5D parallax. Mesh poses can intersect at close range. No gameplay, progression, loot or UI changes are required.
