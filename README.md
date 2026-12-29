# Sandquest

A sandbox action RPG built around exploration. 2D pixel-art characters with 8 facings, in a 3D world wearing pixel-art textures. No story, on purpose.

## Run it

```
npm install
npm run dev      # play while you edit
npm run build    # writes dist/index.html, one file you can open or host anywhere
```

## Controls

| Key | Action |
| --- | --- |
| W A S D | Move |
| Z / X | Attack / heavy attack (left and right click also work once the mouse is captured) |
| C | Dodge roll |
| Space | Jump |
| 1 to 6 | Skills |
| F | Interact, gather |
| R / T | Healing item / tonic |
| Q E, arrows, mouse | Camera |
| Tab | Menu |

## Where things live

| Want to change | Go to |
| --- | --- |
| Classes, weapons, skill numbers | `src/data/classes.js` (what an active skill does: `src/systems/skills.js`) |
| Items, prices, upgrade costs | `src/data/items.js` |
| Monsters, drops, mastery ranks | `src/data/monsters.js` |
| Life skills, brewing | `src/data/life.js` |
| Regions, spawns, chests, waystones, paths | `src/world/map.js` |
| Buildings and props | `src/world/build.js` |
| Bag size, EXP curve, stat math | `src/systems/character.js` |
| Menus and shop | `src/ui/menu.js`, `src/ui/ui.css` |
| Art | `docs/ART.md` |

**Add a monster:** an entry in `monsters.js`, a look in `src/art/characters.js`, and a line in `SPAWNS` in `map.js`. The bestiary picks it up by itself.

**Add an item:** one line in `items.js`. Icons are drawn from a shape name and two colors until you supply a PNG.

## Console toys

`SQ` is available in the browser console: `SQ.give('slime_king_crown')`, `SQ.exp(500)`, `SQ.coins(10000)`, `SQ.warp(0, 50)`, `SQ.heal()`, `SQ.drop('prismatic_core')`.

Saves are kept in the browser's local storage, and autosave runs every 20 seconds.
