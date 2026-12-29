# Replacing the placeholder art

Every image in the game is a generated placeholder. To replace one, copy its PNG from `art/templates/` to the **same path** in `art/custom/` and paint over it:

```
art/templates/sprites/slime.png   ->   art/custom/sprites/slime.png
```

No code changes are needed. Files that aren't in `art/custom/` keep their placeholder. Open the dev server at `/?art` to see everything currently in use.

## Sprites (`sprites/`)

Transparent PNG grid. Each **row** is a facing, each **column** is an animation frame.

Rows, top to bottom: toward camera, down-right, right, up-right, away, up-left, left, down-left.

| Sheets | Columns |
| --- | --- |
| Player (`fighter_sword`, `ranger_bow`, `thief_daggers`, `magician_staff`, `magician_wand`, `pirate_gloves`, `pirate_pistol`), 24 columns | idle 0-3, run 4-9, attack 10-13, heavy 14-17, roll 18-21, jump 22, hurt 23 |
| Monsters (`slime`, `giant_rat`, `coyote`), 15 columns | idle 0-3, move 4-9, attack 10-13 (0-1 wind up, 2 strike, 3 recover), hurt 14 |
| `blacksmith`, 8 columns | idle 0-3, hammering 4-7 |

- Placeholder frames are 48 x 48. Any square frame size works (64, 96, ...) as long as the column and row counts stay the same.
- The feet sit at (24, 41) in a 48 x 48 frame. Keep that same relative spot or characters will float or sink.
- One world unit is 16 placeholder pixels. A person is about 30 pixels tall.
- Weapons are painted into the player sheets. Worn armor does not show on the sprite yet.
- Dyes recolor generated sprites only. For a custom sheet, add a dyed version named like `fighter_sword@dye_ember.png`, otherwise the normal sheet is used.

## Surfaces (`tiles/`)

Seamless 32 x 32 textures covering 2 x 2 world units. Larger powers of two (64, 128) work. `tuft`, `flower`, `dry` and `sage` are cut-out plants with transparency, not tiles.

## Icons (`icons/`)

16 x 16, named by item, skill or life-skill id. Any square size works. Item icons are also what you see lying on the ground.

## Not image files yet

3D shapes (trees, houses, rocks) are in `src/world/build.js`. The sky is `sky()` in the same file. Menu colors are the variables at the top of `src/ui/ui.css`. Sound and music are synthesized in `src/core/audio.js`.
