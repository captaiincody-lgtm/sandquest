# Art and sound

Player sheets and environment textures are replaceable PNGs. **To replace one, paint over the PNG and save it in place.** No code changes.

Run `node tools/placeholder_art/generate.js --player` to rebuild only the player layers. The generator skips hand-edited files. Recheck any skipped layers when poses change.

Use `node tools/placeholder_art/generate.js --heroes` for bodies and default clothes alone. Edit `details.js` for facial features, hair motion and outfit accents. Both appearances use the same class stats, gear and animations. Saves without an appearance use the male design.

## How a character is drawn

The player is a stack of transparent layers, bottom first, all sharing the same frames:

`body` > `cape` (front views) > feet > legs > chest > neck > head > eyes > gloves > `cape` (back views) > off hand > weapon or tool

| Folder in `assets/sprites/player/` | What it is |
| --- | --- |
| `body/<class>` and `body/<class>_female` | Male and female bodies. Append `@dye_ember`, `@dye_frost` or `@dye_midnight` after the full name for dyes. |
| `clothes/<class>_<slot>` | Default hat, hood, robe or bandana. Hidden while armor is worn in that slot |
| `worn/<item id>` | Armor, capes, goggles, necklaces, shields and other off-hand items |
| `weapon/<type>` | Weapon only |
| `tool/tools.png` | Axe, pickaxe, fishing rod, sickle and shovel |

A folder can hold several kinds of sheet. **Rows** are facings, **columns** are frames.

| Sheet | Columns |
| --- | --- |
| `base.png` (32) | idle 0-7, run 8-17, roll 18-25, jump and landing 26-29, hurt 30-31 |
| `water.png` (40) | tread 0–7, crawl 8–15, dive 16–23, glide 24–31, rise 32–39 |
| `tools.png` (40) | chop 0-7, mine 8-15, fish 16-23, forage 24-31, dig 32-39 |
| `casting.png` (40) | Blaze Mage 0–13, Blitz Mage 14–25, Cleric 26–39. Rebuild with `node tools/placeholder_art/generate.js --casting`. |
| `blades.png` (40) | Thief specializations. Quick cut 0–7, return 8–15, spin 16–23, lunge 24–31 and shuriken cast 32–39. Rebuild with `node tools/placeholder_art/generate.js --blades`. |
| `archery.png` (40) | Bowman snap shot 0–7 and triple shot 8–15, Longbowman 16–23, Crossbowman shot 24–31 and stationary reload 32–39. Rebuild with `node tools/placeholder_art/generate.js --archery`. |
| `thrust.png` (24) | Spearman jab 0–7, high jab 8–15, heavy thrust 16–23. Rebuild with `node tools/placeholder_art/generate.js --thrust`. |
| `sweep.png` (10) | Spearman sweep, contact on frame 6. |
| `swing.png` (40) | Berserker cuts 0–9 and 10–19, cleave 20–29, heavy 30–39. Rebuild both sheets with `node tools/placeholder_art/generate.js --swing`. |
| `attack_<weapon>.png` (16) | attack 0-7, heavy 8-15 |

Run `node tools/placeholder_art/generate.js --water` to redraw swimming poses. The water rig tilts every layer around the chest. Both hands are free while swimming. After import, run `godot --headless --fixed-fps 60 -- --playtest --water` to exercise the oasis and check party poses.

Rows, top to bottom: toward camera, down-right, right, up-right, away, up-left, left, down-left.

Creatures use a single sheet each in `assets/sprites/creatures/`. Monster columns cover idle (0–7), move (8–17), attack (18–26) and hurt (27–28). The first four attack frames follow the actual windup, including boss moves. The next two show the strike and the last three show recovery. Brannoc uses idle (0–7) and hammering (8–19), with sparks on column 14.

Run `node tools/placeholder_art/generate.js --creatures` to rebuild these sheets. Edit `wildlife.js` for animals and slime, `characters.js` for Brannoc and `foes.js` for goblin poses. After Godot imports them, run `godot --headless res://tests/creature_motion.tscn` to check every frame. Run `node tools/placeholder_art/gait.test.js` to check paw direction and contact across the movement loop.

## Rules that keep it lined up

- Body, default clothing and northern drop cells are 96 × 96 with the foot anchor at (48, 82). Other gear and tool cells are 72 × 72 with the foot anchor at (36, 61.5). Creature cells are 88 × 88 for 3 meters or 120 × 120 for 4.5 meters (bear, direwolf and chieftain). Anchor feet at half width and 41/48 height. Use the same proportions for larger square cells.
- A layer contains only its own pixels. Leave out whatever the body or an arm hides, because layers are simply painted on top of each other.
- Edges are hard. A pixel is either solid or clear.
- If you change the body's poses, the armor, weapon and tool layers have to follow the same poses. Repainting colors, shading and detail is safe on any single file. **Start with `body/`, then `worn/`.**
- Dyed versions are folders ending in `@dye_ember` and so on. Delete those you haven't repainted and the undyed art is used.

## Player motion

Edit joint paths in `tools/placeholder_art/motion.js` and the rig, costumes and action keys in `characters.js`. Regenerate the complete stack after moving joints. The main weapon disappears during a roll, and long cloth folds inward. Running contacts land on local frames 0 and 5.

For attacks and repeated strikes, local frames 0–3 anticipate, 4 makes contact, and 5–7 recover. `Player.strike_frame` follows the combat hit time and gathering beat. Fishing uses a cast followed by a 5–6–7–6 waiting cycle. If the rod geometry changes, update the local tip offsets in `Player._draw_line`.

After import run `godot --headless res://tests/character_creation.tscn` for the ten appearance choices and save compatibility. Run `godot --headless res://tests/player_motion.tscn` to check the sheet layouts and every weapon's contact timing, then run the full playtest in the README.

## Everything else

- `assets/tiles/`: seamless 32 x 32 textures covering 2 x 2 meters. 64 or 128 also work. The cut-out plants are listed in `World.PLANTS` plus harvestable `sage`.
- `assets/icons/`: 32 × 32, with nearest-neighbor filtering. Item icons are also what lies on the ground.
- `assets/audio/`: replace any `.wav`, or `music.ogg`. Regenerate with `tools/placeholder_audio/generate.py`.
- Trees, houses and rocks are built in `world/world.gd`. The sky is `world/sky.gdshader`. Menu colors and fonts are at the top of `ui/kit.gd`.

## Environment pass and graphics roadmap

[View the Hearthmere and tree studies](environment.png). These are software renders of the project meshes and textures with simplified light. The trees are staged together for comparison. Use the game to judge shadows, motion and camera clearance.

The first pass covers terrain, masonry, roofing, wood, leaf canopies, lake ripples and architectural detail. Keep roads quieter than pickups, use warm window light against cool stone and reserve the yellow-green oak crown for harvestable wood. Use 32 px for most two-meter tiles and 64 px for architectural patterns. Check the roof from both sides of the ridge. The window material is `lantern.png`. Decorative road stones use a separate seed so they never move gathering sites.

### Suggested order for the next passes

1. **Plants and gathering sites (implemented).** [Software preview](vegetation.png) with staged spacing, simplified lighting and no wind. Meadow flowers, forest undergrowth, desert plants and shoreline reeds use single upright cards. Sage remains interactive at every foliage setting. Check regrowth, digging and fishing after changes.
2. **Landmarks and atmosphere (implemented).** [Landmark studies](landmarks.jpg) show the watch light, quarry hoist, Leaning Stones, Mirror Lake crossing and Redfang Flats. These are offline renders of the static meshes and adapted sky and water shaders with simplified lighting. Foliage, actors and loot are omitted. Check fog at all three view distances and follow the paired lights to the island.
3. **Player (implemented).** Two appearances per class, five classes, seven weapons, worn gear, dyes and gathering tools share the expanded motion sheets.
4. **Creatures and NPCs (implemented).** Brannoc, six wildlife species and the five Grubtooth goblins share the eight facing directions. Keep attack windups readable against each habitat.
5. **Objects and effects (implemented).** Use `node tools/placeholder_art/generate.js --icons` for the icon set. Chests and waystones use batched meshes. Projectiles share geometry by type. Keep the boss warning at its full damage radius. Run `godot --headless res://tests/treasure.tscn` after import to check icons, shots, awakening, chest resets and effect cleanup.
6. **Interface (implemented).** The title, HUD, minimap, equipment, inventory and smith use the indigo and brass palette in `ui/kit.gd`. Keep the 12-pixel corners of `Kit.frame` fixed. Run `godot --headless res://tests/interface.tscn` and the character creation test at 1280 × 720. Use `--screenshots` with a graphical display for final artwork checks.

## New in the goblin cave update

The Warren pass covers the 64 × 64 deepwood, cave floor and basalt wall tiles and the 32 × 32 bone, hide and gold materials. Run `node tools/placeholder_art/generate.js --cave` for those six alone.

Run `node tools/placeholder_art/generate.js --warren` to include the 14 northern armor and accessory sets, seven named weapons from the Chieftain’s chest and the matching offhand shiv. Edit the joint-relative details in `tools/placeholder_art/warren.js`. Named weapons live under `sprites/player/weapon/<item_id>/`. Missing weapon overrides fall back to the plain weapon type.

## New in the Sunscar update

All of this is placeholder art waiting for a proper pass. Run `node tools/placeholder_art/generate.js --desert` to rebuild the new sprites and gear. Like every other mode, it leaves hand-painted files alone.

- **Monsters** (`desert.js`): cactoid, vulture, sand_worm, golden_beetle, sphinx, four Sand Goblins and their chieftain. Cells are 88, 120, 152 (chieftain), 176 (worm) or 188 (Sphinx) pixels. If you change a cell size, change `frame` in `monsters.gd` in proportion.
- `cactoid` idle frame 0 is its disguise. It should match the harmless cactus in `Desert.cactus_mesh()`. Idle frames 1 to 7 have the face showing.
- `sand_worm` movement and attack frames 0 to 3 show only disturbed sand, because it is underground then.
- `sandgoblin_chieftain` has 8 extra columns at the end for drinking his potion (29 to 36). He is drawn at double size afterwards.
- **Zahra** (`sandsmith` in `characters.js`) uses Brannoc's columns.
- **Gear** (`sunscar.js`): the Sunsteel set, desert drops and the seven Warlord weapons.
- **Tiles**: dune, paving, sandstone, tombfloor, tombwall, adobe, awning, awning2, palmleaf, cactus, turquoise, sunsteel, and the sunbloom plant.
- **Sounds**: `wind.wav` loops during storms, `portal.wav` plays on crossing.
- **Missing: swimming.** Player sheets have no swim frames, so swimming borrows the jump frames. See the `swimming` line in `Player._animate`.

## New in the movement update

Placeholder art waiting for a proper pass:

- **Icons:** `leap`, `cartwheel`, `flash_step`, `blink`, `recoil`, `fiber`, `herb_wrap`.
- **Tall grass:** `tiles/tallgrass.png` and `tiles/drygrass.png` (the Sunscar), 24 x 24 cut-outs drawn 1.3 m tall. Keep them taller and brighter than `tuft`, so players can tell which grass they can cut.
- **Recoil's cannon** is built in `actors/utility.gd`.
- **Skill previews** for movement skills are in `_travel` in `ui/skill_study.gd`.
- **Missing: movement frames.** The cartwheel spins a jump frame, and Leap's crouch is the landing frame. See `Player._animate`.
- **Sounds:** `growl.wav` plays when a beast starts to sprint.

When you add a building or prop to a `Shapes.Batch`, pass the batch to `World.harden` and it becomes solid. Set `trim = true` on the batch while adding shutters, beams and other decoration nobody should catch on.

## New in the summit update

Placeholder art waiting for a proper pass:

- **Icons:** `elm_log`, `maple_log`, `pine_log`, `grilled_trout`, `trout_skewers`, `maple_trout`, `anglers_stew`, `roast_carp`, `kings_feast`, `cooking`.
- **Cooking page scene:** `ui/cookfire.gd`. Alchemy still uses `ui/cauldron.gd`.
- **First person hands** are the item icons, drawn large by `_hands` in `ui/hud.gd`. Icons that point up and to the right look correct in either hand.
- **Pirate:** the pistol is drawn in the same hand as before, though it now sits in the off hand. A left-handed sheet would fix that.
- **Monster skills** reuse each monster's attack frames. Leaps, dives and rolls would benefit from frames of their own.
- **Pyramid:** furniture and the open summit are in `world/tomb.gd`, and the goblins' in `world/warren.gd`.
- **Sounds:** `creak.wav` as a tree tips and `timber.wav` as it lands.

## New in the party update
Nothing here blocks play. These use plain shapes or borrowed art for now:
- A "Party" tab icon (it borrows the traveler's cape).
- The card backs for open spots, which are darkened heroes.
- A friend marker for the minimap and map, now a colored dot.
- A downed pose. Friends who fall show the first hurt frame, darkened.

## New in the trades and treasure update
Everything below works now with placeholder or borrowed art.
- **Crawling** uses the underwater `glide` frames, drawn lower. A real prone crawl (8 facings, 8 frames, with a still frame) would go in the `water` sheet or one of its own.
- **Second weapons**: `training_greatsword`, `hunting_crossbow`, `throwing_knives` and their boss versions have generated sprites (`tools/placeholder_art/spares.js`). Base classes use the sword, bow and dagger sheets. Berserkers have dedicated two-handed poses for all four greatswords.
- **Alpha Wolf**: the direwolf sheet recolored by `tools/placeholder_art/alpha.py`.
- **Superior monsters** are recolored in the shader. No art needed, unless some look wrong.
- **Dyed armor and weapons** are recolored in `actors/dye.gdshaderinc`. A class's own clothes still use the `@dye_*` sheets.
- **Merchants and alchemists** are player sprites in dyed clothes behind a stall built from boxes.
- **New trees, ores, plants and dig flags** are tints of existing models and pictures. Fishing spots only differ by the color of the fish.
- **Icons**: about 80 generated ones for ores, logs, herbs, fish, meals, potions, gems, purses and elixirs. All fish share one shape.
- **Anchor**: a model built in `actors/fx.gd`.
- **Class clips** on the New Game screen are filmed from the game. After art changes, run `tools/clips.sh path/to/godot`.

## New in the gems update
Everything works now with placeholder art.
- **Icons**: ten raw gems and ten `cut_*` ones, generated. A cut gem's picture doesn't change with its quality, so Poor and Planetary look alike.
- **Synergies**: twelve shapes built from plain meshes and cubes in `actors/weave.gd`, colored by the gems. They are crescents, puddles, rings, orbs, beams, spikes and bolts.
- **Elemental hits** are small colored bursts. Weapons don't glow yet when they hold gems.
- **Ailments** are colored squares under a monster's health bar, and small name plates under yours. Icons for the ten elements would help in both places. The menus borrow the cut gems.
- **Elemental monster attacks** reuse the ordinary shots and rings, with colored trails.

## New in the tier 2 classes update
Everything works now with placeholder art. The fifteen classes are in `data/jobs.gd`.
- **Outfits**: a tier 2 class still wears its first class's clothes. New bodies would go in `body/<job>` and need a line in `Doll.layers`.
- **Attack poses** are borrowed, because every body and every piece of gear needs a sheet per pose. Spearmen and Berserkers have matching two-handed body, weapon and gear layers for normal attacks. The scepter uses the staff's, the advanced Thief uses dedicated blade poses, and the bomb barrel uses the fists'.
- **Weapons**: 15 generated ones (`tools/placeholder_art/spares.js`). `weapon/other_pistol` is the Gunslinger's second gun, whichever pistol it really is.
- **Icons**: 75 skills and 15 weapons, generated.
- **Skill diagrams** on the Skills page: the new skills share four simple ones (line, spot, circle, self).
- **The hawk** is a few boxes in `actors/hawk.gd`. **Clouds, kegs, mines and bombs** are plain shapes in `actors/weave.gd` and `actors/shot.gd`.
- **Clips**: all fifteen are filmed by `tools/clips.sh`. Give it names to film just some: `tools/clips.sh path/to/godot "knight ninja"`.

## New in the dungeons and stickers update
Everything works now with placeholder art.
- **Stickers**: 31 in `assets/stickers/`, 64 × 64 with a white die-cut border, made by `python3 tools/placeholder_art/stickers.py`. Creature ones are cut from the creature sheets. Paint over any of them and keep the size: clear pixels are cut away.
- **Material Boxes**: `warren_box` and `tomb_box` icons from the same script. The 3D crates, their lids and latches are built in `ui/box_opening.gd`.
- **Backpack**: soft boxes in flat colors, in `ui/backpack.gd`. Stickers are cut from whatever `_soft` and `_roll` make, so a new shape made with those works at once. Straps and buckles sit on top and take no stickers. A cloth texture would help a lot.
- **Sticker effects**: pictures a few pixels wide, written out as text in `actors/flair.gd` (`ART`). They have one frame each.
- **Dungeon gadgets**: gates, levers, kegs, idols, lifts, fires, bridges and cracked walls are simple shapes in `things/gadget.gd`, and spikes, flame jets and boulders in `things/traps.gd`. The four signs on the plates and the wall are 9 × 9 pixels, in `SIGNS`. The jets' flames don't move much.
- **Dungeon doors**: `things/dungeon_door.gd`.
- **Dazed and shielded monsters** only flash. Stars, or a shell of light, would read better. Named captains look like Superior monsters.
- **Sounds** are all borrowed: gates creak, horns growl, paper tears with the plant-picking sound. A horn, a tearing sound, fire and a rolling boulder are the most wanted.

## New in the dungeon portals update
Everything here is a stand-in, and all of it can be painted over or replaced file by file. `python3 tools/placeholder_art/outfits.py` draws the icons and foil stickers.
- **Armor sets**: twelve new sets of five (`data/outfits.gd`). Worn, they borrow the leather, iron and sunsteel sheets in a new color. Add `assets/sprites/player/worn/<set>_<slot>/`, such as `ironjaw_head`, and the game uses that instead. The six dungeon sets deserve shapes of their own most: Ironjaw, Cutpurse (`sneakthief`), Hexweaver, Sun Guard, Dune Stalker and High Priest.
- **Tomb weapons for tier 2 classes**: `pharaohs_lance`, `ray_of_noon`, `asps_kiss`, `jackals_hush`, `crook_of_kings`, `canopic_keg`. Same idea, in `assets/sprites/player/weapon/<id>/`.
- **Companions**: Nibs is the Goblin Warrior at half size and Riddlet is the Sphinx at a quarter. Point "sheet" in `data/items.gd` at a new creature sheet to give them their own.
- **Foil stickers**: six in `assets/stickers/` with a rainbow edge. Their wings, sun disc and light pillars are triangles drawn in `actors/flair.gd`.
- **Dungeon portals**: `things/dungeon_door.gd` and `things/dungeon_portal.gdshader`. Each dungeon's three colors are `INK` in its file.
- **The mine and the pyramid course**: `world/mine.gd`, `world/climb.gd` and `things/climbing.gd`, all simple shapes.
- **Hi-five and hug** borrow three frames of the swimmers' `rise` pose, because everyone's hands are empty in it. They need a pose of their own.
- **Sounds wanted**: portal hum, page opening, chest fanfare, a stone slab crumbling, a blade going by, a hi-five clap, companion chirps, trade complete.
- **Monster rares by type**: twenty pieces, such as `bearhide_cuirass`, now have two more types each (`bearhide_cuirass_light`, `bearhide_cuirass_medium`). They wear the original's art leaning toward linen, hide or steel. A folder named for the variant in `worn/` replaces that.

## New in the party of eight update

- **Cinder Drake**: `assets/sprites/creatures/cinder_drake.png`, 176 px cells, generated by `tools/placeholder_art/drake.js`. It has the usual columns. Attack frames 0 to 3 rear back and breathe in, and 4 and 5 throw the head forward. Every move shares them, so its breath, embers, wing buffet, slam and pounce could each use poses of their own. The fire is particles, in `Mob._exhale`.
- **Cinderfall Hollow**: burnt trunks, glassy rock and a rib cage, all simple shapes in `World._scorch`.
- **Drake drops**: `drake_scale`, `emberheart_ring` and `drakewing_mantle` icons. The mantle wears the Buzzard King's Cloak with the ember dye.
- **Party skill icons**: `hold_the_line`, `pathfinder`, `light_fingers`, `ley_line` and `sea_shanty`, from `tools/placeholder_art/party_skills.py`.
- **Blocking** borrows the Knight's `brace` pose, and always shows the wooden shield.
- **Steps out of pits**: `Climbing.Steps`, rough rock in the Warren and sandstone in the pyramid.
- **Material Boxes** now open by lifting the lid. The light inside is four flat squares.

## New in the homestead update

Everything here is placeholder, and the scripts that made it are in `tools/placeholder_art/`.

- **What gets up**: `ore_golem`, `treant`, `tidecrab`, `bloomkin` and `mimic`, 112 px cells, from `risen.js`. After the usual 29 columns come two of `spent`, slumped over and waiting to be worked on. Each is used for every node of its skill: anything painted in the key color (`#ff28ff` and its shades) turns the color of the wood, ore, fish or plant in the game. Keep that color for the crystals, leaves, shell, petals and bands.
- **Scorchmaw**: `scorchmaw.png`, 176 px cells, same script and same frame rules as the Sand Worm. Frames 6 and 7 of the attack sway in the open, and it spits fire from those.
- **Grubtooth the Deathless and the Sunken King**: `deathless_chieftain.png` and `sunken_king.png`, made by `risen.py` from the chieftains' sheets, recolored with fire along their top edges. Run it again after repainting either chieftain. They share the chieftains' effects (`as` in `data/monsters.gd`) and borrow the Alpha Wolf's for the cone, lane, ring and falling lights, so effects of their own would suit them.
- **The house**: built from simple shapes in `things/home.gd`. Boards and shingles are the gray tiles `boards.png` and `shingle.png`, tinted per wood by `House.WOODS`. Furniture is in `Home.piece`.
- **Nametags**: drawn with plain shapes in `Nametag.paint`, one `trim` each. Their stickers, the encore stickers and all new icons come from `homestead.py`.
- **Capes**: the Deathless and Eclipse Mantles wear the Buzzard King's Cloak with the frost and midnight dyes.

## New in the Jadewood update

Everything here is placeholder art waiting for a proper pass. Rebuild it with these, then import twice:

- `python3 tools/placeholder_art/jadewood_tiles.py`: 21 tiles and the seven plants.
- `node tools/placeholder_art/jadewood.js [id…]`: 17 creature sheets. Cell size and pixels per meter are in the table at the bottom of the file. If you change a cell, set `frame` in `data/monsters.gd` to cell divided by density. `creature_motion.tscn` fails if a pose touches the edge of its cell.
- `python3 tools/placeholder_art/jadewood_icons.py`: icons, the smith Mei Lin, the Jianmu box and 17 stickers.

What to know before painting over it:

- **Xiangliu** is two sheets. `xiangliu` is the coiled body and `xiangliu_head` is one head, used nine times. The necks are a string of beads in `world/jianmu.gd` with the `serpent` tile on them, so a new skin for that tile changes all nine. Heads face eight ways like any creature. Bites need an open mouth in the attack row.
- **The sky** is a shader (`canopy()` in `world/sky.gdshader`), and below it hang two sheets of leaves, `canopy` and `canopy_high`, with see-through holes. Both tiles need to repeat.
- **The great trees** are three meshes from `Jade.giant_mesh`. Their bark is `giantbark`.
- **Armor** is recolored: Jadesilk, Mistwalker, Red Lamellar, Ninescale, Serpent Stalker and Immortal's use existing sheets with hues 19 to 27 in `actors/dye.gdshaderinc`. Give one a folder of its own in `assets/sprites/player/worn/` and point `look` at it.
- **Attack effects** are geometry in `actors/jade_art.gd`. Keep `mark`, `lane`, `cone` and `ring` at the size they're given, because that's the ground that hurts.

## New in the Devotion update

Placeholder again, made by `python3 tools/placeholder_art/devotion_icons.py`:

- **Bones**: 11 icons, one per kind, from `gel_bones` to `sacred_bones`.
- **Blessings**: `bless_<id>`, 25 of them. Each is a gold halo on a color for its group (red for battle, blue for body, green for work, gold for fortune) with an existing icon shrunk into the middle. Pictures of their own would help, above all for the six that borrow potion bottles.
- **offering**: the emblem of the skill itself, also used on the HUD.
- **The well**: each town has one Worship Well, for offerings and the gods. All of it is built in `things/worship_well.gd`.

## Worship Wells and the Ladder Tree

Placeholder, made by `python3 tools/placeholder_art/worship.py`:

- `assets/icons/god_<id>.png`, 32 x 32: a symbol for each of the eight gods. It's also in the middle of their banners. `worship.png` is the well itself.
- `assets/worship/<id>_<1 to 5>.png`, 40 x 80: each god's banner at tiers 5, 10, 15, 20 and 25, from plain cloth to gold edges and rays. Transparent outside the cloth. Redraw them freely at the same size.
- `assets/icons/canopy_rest.png`: what resting at the camp gives you.

From `jadewood_icons.py` and `jadewood_tiles.py`: the level 30 finds (`heavenwood_log`, `dragonvein_ore`, `moon_koi`, `eclipse_koi`, `immortal_peach`), what's made from them, and `assets/tiles/peach.png`, 24 x 24, the plant you pick peaches from.

Sounds from `tools/placeholder_audio/generate.py`: `clink.wav`, one coin landing, and `pour.wav`, a purse being emptied.

## Monster colors and the Wild Garden

Nothing new to draw here. Other colors of a monster are its own sheet, recolored by `actors/doll.gdshader` from the settings in `SHADES` (`data/monsters.gd`), so new art for a monster gets its colors too. Ones with a `key` only change one hue, such as a goblin's skin or cloak: if you repaint that part in another hue, change `key` to match. Superior monsters are washed in gold.

The Wild Garden's fence, arch and hives are built in `world/world.gd` (`_garden`), and the light around plants in `things/gather_node.gd` (`_glimmer`). The pyramid's glowing plates are `Sunplate` in `things/climbing.gd`.

## Skills to level 50

Placeholder, made by `python3 tools/placeholder_art/mastery.py`. All 32 x 32 in `assets/icons/`:

- **Last passives**, one a class: `sword_shield`, `aerial_dive`, `sacrifice`, `double_trouble`, `aerial_archer`, `tipped_arrows`, `relentless`, `agile`, `silencer`, `hot_headed`, `charged`, `holy_wrath`, `street_fighter`, `tipped_bullets`, `demolitionist`.
- **Masteries**: `<skill>_mastery`, 15 of them. Each is the old icon shrunk into a gold frame with a star. They'd all be better as pictures of their own.
- **What Z changes**, shown small beside the middle of the screen: `tip_<element>`, `bullet_<element>`, `bomb_cluster`, `bomb_napalm` and `bomb_bugs`.
- **Wards**: `bless_<element>_ward`, a shield with that element's gem.

Most masteries reuse the effects of the skill they grew from, larger or more often: Bulwark Quake, Ten Thousand Thrusts, Carnage, Hawk Havoc, Rain of Death, Tsunami and Radiance would all gain from effects of their own. The combos in the air use the ground poses (`jab`, `jab_high`, `reap`, `plunge` and the bow's `snap_shot`). Backstab borrows Assassinate's cut. The skull on Kegapalypse is `_skull` in `actors/pirate_art.gd`, and the bug of a Bug Bomb is a few boxes and balls in `actors/weave.gd`.

The Alt key on the HUD is `_hotbars` in `ui/hud.gd`, and the icon beside the crosshair is `_tip`.
