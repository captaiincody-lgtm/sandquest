# Art and sound

Everything in `assets/` is a generated placeholder. **To replace one, paint over the PNG and save it in place.** No code changes.

You can also ask for all placeholders again with `node tools/placeholder_art/generate.js`. It never overwrites a file you've changed.

## How a character is drawn

The player is a stack of transparent layers, bottom first, all sharing the same frames:

`body` > `cape` (front views) > feet > legs > chest > neck > head > eyes > gloves > `cape` (back views) > off hand > weapon or tool

| Folder in `assets/sprites/player/` | What it is |
| --- | --- |
| `body/<class>` | The bare character: skin, hair, default clothes |
| `clothes/<class>_<slot>` | Default hat, hood, robe or bandana. Hidden while armor is worn in that slot |
| `worn/<item id>` | Armor, capes, goggles, necklaces, shields and other off-hand items |
| `weapon/<type>` | Weapon only |
| `tool/tools.png` | Axe, pickaxe, fishing rod, sickle and shovel |

A folder holds up to three kinds of sheet. **Rows** are facings, **columns** are frames.

| Sheet | Columns |
| --- | --- |
| `base.png` (16) | idle 0-3, run 4-9, roll 10-13, jump 14, hurt 15 |
| `tools.png` (20) | chop 0-3, mine 4-7, fish 8-11, forage 12-15, dig 16-19 |
| `attack_<weapon>.png` (8) | attack 0-3, heavy 4-7 |

Rows, top to bottom: toward camera, down-right, right, up-right, away, up-left, left, down-left.

Creatures are a single sheet each in `assets/sprites/creatures/`. Monsters have 15 columns: idle 0-3, move 4-9, attack 10-13 (0-1 wind up, 2 strike, 3 recover), hurt 14. The blacksmith has 8: idle 0-3, hammering 4-7.

## Rules that keep it lined up

- Placeholder frames are 48 x 48. Any square size works (64, 96...) if the row and column counts stay the same. Layers can even be different sizes.
- Feet sit at (24, 41) in a 48 x 48 frame.
- A layer contains only its own pixels. Leave out whatever the body or an arm hides, because layers are simply painted on top of each other.
- Edges are hard. A pixel is either solid or clear.
- If you change the body's poses, the armor, weapon and tool layers have to follow the same poses. Repainting colors, shading and detail is safe on any single file. **Start with `body/`, then `worn/`.**
- Dyed versions are folders ending in `@dye_ember` and so on. Delete those you haven't repainted and the undyed art is used.

## Everything else

- `assets/tiles/`: seamless 32 x 32 textures covering 2 x 2 meters. 64 or 128 also work. `tuft`, `flower`, `dry` and `sage` are cut-out plants.
- `assets/icons/`: 16 x 16, any square size works. Item icons are also what lies on the ground.
- `assets/audio/`: replace any `.wav`, or `music.ogg`. Regenerate with `tools/placeholder_audio/generate.py`.
- Trees, houses and rocks are built in `world/world.gd`. The sky is `world/sky.gdshader`. Menu colors and fonts are at the top of `ui/kit.gd`.
