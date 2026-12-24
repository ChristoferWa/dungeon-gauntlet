# Sources and redistribution

| Files | Source and author | Terms |
|---|---|---|
| Five scores, five *_air loops, five *_cue stings and siege.ogg | Original algorithmic compositions and synthesis produced by OpenAI Codex for Dungeon Gauntlet. Source in ui/cartoon/worlds/review/compose.py. Oscillators and seeded filtered noise only. | Generated project asset under OpenAI output terms. The project owner can copy, edit and distribute it commercially, including in Web builds. No separate sample license applies. |
| ui/cartoon/art/worlds/depths.webp | Original five-panel illustration generated with OpenAI image generation for this project and encoded as WebP. | Same generated project asset terms. |
| Review captures and reel | Godot renders of this repository, with the original sounds above | Retain the underlying project's terms for existing UI, fonts, actors and equipment. No change to the project license. |

[OpenAI output terms](https://openai.com/policies/terms-of-use/). No external samples, commercial game recordings, asset purchases or third-party music were used. Lilita One remains under the [SIL Open Font License](../../ui/cartoon/art/OFL.txt).

To regenerate audio, run the composer in an empty directory with Python 3, NumPy, SciPy and FFmpeg with libvorbis installed. It writes all 16 Ogg files to the working directory. Looping is set by the committed Godot import sidecars. The synthesis wraps note tails and echoes into the beginning of each cycle.
