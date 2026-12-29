# Art and sound

Most sprites and icons are generated placeholders. The world also uses finished environment tiles. **To replace one, paint over the PNG and save it in place.** No code changes.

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

Creatures are a single sheet each in `assets/sprites/creatures/`. Monsters have 15 columns: idle 0-3, move 4-9, attack 10-13 (0-1 wind up, 2 strike, 3 recover), hurt 14. The direwolf, bear and Goblin Chieftain use bigger frames (72 x 72 placeholders covering 4.5 meters, set by `frame` in `monsters.gd`). The blacksmith has 8: idle 0-3, hammering 4-7.

## Rules that keep it lined up

- Placeholder frames are 48 x 48. Any square size works (64, 96...) if the row and column counts stay the same. Layers can even be different sizes.
- Feet sit at (24, 41) in a 48 x 48 frame.
- A layer contains only its own pixels. Leave out whatever the body or an arm hides, because layers are simply painted on top of each other.
- Edges are hard. A pixel is either solid or clear.
- If you change the body's poses, the armor, weapon and tool layers have to follow the same poses. Repainting colors, shading and detail is safe on any single file. **Start with `body/`, then `worn/`.**
- Dyed versions are folders ending in `@dye_ember` and so on. Delete those you haven't repainted and the undyed art is used.

## Everything else

- `assets/tiles/`: seamless 32 x 32 textures covering 2 x 2 meters. 64 or 128 also work. The cut-out plants are listed in `World.PLANTS` plus harvestable `sage`.
- `assets/icons/`: 16 x 16, any square size works. Item icons are also what lies on the ground.
- `assets/audio/`: replace any `.wav`, or `music.ogg`. Regenerate with `tools/placeholder_audio/generate.py`.
- Trees, houses and rocks are built in `world/world.gd`. The sky is `world/sky.gdshader`. Menu colors and fonts are at the top of `ui/kit.gd`.

## Environment pass and graphics roadmap

[View the Hearthmere and tree studies](environment.png). These are software renders of the project meshes and textures with simplified light. The trees are staged together for comparison. Use the game to judge shadows, motion and camera clearance.

The first pass covers terrain, masonry, roofing, wood, leaf canopies, lake ripples and architectural detail. Keep roads quieter than pickups, use warm window light against cool stone and reserve the yellow-green oak crown for harvestable wood. Use 32 px for most two-meter tiles and 64 px for architectural patterns. Check the roof from both sides of the ridge. The window material is `lantern.png`. Decorative road stones use a separate seed so they never move gathering sites.

### Suggested order for the next passes

1. **Plants and gathering sites (implemented).** [Software preview](vegetation.png) with staged spacing, simplified lighting and no wind. Meadow flowers, forest undergrowth, desert plants and shoreline reeds use single upright cards. Sage remains interactive at every foliage setting. Check regrowth, digging and fishing after changes.
2. **Landmarks and atmosphere (implemented).** [Landmark studies](landmarks.jpg) show the watch light, quarry hoist, Leaning Stones, Mirror Lake crossing and Redfang Flats. These are offline renders of the static meshes and adapted sky and water shaders with simplified lighting. Foliage, actors and loot are omitted. Check fog at all three view distances and follow the paired lights to the island.
3. **Player.** Finish one class body in all eight directions, then fit worn pieces, default clothes, weapons, tools and dyes. Verify every pose before applying that treatment to other classes.
4. **Creatures and NPCs.** Start with the smith and slimes, then rats and coyotes. Keep attack windups readable against each habitat.
5. **Objects and effects.** Unify chests, waystones, item icons, ground loot, hits and spell effects. Check small icons at native scale.
6. **Interface.** Finish title, HUD, map, equipment and shop screens. Compare screenshots at each pixel scale and run the README playthrough after each pass.

## New in the goblin cave update

These are still placeholders: the eight sheets from `wolf` to `goblin_chieftain` (drawn by `tools/placeholder_art/foes.js`), the tiles `deepwood`, `cave`, `caverock`, `bone`, `hide` and `gold`, and the icons and worn sheets for their drops. The seven named weapons from the Chieftain's chest have their own folders in `sprites/player/weapon/`, named by item id. Any weapon can have one; without it the plain weapon type is drawn.
