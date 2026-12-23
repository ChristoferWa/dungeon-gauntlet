# Armored King studies

Run from the repository root with Godot 4.5.1.

```sh
godot --resolution 480x800 --script characters/king/preview.gd
godot --headless --script characters/king/preview.gd -- --check
```

Use Armor to switch between the three complete skinned models. Motion cycles through the five included clips and Turn rotates by 45 degrees. The headless check loads each GLB, checks its 32-bone skeleton and advances each clip.

| Model | Geometry | Review capture |
| --- | --- | --- |
| Dawnbringer | Winged helm and gold trim | [Dawn](review/Dawn.png) |
| Ashlord | Horned visor and layered shoulder plates | [Ash](review/Ash.png) |
| Thornwarden | Hood and asymmetric armor | [Thorn](review/Thorn.png) |

These are separate prototypes with embedded textures. The preview loads raw files using GLTFDocument. The .gdignore keeps this directory out of the game's resource import and Web export. The game still uses its existing hero. The review captures include separately mounted weapons. The interactive preview shows the armor alone.

Before production integration, check mesh intersections during combat, reconcile skeletons and verify source provenance. The source Blender file referenced a third-party plume texture. The plume and that image are excluded from all three models. See [credits and changes](CREDITS.txt).
