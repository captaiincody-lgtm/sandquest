# Sandquest

A sandbox action RPG about exploring, made in Godot. Pixel-art characters with 8 facings, in a 3D world wearing pixel-art textures. No story, on purpose.

## Run it

Open the folder in Godot (tested on 4.5.1 and 4.7.1) and press F5. The first open takes a moment while Godot imports the images.

The earlier browser version is on the `web-prototype` branch.

## Controls

| Key | Action |
| --- | --- |
| W A S D | Move |
| Mouse, Q E, arrows | Camera |
| Z / X (or left / right click) | Attack / heavy attack |
| C | Dodge roll |
| Space | Jump |
| 1 to 6 | Skills |
| F | Interact, gather, dig |
| R / T | Healing item / tonic |
| Tab | Menu |

Rebind them in Project Settings, Input Map.

## Where things live

| Want to change | Go to |
| --- | --- |
| Classes, weapons, skill numbers | `data/classes.gd` (what an active skill does: `actors/skills.gd`) |
| Items, prices, upgrade costs | `data/items.gd` |
| Monsters, drops, mastery ranks | `data/monsters.gd` |
| Life skills, brewing, buried treasure | `data/life.gd` |
| Regions, spawns, chests, waystones, roads, land shape | `world/world_map.gd` |
| Buildings, props, light, fog | `world/world.gd` |
| Stats, bag size, EXP curve | `autoload/hero.gd` |
| Saves | `autoload/game.gd` (`user://saves.dat`) |
| Menus, HUD, colors | `ui/menu.gd`, `ui/hud.gd`, `ui/kit.gd` |
| Art and sound | `docs/ART.md` |

**Add a monster:** an entry in `monsters.gd`, a sheet in `assets/sprites/creatures/`, and a line in `SPAWNS` in `world_map.gd`. The bestiary picks it up by itself.

**Add an item:** one entry in `items.gd` and an icon in `assets/icons/`. If it's gear, a folder in `assets/sprites/player/worn/` makes it show on the character.

**Add a skill:** an entry in `Classes.SKILLS`, its id in the class's `skills` list, and for active skills a function of the same name in `actors/skills.gd`.

## Check that nothing broke

```
godot --headless --fixed-fps 60 -- --playtest     plays the game by itself and reports problems (about 90 seconds)
godot -- --screenshots                            saves pictures of every screen to the user data folder
```

The playtest walks every road, climbs to the chests, uses every weapon and skill, fights, gathers, digs, shops, saves and loads.
