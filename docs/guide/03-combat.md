# Combat, elements and gems

How a hit is worked out, what each weapon does, and what elements and gems add.


## The rules

- A hit does Attack x the move's share, give or take 8%, less 0.6 x the enemy's defense.
- Damage you take is cut by your defense: at 30 defense half of it gets through, at 60 a third.
- Each level a monster has on you makes it hit 18% harder and take 9% less, down to 15% of your damage.
- An elemental attack from a monster is 40% element and the rest ordinary. Resistance R lets 100 / (100 + R) of the element through.
- A weakness is x1.5 and a resistance x0.5.
- Blocking with a shield takes 50% off a hit (70% for a Knight with Sword & Shield Mastery), and 12% of hits are blocked outright.
- Striking out of a crawl at something that hasn't noticed you does 75% more.
- Acid Tide: poison while you're soaked, or water while you're poisoned, from a monster of level 20 or more does 45% of the blow again.
- A skill is 25% stronger when the weapon holds a gem of its element, and 10% more for each gem after that.


## How weapons handle

Light attacks come in combos: three steps for most, five for daggers and throwing knives. Shares are of Attack.

| Weapon | Reach | Light time | Light | Heavy time | Heavy | Combo steps |
| --- | --- | --- | --- | --- | --- | --- |
| Sword | 2.5 m | 0.4 s | 100% | 0.8 s | 240% | 100% / 100% / 155% |
| Greatsword | 3 m | 0.62 s | 162% | 1.1 s | 360% | 162% / 162% / 259.2% |
| Daggers | 2.1 m | 0.27 s | 68% | 0.55 s | 190% | 61.2% / 61.2% / 68% / 78.2% / 142.8% |
| Gloves | 2 m | 0.29 s | 74% | 0.65 s | 220% | 74% / 74% / 118.4% |
| Bow | 20 m | 0.48 s | 95% | 0.95 s | 230% | 95% / 95% / 58.9% x 3 |
| Crossbow | 16 m | 0.72 s | 150% | 1.15 s | 95% x 3 | 150% / 150% / 217.5% |
| Throwing knives | 11 m | 0.3 s | 58% | 0.62 s | 55% x 5 | 52.2% / 52.2% / 34.8% x 2 / 34.8% x 2 / 36% x 5 |
| Staff | 15 m | 0.55 s | 110% | 1 s | 200% | 110% / 110% / 154% |
| Wand | 14 m | 0.32 s | 66% | 0.7 s | 75% x 3 | 66% / 66% / 40.9% x 3 |
| Spear | 3.8 m | 0.46 s | 120% | 0.92 s | 290% | 120% / 120% / 186% |
| Longbow | 36 m | 0.74 s | 170% | 1.25 s | 370% | 170% / 170% / 255% |
| Tanto | 2.2 m | 0.31 s | 98% | 0.23 s | 62% | 98% / 98% / 171.5% |
| Short sword | 2.4 m | 0.36 s | 108% | 0.72 s | 280% | 108% / 108% / 183.6% |
| Scepter | 15 m | 0.5 s | 100% | 0.86 s | 310% | 100% / 100% / 140% |
| Bomb Barrel | 12 m | 0.6 s | 115% | 1.05 s | 400% | 115% / 115% / 80.5% x 3 |
| Pistol | 17 m | 0.52 s | 110% | 0.95 s | 62% x 5 | 110% / 110% / 88% x 2 |


## Elements

| Element | Gem | Mark | On a monster | On you |
| --- | --- | --- | --- | --- |
| Water | Sapphire | Soaked | Lightning and ice hurt it 30% more for 5 seconds. | Your energy returns half as fast. |
| Ice | Aquamarine | Chilled | Slows it for 2.5 seconds. The fourth hit in a row freezes it solid. | You move a quarter slower. |
| Earth | Tiger's Eye | Cracked | Ordinary damage hurts it 15% more for 5 seconds. | Your defense drops by a fifth. |
| Poison | Emerald | Poisoned | Eats at it for 6 seconds, and builds up to 5 times. | Your health drains for a while. |
| Fire | Ruby | Burning | Burns for another 80% of the fire damage over 4 seconds. | You burn for a few seconds. |
| Air | Diamond | Buffeted | Throws it back, and it attacks a third less often for 4 seconds. | You're thrown back. |
| Lightning | Topaz | Shocked | Jumps to one more enemy nearby for half damage, and sometimes stuns. | Some of your energy is knocked out of you. |
| Dragon | Dragonstone | Bleeding | Bleeds for the full dragon damage again over 4 seconds, twice as fast while it moves. Nothing resists it. | You bleed, faster while you run. |
| Dark | Onyx | Cursed | Everything hurts it 12% more for 5 seconds. | Healing does half as much for you. |
| Holy | Opal | Judged | It hits 15% softer for 5 seconds, and you heal for a tenth of the holy damage. | Your attacks are 15% weaker. |


## Gems and sockets

A raw gem comes from about 1 in 80 kills, 1 in 240 ore veins and 1 in 26 dig spots. A boss rolls twice, at 31% and 11%. Your Gemcutting level sets the quality.

| Gem | Element | Share of finds |
| --- | --- | --- |
| Sapphire | Water | 13% |
| Aquamarine | Ice | 13% |
| Tiger's Eye | Earth | 13% |
| Emerald | Poison | 13% |
| Ruby | Fire | 13% |
| Diamond | Air | 9.8% |
| Topaz | Lightning | 12% |
| Dragonstone | Dragon | 4.3% |
| Onyx | Dark | 4.3% |
| Opal | Holy | 4.3% |

| Quality | Gemcutting | Damage in a weapon | Resistance in armor | Holy or dark |
| --- | --- | --- | --- | --- |
| Poor | 1 | +3 | +3 | +5 |
| Chipped | 5 | +4 | +4 | +7 |
| Rough | 10 | +6 | +6 | +10 |
| Cloudy | 15 | +8 | +8 | +15 |
| Fair | 20 | +11 | +11 | +20 |
| Clear | 25 | +15 | +15 | +26 |
| Polished | 30 | +18 | +18 | +32 |
| Fine | 35 | +22 | +22 | +39 |
| Choice | 40 | +27 | +27 | +47 |
| Brilliant | 45 | +31 | +31 | +55 |
| Pristine | 50 | +36 | +36 | +63 |
| Flawless | 55 | +41 | +41 | +72 |
| Exquisite | 60 | +47 | +47 | +82 |
| Radiant | 65 | +52 | +52 | +91 |
| Perfect | 70 | +58 | +58 | +102 |
| Royal | 75 | +64 | +64 | +112 |
| Imperial | 80 | +70 | +70 | +123 |
| Mythic | 85 | +77 | +77 | +134 |
| Celestial | 90 | +83 | +83 | +146 |
| Stellar | 95 | +90 | +90 | +158 |
| Planetary | 100 | +150 | +150 | +263 |

A weapon or piece of armor takes up to 3 sockets, added by a blacksmith.

| Gear | First socket | Second | Third |
| --- | --- | --- | --- |
| Early gear | 1 silver, 4 Copper Ore | 50 silver, 6 Copper Ore, 4 Tin Ore | 5 gold, 6 Iron Ore, 3 Silver Ore |
| Level 10 gear | 1 silver, 4 Sunsteel Ore | 50 silver, 6 Sunsteel Ore, 4 Raw Turquoise | 5 gold, 6 Obsidian Shard, 3 Sunstone |
| Level 20 gear | 1 silver, 4 Raw Jade | 50 silver, 6 Raw Jade, 4 Cinnabar | 5 gold, 6 Cinnabar, 3 Moonsilver Ore |


## Weapon upgrades

Each + adds 15% of the weapon's own Attack, plus 1. The most is +10.

| To | Early weapons | Tomb weapons | Jianmu weapons |
| --- | --- | --- | --- |
| +1 | 6 copper, 2 Copper Ore, 1 Oak Log | 90 copper, 2 Sunsteel Ore, 1 Ironpalm Log | 4 silver, 20 copper, 2 Raw Jade, 1 Spirit Bamboo |
| +2 | 19 copper, 3 Copper Ore, 2 Oak Log | 3 silver, 36 copper, 3 Sunsteel Ore, 2 Ironpalm Log | 15 silver, 67 copper, 3 Raw Jade, 2 Spirit Bamboo |
| +3 | 39 copper, 4 Copper Ore, 3 Oak Log | 7 silver, 26 copper, 4 Sunsteel Ore, 3 Ironpalm Log | 33 silver, 87 copper, 4 Raw Jade, 3 Spirit Bamboo |
| +4 | 63 copper, 5 Copper Ore, 4 Oak Log, 10 Slime Gel | 12 silver, 54 copper, 5 Sunsteel Ore, 4 Ironpalm Log, 6 Cactus Flesh | 58 silver, 50 copper, 5 Raw Jade, 4 Spirit Bamboo, 5 Spirit Plume |
| +5 | 93 copper, 6 Copper Ore, 5 Oak Log, 12 Slime Gel | 19 silver, 16 copper, 6 Sunsteel Ore, 5 Ironpalm Log, 7 Cactus Flesh | 89 silver, 39 copper, 6 Raw Jade, 5 Spirit Bamboo, 6 Spirit Plume |
| +6 | 1 silver, 26 copper, 7 Copper Ore, 6 Oak Log, 14 Slime Gel | 27 silver, 9 copper, 7 Sunsteel Ore, 6 Ironpalm Log, 8 Cactus Flesh | 1 gold, 26 silver, 7 Raw Jade, 6 Spirit Bamboo, 7 Spirit Plume |
| +7 | 1 silver, 64 copper, 8 Copper Ore, 7 Oak Log, 12 Giant Rat Tail | 36 silver, 30 copper, 8 Sunsteel Ore, 7 Ironpalm Log, 9 Worm Tooth | 1 gold, 69 silver, 8 Raw Jade, 7 Spirit Bamboo, 8 Serpent Scale |
| +8 | 2 silver, 6 copper, 9 Copper Ore, 8 Oak Log, 13 Giant Rat Tail | 46 silver, 79 copper, 9 Sunsteel Ore, 8 Ironpalm Log, 10 Worm Tooth | 2 gold, 18 silver, 9 Raw Jade, 8 Spirit Bamboo, 9 Serpent Scale |
| +9 | 2 silver, 51 copper, 10 Copper Ore, 9 Oak Log, 12 Coyote Fang | 58 silver, 52 copper, 10 Sunsteel Ore, 9 Ironpalm Log, 14 Sun-Bleached Charm | 2 gold, 73 silver, 10 Raw Jade, 9 Spirit Bamboo, 12 Spirit Bark |
| +10 | 3 silver, 1 copper, 11 Copper Ore, 10 Oak Log, 13 Coyote Fang | 71 silver, 49 copper, 11 Sunsteel Ore, 10 Ironpalm Log, 15 Sun-Bleached Charm | 3 gold, 33 silver, 11 Raw Jade, 10 Spirit Bamboo, 13 Spirit Bark |


## Every stat

**Anyone:** Max HP, Max resource, Attack, Defense, Crit chance, Crit damage, Attack speed, Move speed, HP / sec, Resource / sec, Coin gain, Lifesteal, Attack range, Heavy attack damage, Damage from behind, Faster dodge recovery, EXP gain, Drop chance, Jump height.

**Mostly from Tier 2 classes:** Damage blocked by a shield, Damage left as wounds, Damage to tougher enemies, Damage over time, Damage from far away, Explosion size, Hawk damage, Reload speed, Healing done, Harder to notice, Damage from the unseen.
