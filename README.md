# Sandquest

A sandbox action RPG about exploring, made in Godot. Pixel-art characters with 8 facings, in a 3D world wearing pixel-art textures. No story, on purpose.

## Run it

Open the folder in Godot (tested on 4.5.1 and 4.7.1) and press F5. The first open takes a moment while Godot imports the images.

The earlier browser version is on the `web-prototype` branch.

## Controls

| Key | Action |
| --- | --- |
| W A S D | Move |
| Mouse, Q E, arrows | Look and aim. Attacks go where you look |
| Left / right click | Attack / heavy attack. A fighter with a shield blocks instead |
| Wheel | Zoom. All the way in is first person |
| Left Ctrl | Dodge roll |
| C | Crawl, to sneak. Dive while swimming |
| X | Swap weapons |
| Z | Change arrow tips, bullets or bombs, for the classes that have them |
| J | Class Advancement Quest, from level 20 |
| B | Your blessings |
| Shift | Sprint |
| Space | Jump. Swim up. Your class's movement skill, once learned |
| 1 to 6 | Skills |
| Alt | The other row of six skills |
| F | Interact, gather, dig |
| R / T | Healing item / tonic |
| Tab | Menu |
| M | Map of where you are, dungeons included |

Rebind them in Project Settings, Input Map.

Open **Settings** on the title screen or through **Tab** while playing. The lake scene illustrates pixel size, view distance, foliage and shadows. Sprint and Crawl can each be held or toggled. Changes save automatically. Choose **Controls** to see the default keys.

**Movement skills** cost one point each. They cover about the same ground over a few seconds.

| Class | Skill | How |
| --- | --- | --- |
| Fighter | Leap | On the ground, hold Space briefly and let go |
| Ranger | Cartwheel | Space again in the air. 20% faster for 3 seconds |
| Thief | Flash Step | Space again in the air |
| Magician | Blink | Its number key, or Space in the air. Goes up if you're in the air and holding no direction |
| Pirate | Recoil | Space again in the air. Ends in a long roll if you're moving, and a plain landing if you're not |

**Aiming** snaps to an enemy near the middle of your view. Gold brackets show who you'd hit.

**Blocking.** A fighter with a shield on has no heavy attack. Hold right click to raise the shield instead: every hit does half damage, and 12% of them do none. You move slowly and face where you look.

**The pirate** punches with light attacks and fires the off-hand pistol with heavy ones. A thief's two daggers both add to every hit. The forge shows your total attack before and after an upgrade.

**Every tree** can be chopped: oak from level 1, elm 3, redmaple 6 and duskpine 9, then ironpalm 10, sun acacia 13, bloodwood 16 and petrified trees 19 in the desert, then spirit bamboo 22, camphor 25 and spiritwood 28 in the Jadewood. Raw fish has to be cooked, on **Tab → Life → Cooking**, with a log for the fire.

**Life skills** all follow that ladder: something new at levels 1, 3, 6 and 9 in the Hearthlands, at 10, 13, 16 and 19 in the Sunscar, and at 22, 25 and 28 in the Jadewood. **Tab → Life** lists where everything is.

Each level helps: you work faster, get two or three at once more often, and find **Superior** and **Perfect** logs, ore and plants, which sell for more or work down into 3 and 10 ordinary ones. Nodes you've outgrown gain the most. A node in a golden ring is Superior and gives triple.

**Some things get up.** About 1 in 70 nodes turns into a monster when you take it: an Iron Golem, an Oak Treant, a Tidecrab, a Bloomkin or a Mimic, as strong as the node was hard. It has 3 to 5 layers. Empty its health and it slumps over. Work it with F before it recovers and a layer comes off, smaller and angrier each time. The last one leaves a pile of material, Superior pieces and XP.

**Carpentry and the house.** The south gate of the Hearthlands leads to **Greenhollow**, a meadow where nothing fights you. Saw logs into boards at the carpentry table, mine fieldstone, and press F on the plans by the plot. The house has 13 parts, each needing materials, coins and a Carpentry level, handed in a bit at a time if you like. Then reface its floors, walls, beams and roofs in any of eleven woods, and furnish 19 spots. A worktable at home teaches 25% more XP. The house belongs to whoever hosts: friends see it, walk round it and can hand things in, and it stays with the host when they leave.

**Devotion** comes from giving things up. Every monster leaves bones, and which kind depends on what it is: Beast Bones from wolves and bears, Demi-Human Bones from goblins, Carapaces from anything with a shell, Sacred Bones from nearly everything in the Jadewood, and seven more. Stronger ones leave more, and bosses six times as many. Take them to the **Worship Well** in any of the three towns. Coins work too, at 1 XP for 10 copper.

**The gods** are on the other side of the same well, the one with gold light standing out of it. Coins given to them go to one of eight, and each tier is a small bonus for everyone in the world: coins, EXP, speed, attack, health and defense, gathering speed, life skill XP or rare finds. A god stops at tier 25 for good, which is +25% for coins and 5 to 15% for the rest, and costs about 1 platinum and 60 gold. At tiers 5, 10, 15, 20 and 25 its three banners in every town go up, then get finer. Like the house, the gods belong to whoever hosts: friends feel the bonuses and can give, and the most generous are listed.

There are 35 **blessings**, the first at level 1 and the last at 60: attack, defense and health, a ward for each element that halves its damage (poison at level 10, water at 12), jumping, swimming and sneaking, every gathering skill, crafting XP, coins, drops, oaths against particular kinds of monster, and a Guardian Spirit that takes one killing blow for you. Press **B** to activate them anywhere. Five can be active at once. Each lasts 10 minutes and can be activated again after 5, and one button brings back your last five. They grow 10% stronger for every 10 levels past their own, up to 50%. Wards stay at 50%. Time only counts while you play. One tile beside your potions shows how many you have and when the next one fades.

**Achievements**, under Tab, pay coins, titles and the odd sticker. Your title shows under your name, starting with your class. Some stickers dress up your nametag instead of adding an effect, and the Stickers and Achievements pages show you yours.

**Fish** come in a random size. The longest third feed more people, 1 in 20 is a giant, and 6% are a rare cousin worth eight times as much. Your best sizes are kept on the Fishing page.

**Foraging.** Plants worth picking stand in a pool of light. The **Wild Garden**, southwest of Hearthmere past Oakwhisper Grove, grows every kind in the Hearthlands.

**Alchemy and Cooking** are hands-on. Brewing: press Space as the needle crosses the gold mark, five times. All five perfect makes the whole batch Potent. Cooking: hold Space to raise the heat and stay in the green band for ten seconds. 90% or better is Perfect. Rare fish make a Superior meal, and a perfect cook with one is Extravagant. Better means stronger and longer. **Quick brew** and **Quick cook** skip the game for an ordinary batch.

**Dungeons** are the heart of the game. Each town has a dungeon portal in the middle of it: the Grubtooth Warren in Hearthmere (from level 1) and the Tomb of the Sunken King in Amberwell (from level 10). Press F there and its window opens. Pick one of five tiers, each with higher level monsters, more coins and EXP, slightly better odds and better weapons. Everyone in the party goes together, and every visit is a fresh copy: leave and it starts over. Expect gates with levers and keys, ambushes, spikes, flames, boulders, powder kegs, a puzzle and shielding idols. Traps take a share of your health, whatever you're wearing, and a boulder takes most of it. Falling in a pit doesn't hurt, but you have to jump your way up the broken pillars to get out. Light a fire to heal and to wake up there if you fall. The next goal, the clock and the monsters left are under the minimap, and **M** shows the whole floor plan.

**The Jadewood** (from level 20) is a forest so thick that nobody in it has seen the sky. The gate to it is at the east end of the Sunscar. Jadebrook is the town. Jingwei dart about in the bamboo, Wupo throw wind and exploding gourds in Talisman Hollow, the four Sacred Beasts each guard a side of a shrine with hot springs in it, and some of the trees in the Gnarled Weald get up and walk. Standing in a hot spring mends you. Two field bosses: **Jiuwei**, a nine-tailed fox (level 30) in the southeast, and **Dijiang**, a winged tiger with a greatbow (level 31) in the northeast, who beats his wings to throw you back.

**The Hollow Jianmu**, Jadebrook's dungeon, is a climb up the inside of the tree that holds up the sky. Serpents drop from its ceilings, and a Bruiser leaves a cloud of poison where it falls. At the top **Xiangliu** has nine heads in a pool, each with its own health. Fight from the bamboo rafts: a head that bites lies there for a moment, and that's when to hit it. Jump the waves. If you fall in, run for the edge, walk up the wood and jump back on. Everyone out, or everyone down, and the heads grow back.

**Acid Tide.** In the Jadewood, water on top of poison, or the other way about, hurts you 45% more. Dodge at least one of the two.

**Affinities.** Most monsters there shrug off their own element and have another they can't stand: fire for the walking trees, holy for the Black Tortoise, ice for the Azure Dragon. Jingwei and Wupo have no weakness. The bestiary lists them all.

**Stuck?** Press **Unstuck**, on the map or under Settings. After three seconds you're at the last fire you lit, the dungeon's door, or the nearest waystone you know.

**The last chest** rolls for each player alone: a five-piece armor set in your type, weapons you can hold, treasures worth a fortune, a permanent stat, a companion that follows you about, and foil stickers. Press **Drops and odds** in the portal's window for everything in there and how likely it is. Materials, potions, coins and Material Boxes come every time. Leave without opening it and it comes with you.

**Armor types.** Magicians and thieves wear light armor, rangers and pirates medium, fighters heavy. Smiths stock a set for each, and chests only give you your own type. Dungeon sets have bonuses at three and five pieces. Rare armor from monsters comes in all three types as well, and you only find yours.

**Glimmerdeep Mine**, in the mountain west of Hearthmere, has copper, tin, iron and silver close together, and crystal geodes, and 1 in 8 of those holds a raw gem.

**Agility** comes from the Trial of the Pyramid, behind the pyramid's front door: stepping stones, drifting slabs, crumbling floors, swinging blades and boulders, with eight treasures on the way and a vault at the top. Run it as often as you like, alone or with your party. Higher Agility makes more traps miss you, in dungeons too, and puts more in the course's treasures.

**The Ladder Tree** is the second course, in the Jadewood between Whispering Bamboo and the Gnarled Weald. Climb sixty meters of fungus shelves, boughs, drifting leaves, rotten wood and springy mushrooms, through a hole in the leaves and out on top of the canopy. Falling costs nothing, and the vines at the bottom take you back to the last platform you reached. At the top, sit on a log by the fire for half an hour of +10% speed, coins and EXP.

**Friends.** Walk up to someone in your party and press F to follow them, trade, look at their gear and stats, hi-five or hug. They get a prompt, and pressing F on you accepts. In a trade you both accept, then both confirm, and any change takes back everyone's yes.

**Material Boxes** are the reward for beating a dungeon's boss: one for clearing it, one more for beating the clock, and one more for leaving no monster standing. They stack. Open one from **Tab → Inventory → Consumables** by taking hold of the lid and lifting, or with a few clicks. Inside are materials, something finer, and always a sticker.

**Stickers** go on the backpack in **Tab → Stickers**. Pick one, click the bag to stick it, wheel to turn it, Shift and wheel to resize it. Every copy can be stuck once and peeled off again. Each has an effect, such as golden sparkles or fiery footprints, and three can be on at once. They're only for looks, and friends see them too.

**Combos.** Light attacks chain: three hits for every class and five for a thief, ending in a bigger one. The marks above your weapon count them. Pause for half a second and it starts over.

**Level 20.** By then you've had exactly enough skill points to finish your first class, and the **Class Advancement Quest** comes up at the next quiet moment. Accept it, look at the three classes (each has a clip), and choose one for good. **J** or the Skills page brings the quest back. Each class also has a **party skill** with ten ranks, which helps every friend within 40 m. Two of the same class don't add up, so the better one counts. You keep your first class's skills, and get a level 20 weapon and a new set of skills.

| From | Classes | In short |
| --- | --- | --- |
| Fighter | Knight, Spearman, Berserker | A wall with a shield. Long reach. Greatswords and no defense |
| Ranger | Crossbowman, Bowman, Longbowman | Four heavy bolts, then a reload. A hawk, and shooting on the move. Twice the range, and more damage from far away |
| Thief | Rogue, Ninja, Stalker | Wounds that stack up on one target. A tanto, with shurikens on the heavy attack. Hard to notice, and deadly while unnoticed |
| Magician | Blaze Mage, Blitz Mage, Cleric | Ground that burns for 6 to 10 seconds. Instant bursts and chains. Heals and blessings for the whole party |
| Pirate | Brawler, Gunslinger, Bomber | Fists and a five-hit combo. A pistol in each hand. Bombs on contact, and bombs on a fuse |

**Levels 20 to 50.** Each of these classes has six skills with five ranks. The last one is a passive that changes how you fight: longer combos, a combo in the air, arrow tips or bullets with an element, other bombs, a backstab. One skill in each class also has a **mastery**: at rank 5 it takes one more point and becomes something bigger, such as Bulwark Slam turning into Bulwark Quake. Everything is learned at level 50 exactly, which is where Tier 3 will start.

**Two rows of skills.** **Alt** switches the six keys to a second set. The Skills page puts a skill on any of the twelve.

**Two weapons.** Every class carries two, shown beside the skill bar. **X** swaps them: greatsword, crossbow, throwing knives or wand. A pirate holds both at once.

**Sneaking.** Crawl, and every monster nearby shows the ground it's aware of: farther in front, barely at all behind. Step inside and a meter fills over its head. Striking out of a crawl at something that hasn't seen you does 75% more damage. Crawl out of sight for three seconds and whatever is chasing you gives up.

**Dyes** color one piece at a time, armor and weapons included, under **Tab → Inventory → Cosmetics**. A dye never runs out.

**Colors.** Most monsters come in several colors. Slimes come in six, and each color has an element: green poisons, blue soaks, red burns, yellow shocks, white freezes and purple is dark. Each is weak to different elements, listed in the bestiary.

**Superior monsters** are 1 in 50: golden, a level higher, tougher, and worth three times the EXP, coins and drops.

**The rare drop table** is shared by every monster that isn't a boss: coin purses, and at 1 in 5,000 an elixir that raises one stat for good. The bestiary lists the odds.

**The Alpha Wolf** (level 9) hunts in Moonhowl Clearing, southwest of Duskwood. Red ground is where it will hit. **The Cinder Drake** (level 17) lives in Cinderfall Hollow, past the Old Quarry to the southeast. Bring friends, or come back from the desert. **Scorchmaw** (level 18), a red worm with horns, lives in the Red Furrows in the southeast of the Sunscar: it can only be hit while it's out of the sand.

**Tier V has a second act.** Beat a dungeon's last boss there and something worse gets up, bigger and with new moves. Your chest is already yours, so you can run. Beat it for EXP, coins, a second roll of the chest at 2.5 times the odds, and a companion and stickers found nowhere else.

**Merchants and alchemists** have stalls in both towns. Merchants buy anything and sell health and energy potions. Alchemists sell some of the potions you can brew.

**Higher-level monsters** hit 18% harder and take 9% less damage for each level they have on you. They keep their wounds when they give up, until you leave the map. Desert monsters jump, use skills, surround you and take turns.

**Monsters** follow you a long way, and won't give up within 12 seconds of being hit unless you leave them far behind. Wolves, coyotes, direwolves and bears sprint after anyone who runs. Falling in battle costs 5 to 10% of the level's EXP and a few coins.

**Gems** drop from any monster (1 in 80), bosses (39%), ore veins (1 in 240), Material Boxes now and then, and dig spots (1 in 26). Opals (holy) and onyxes (dark) are half as common as the rest and 75% stronger. No shop sells them. **Gemcutting**, under **Tab → Life**, turns a raw gem into a cut one, and your level sets the quality: Poor at 1, a step better every 5 levels, and Planetary at 100, worth 50 Poor ones.

**Sockets.** A blacksmith adds up to three to any weapon or piece of armor, for 1 silver, 50 silver and 5 gold plus ore. Click a cut gem to set it, there or on the Equipment page. Gems come out unharmed. In a weapon a gem adds its element's damage to every hit, shown under the ordinary damage. In armor it's resistance.

| Gem | Element | What it leaves on a monster |
| --- | --- | --- |
| Sapphire | Water | Soaked: ice and lightning hurt it 30% more |
| Aquamarine | Ice | Chilled: slower, then frozen on the fourth hit |
| Tiger's Eye | Earth | Cracked: ordinary damage hurts it 15% more |
| Emerald | Poison | Poisoned: builds up to 5 times |
| Ruby | Fire | Burning |
| Diamond | Air | Buffeted: thrown back, and attacks less often |
| Topaz | Lightning | Shocked: jumps to a second enemy, and can stun |
| Dragonstone | Dragon | Bleeding: faster while it moves, and nothing resists it |
| Onyx | Dark | Cursed: everything hurts it 12% more |
| Opal | Holy | Judged: it hits softer, and you heal a little |

**Synergies.** Two or three different elements in one weapon combine: 45 pairs and 120 trios, each with its own name, shape and side effect. They go off on heavy attacks, skills and the last hit of a combo. **Life → Gemcutting → Synergies** shows them all. Pirates and thieves hold two weapons: light attacks and skills use the main hand's gems, heavy attacks the other hand's.

**Skills have an element too.** A Fireball from a staff holding a ruby is 25% stronger, and 10% more for each ruby after that.

**Monsters** have elements, weaknesses and resistances, listed in the bestiary. An elemental hit can leave you burning, chilled, cursed and so on. Resistance weakens and shortens it.

**Tall grass** falls to any attack and gives Fiber, which Alchemy turns into Herbal Wraps.

The portrait panel tracks health, class resource and XP. Gold on the health bar shows recent damage. A red skill cost means you need more resource, and a mint border flashes when a skill becomes ready. Potions on **R** and **T** share a two second wait. **R** shows the first healing item in bag order and the combined count of all healing items.

The minimap faces north. The white arrow follows your character. Look for an anvil at the smith, a stall at a merchant, a flask at an alchemist, a turquoise stone at a waystone, crossed sticks over buried loot, a crown for a boss and an arch for a portal. Nearby chests and dig spots keep their discovery ranges.
In **Tab → Map**, drag to move and use the wheel to zoom. **World** shows how the maps connect. Places you haven't found show a question mark. Follow the gold roads, use the compass for north and check the scale in the lower right as you zoom. The dungeon layout appears once you enter.

## Playing with friends

Up to eight people can play together. It costs nothing and needs no account or server.

1. Everyone needs the same version of the game.
2. One person opens **Tab → Party**, presses **Host a party** and sends the code to the others. If Windows asks, let Sandquest through the firewall.
3. Everyone else starts any character, opens **Tab → Party**, enters the code and presses **Join**.

Each teammate has a portrait on the left. The top bar shows health and the thin bar below it shows their class resource. The colored stripe matches their nameplate and map dot. A gold trail marks recent damage, an exclamation mark appears at 25% health or below, and a green cross signals healing or revival.

The host's computer runs the monsters, so the party ends when the host leaves. Everyone keeps their own character, save, loot, EXP, mastery and chests. Trees, ore, fish and dig spots are the same for everyone: when one person takes one, it's gone for all until it grows back, and two people working on the same one both get something. Anyone within 80 m of a kill gets the EXP, anyone within 40 m gets loot of their own, and only those who hit it get mastery. Loot lies there for 60 seconds, or three minutes if it's rare. Monsters gain 60% more health for each extra person on the map. A portal takes the whole party after three seconds. If you fall, you wake on the map your friends are on. The game doesn't pause for menus while you're in a party.

If the page says your router wouldn't open a port, the code still works for friends in your home. For friends elsewhere, either:

- forward **UDP port 24680** to your computer in the router's settings, then press **Add internet address**, or
- put everyone on a free private network app, such as Tailscale, and give them the address it shows for your computer. The Join box takes plain addresses too.

The code contains your home and internet addresses, lightly scrambled but not secret, so only send it to people you trust.

In **Tab → Equipment**, drag across your hero or use the two arrows to turn through eight directions. Choose Idle, Run, Attack or Heavy to preview your current gear while the game stays paused. Return to Idle facing forward and point at a slot to see its guide line.
Select a slot and choose **Try** beside an item to compare your current gear with the preview. **Back** leaves your gear unchanged. **Equip** applies the preview. **Stats**, or a click on empty space, lets go of the slot. Clicking the item itself still equips it immediately.

At **Brannoc → Buy armor**, select a piece to see it on your hero. Toggle Equipped and Preview to compare, and use the arrows and poses to inspect the fit. Only the purchase button spends coins. An eligible item equips automatically if its slot is empty. Otherwise it goes into your bag.
At **Brannoc → Sell**, filter your bag and select a stack. Adjust the quantity by one or five, or use **All** to select the full stack. Review what remains and the payout before pressing **Sell**. Equipped gear stays out of the list.

Equipment, Consumables, Valuables and Cosmetics have 150 slots each. **Materials** has no limit: everything that life skills gather, make or use goes there, in shelves for wood, ore, plants, fish, boards and bones. **Gems** have a tab without slots too: they're sorted by kind, with a count for the raw ones and for every quality. Coin purses can be opened one at a time, a stack at a time or all at once. Every item's tooltip says where to find it.

**Hiding armor.** The button under your hero on the Equipment page hides or shows everything you wear. Click a slot to hide just that piece. It only changes how you look, and friends see it too.

**Missed loot.** Nothing you leave behind in a dungeon disappears, and when the last boss falls all of it comes to you.

In **Tab → Inventory → Consumables**, select a stack to preview the actual recovery. The lighter section of the bar shows the gain. Press **Drink** or **Eat** to use one. **Valuables** shows Brannoc’s prices for one item and the stack, along with recipes and weapon upgrades that need the material.

In **Tab → Inventory → Cosmetics**, compare your current colors with any dye. Rotate the heroes and change poses together. Hide armor to see the outfit underneath. Only owned dyes can be applied. Choose Original to remove a dye.

In **Tab → Skills**, choose Active, Passive or Utility, then select a technique to compare ranks. The practice yard illustrates the attack pattern using your current gear. Learning and ranking up cost one point each. Select a numbered key to bind a learned attack.

In **Tab → Life**, select a trade to preview your equipped hero gathering, see the location and compare bonuses. Select **Foraging** to find Sageleaf and track herb gathering. Previews grant no items or XP.

Select **Alchemy** to brew Health Potions at level 1 and Vigor Tonics at level 2. Greater versions unlock at levels 10 and 11, using Sunbloom from the Sunscar. Brewing grants Alchemy XP only. Older saves keep their Foraging progress and any previously unlocked tonic recipe. Choose a batch size or press **Max** to use as many ingredients as possible. Check the cost and Alchemy XP before pressing **Brew**. A full consumables tab still accepts a batch that stacks with what you have.

In **Tab → Bestiary**, use the arrows to rotate a creature and the speed button to slow it down. Gold shows the windup, red marks the strike or arrow release, and green shows recovery. The Chieftain previews use full-health timing. The pause between replays is for study and does not predict the next attack.

## Where things live

| Want to change | Go to |
| --- | --- |
| Classes, weapons, skill numbers | `data/classes.gd` (what an active skill does: `actors/skills.gd`) |
| Movement skills | `actors/utility.gd` |
| Items, prices, upgrade costs | `data/items.gd` |
| Armor types, sets and set bonuses | `data/outfits.gd` |
| Dungeon tiers, chest odds, course treasure | `data/spoils.gd` |
| How monsters scale with a tier | `data/monsters.gd`, `CURVE` |
| Portal window, drops list, rewards page | `ui/dungeon_queue.gd` |
| Following, trading, emotes | `autoload/friends.gd`, `ui/company.gd` |
| Companions | `actors/companion.gd` |
| What a course is built from | `things/climbing.gd` |
| Monsters, drops, mastery ranks | `data/monsters.gd` |
| The house: parts, prices, woods, furniture, spots | `data/house.gd`. How it's built: `things/home.gd`. Its pages: `ui/house_page.gd` |
| Devotion: bones, XP, every blessing, how long they last | `data/devotion.gd`. Its page: `ui/devotion_page.gd`. `MOST` is how many can be active and `WARD` what a ward keeps out |
| Gods, bonuses, prices, where the Worship Wells and banners stand | `data/worship.gd`. Its page: `ui/worship_page.gd`. The well and banners: `things/worship_well.gd`, `things/god_banner.gd` |
| Where each item comes from, for tooltips | `data/sources.gd`, worked out from the shops, drops, chests and recipes |
| The Ladder Tree | The route: `tools/canopy_route.py`, which writes `world/dungeons/canopy.gd`. Its pieces: `things/treetop.gd`. The forest and the sky: `world/canopy.gd` |
| The gem pouch and emptying purses | `ui/gem_pouch.gd`, `ui/purse_pour.gd` |
| The Materials tab and its shelves | `ui/material_shelf.gd`, and `SHELVES` in `data/items.gd` |
| What kind of thing a monster is | `TAGS` in `data/monsters.gd` |
| Achievements and titles | `data/deeds.gd`, `ui/deed_book.gd` |
| Nametags | `ui/nametag.gd`, and `tag` in `data/stickers.gd` |
| What gets up when you gather | `RISEN` in `data/monsters.gd`, layers in `actors/mob.gd`, working on one in `things/husk.gd` |
| The boss after the last boss | `ENCORE` in `data/spoils.gd`, `_second_act` in `world/delve.gd` |
| Life skills, level 10 nodes, brewing, buried treasure | `data/life.gd` |
| A map's regions, spawns, chests, waystones, roads, portals, dungeon doors, land shape, sky | `world/maps/<map>.gd` |
| A dungeon's rooms, monsters, traps, gates, goals, clock | `world/dungeons/<dungeon>.gd` |
| What a dungeon remembers, ambushes, the puzzle, pits, rewards | `world/delve.gd` |
| Gates, levers, fires, kegs, idols, lifts | `things/gadget.gd` |
| Spikes, flames, boulders | `things/traps.gd` |
| Material Boxes: contents and odds. Stickers: names, rarity, effects | `data/stickers.gd` |
| Opening a box | `ui/box_opening.gd` |
| The backpack, and how stickers wrap round it | `ui/backpack.gd`, `ui/sticker_book.gd` |
| How sticker effects look | `actors/flair.gd` |
| How maps are loaded and asked about | `world/world_map.gd` |
| Moving between maps, saves loading into them | `main.gd` (`travel`), `things/portal.gd` |
| Amberwell and the desert's landmarks | `world/desert.gd` |
| Jadebrook, the shrine, the great trees, roofs, lanterns and charms | `world/jade.gd`. Light shafts, steam, snow and hot springs: `world/jade_air.gd` |
| The canopy | `leaves` in `world/sky.gdshader`, `_ceiling` in `world/jade.gd` |
| Inside the Jianmu, the pool, the rafts, Xiangliu's necks | `world/jianmu.gd` |
| How Xiangliu fights | `_conduct`, `PLAN` and `_head` in `actors/mob.gd` |
| Everything you can find in the Jadewood | `data/jadewood_items.gd` |
| The look of Jadewood attacks and warnings | `actors/jade_art.gd` |
| Dungeon furniture | `world/warren.gd`, `world/tomb.gd`, `world/mine.gd`, `world/climb.gd` |
| Sandstorms | `world/weather.gd` |
| Showers, falling leaves, fireflies, water glints, bubbles and desert gusts | `world/atmosphere.gd` |
| Fog and light in dungeons, water and storms | `world/mood.gd` |
| Swimming, air, diving speed | `actors/player.gd` (`_swim`) |
| Dungeon ceilings, torches, darkness | `world/cave.gd` |
| Monster behavior, boss attacks | `actors/mob.gd` |
| How far monsters chase | `CHASE` and `GRUDGE` in `actors/mob.gd`, `pursuit` in `data/monsters.gd` |
| Trees, and how they fall | `world/grove.gd`, `things/gather_node.gd` |
| How much a level gap matters | `GAP_HURT` and `GAP_TOUGH` in `data/monsters.gd` |
| Monster skills and teamwork | `arts` and `team` in `data/monsters.gd`, `_pick_art` and `_post` in `actors/mob.gd` |
| Playing together: codes, joining, what gets shared | `autoload/net.gd` (raise `VERSION` when older copies would no longer match) |
| How friends are drawn | `actors/ally.gd` |
| Title screen | `ui/title.gd` for menu layout, `ui/title_art.gd` for lettering and animation, `assets/title/valley.webp` for scenery |
| Rare drop table and its odds | `data/treasure.gd` |
| Tier 2 classes: weapons, traits, skills, numbers | `data/jobs.gd` |
| What their skills do | `actors/job_skills.gd`, `actors/weave.gd`, `actors/hawk.gd` |
| Combos | `COMBOS` in `data/classes.gd` |
| Class Advancement Quest | `ui/advancement.gd` for comparisons and confirmation, `ui/path_banner.gd` for animated weapon landscapes |
| Superior monsters | `data/monsters.gd` (`SUPERIOR`) |
| Monster colors, and what each slime is weak to | `data/monsters.gd` (`SHADES`), drawn by `actors/doll.gdshader` |
| Gems: elements, qualities, strength, drop rates, socket prices | `data/gems.gd` |
| Synergies: names, shapes, side effects, strength | `data/synergies.gd` |
| Synergy hit timing and visuals | `actors/weave.gd` for attacks, `actors/weave_art.gd` for animated geometry |
| Which elements monsters use, fear and resist | `NATURE` in `data/monsters.gd` |
| Ailments | `afflict` in `actors/mob.gd` and `actors/player.gd`, animation in `actors/element_marks.gd` |
| Gemcutting, socket and synergy pages | `ui/gem_bench.gd` for layout, `ui/gem_art.gd` for the wheel, bezels and attack previews |
| Merchants and alchemists: looks, words, stock, prices | `things/keeper.gd`, placed by `KEEPERS` in each map |
| Stall models, stock displays, swinging signs, scales and brews | `things/stall.gd` |
| Brewing and cooking minigames | `ui/craft_game.gd` |
| What a dye does to armor | `actors/dye.gdshaderinc` |
| Class clips on the New Game and quest screens | `assets/clips/`, filmed by `tools/clips.sh` |
| Map page | `ui/map_view.gd`, `ui/map_art.gd`, and `PLACES` in `world/world_map.gd` |
| Tall grass | `world/brush.gd`, and `BRUSH` in the map |
| What you bump into | `World.harden` in `world/world.gd` |
| Boss chests | `things/hoard.gd`, and `HOARDS` in the map |
| Buildings, props, light, fog | `world/world.gd` |
| Stats, bag size, EXP curve | `autoload/hero.gd` |
| Saves | `autoload/game.gd` (`user://saves.dat`) |
| Menus, HUD, colors | `ui/menu.gd`, `ui/hud.gd`, `ui/kit.gd` |
| Combat status icons, buff timers and synergy notices | `ui/combat_hud.gd` |
| Art and sound | `docs/ART.md` |

**Add a monster:** an entry in `monsters.gd`, a sheet in `assets/sprites/creatures/`, its tags in `TAGS` (they decide its bones), and a line in `SPAWNS` in a map. The bestiary picks it up by itself. The notes at the top of `monsters.gd` list the tricks a monster can use, such as burrowing, flying or dodging.

**Add a map:** copy a file in `world/maps/`, list it in `WorldMap.MAPS` and `PLACES`, and give each map a `PORTALS` entry pointing at the other. For its own buildings, add a branch in `World.build()`.

**Add a level 10 node:** an entry in `Life.TIER_2` and a line in a map's `GATHER`.

**Reshape a dungeon:** edit its file in `world/dungeons/`. `CAVE` has the rooms, halls, ledges and pits, `MOBS` says who stands where, and `GADGETS` lists the traps, gates and ambushes. The floor, ceiling and map follow. Torches and clutter find their own places along the walls, and set pieces are in `warren.gd` and `tomb.gd`.

**Add a dungeon:** copy a file in `world/dungeons/`, list it in `WorldMap.DUNGEONS`, give it a `DOORS` entry in a map, and add its furniture class in `World.build()`, its box in `data/stickers.gd` and its chest in `data/spoils.gd`. `KIND` makes it a dungeon, a mine or a course.

**Add a sticker:** an entry in `Stickers.ALL` and a 64 × 64 picture in `assets/stickers/`.

**Add furniture:** an entry in `House.FURNISH`, its shape in `Home.piece` and its size in `Home.BULK`. Give it a `skill` and it's a worktable for that craft. The anvil and loom are waiting for theirs.

**Add an item:** one entry in `items.gd` and an icon in `assets/icons/`. If it's gear, a folder in `assets/sprites/player/worn/` makes it show on the character.

**Add a blessing:** an entry in `Devotion.BLESSINGS` and an icon called `bless_<id>`. "stats" can be anything in `data/stats.gd`. For anything else, name a perk and ask `Devotion.perk()` for it where it matters.

**Give a skill a mastery:** add `"master"` to its entry with a name, power and description, draw `<id>_mastery.png`, and look for rank 6 (`r > 5`) in its function in `actors/job_skills.gd`. Each one takes another skill point, so `Jobs.points()` has to keep up with `Jobs.DONE`.

**Add a skill:** an entry in `Classes.SKILLS`, its id in the class's `skills` list, and for active skills a function of the same name in `actors/skills.gd`.

## Check that nothing broke

```
godot --headless --fixed-fps 60 -- --playtest     plays the game by itself and reports problems (a few minutes)
godot --headless --fixed-fps 60 -- --playtest --stalls    checks all four counters and shop access in both towns
godot --headless --fixed-fps 60 -- --playtest --news    checks achievements, nametags, what gets up, Scorchmaw, the second acts and the house
godot --headless -- --guide     writes the reference tables in docs/guide from the game's own data (see the README there)
godot --headless --fixed-fps 60 -- --jadewood     checks the Jadewood, its monsters and bosses, the Jianmu from door to hoard, and what you bring home
godot --headless --fixed-fps 60 -- --devotion     checks bones, tags, offerings, all 35 blessings and the limit of five
godot --headless --fixed-fps 60 -- --worship     checks the Worship Wells, banners, gods and their limits, the gem pouch, purses and item sources
godot --headless --fixed-fps 60 -- --mastery     checks skill points to level 50, every mastery, the last passives, tips and bombs, and the second row of keys
godot --headless --fixed-fps 60 -- --upkeep     checks the Materials tab, plain text, prices and old saves, monster colors, hidden armor, the Wild Garden, the pyramid's glowing plates and dungeon loot
godot --headless --fixed-fps 60 -- --canopy     climbs the whole Ladder Tree, falls off it, rests at the camp and opens the vault
godot --headless res://tests/maps.tscn           checks roads, lake shores, dungeon layers and discovery
godot --headless res://tests/gem_art.tscn        checks all 165 combinations, cutting and socket selection
godot --headless --fixed-fps 60 -- --playtest --elements    checks damage, resistance and shared ailment animations
godot --headless res://tests/weave_art.tscn      checks all 12 attack animations and their lifetimes
godot --headless --fixed-fps 60 -- --playtest --synergies    checks all 165 weapon combinations
godot --headless res://tests/atmosphere.tscn     checks weather timing, shelter and particle budgets
godot -- --screenshots                            saves pictures of every screen to the user data folder
```

`godot --headless --fixed-fps 60 -- --balance` prints how a careless player fares against each monster at a fitting level. Add `--careful` for one who dodges and uses skills, or `--only=bear,wolf` to narrow it down.

Run `tests/party.sh path/to/godot` to play with three connected copies: joining, sharing a fight, loot, a portal, a storm, falling, a dungeon, all nine of Xiangliu's heads and leaving. Add `--lag` for a poor connection. `tests/crowd.sh path/to/godot` fills a party of eight.

The playtest walks every road, climbs to the chests, uses every weapon and skill, fights, gathers, digs, runs both dungeons from door to boss, opens boxes, covers the backpack in stickers, crosses the portal, dives, weathers a sandstorm, shops, saves and loads. Add `--combat` to `--playtest` to check light attacks, heavy attacks and both active skills with every weapon. Run `godot --headless res://tests/treasure.tscn` to check effect meshes, boss warning radii and cleanup. Add `--quick` to `--playtest` for movement, aiming, trees, cooking, collision, chases and grass alone. Add `--field` for loot, blocking, party skills, pits, Unstuck and the drake alone. Add `--dungeons` for dungeons, boxes and stickers alone. Add `--desert` to `--playtest` or `--screenshots` for the Sunscar alone. Screenshots finish sooner with `--fixed-fps 60`.
