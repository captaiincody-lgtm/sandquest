extends RefCounted
## The Ladder Tree: an Agility course up the outside of a tree in the Jadewood, from its roots to the top of the leaves. It's all one tall
## space: you stay "inside" the forest until you climb through the HOLE in the canopy, and there the sky is. The route is laid out and checked by
## tools/canopy_route.py. The camp at the top is in "GADGETS" like the rest: sit by its fire and you carry the rest down with you.
const KIND := "course"
const NAME := "The Ladder Tree"
const SUB := "An Agility course"
const START := Vector2(0, 21)
const FACE := PI
const LEVEL := 20
const PAR := 420.0
const CACHES := 6
const GOAL := "Climb to the top of the canopy"
const INK := ["#0c2a1c", "#58b85a", "#e8ffb0"]
const BLURB := "Somebody climbed this tree once to see if there was still a sky. There is. They liked it so much that they left a campfire going. Sixty meters, no ladder."
const TIPS := ["A fall costs you nothing. Pull a vine at the bottom and it takes you back to the last platform you reached", "Springcaps do the jumping for you. Steer while you're up there", "At the top, sit on a log by the fire: half an hour of +10% speed, coins and EXP"]
const STAGES := ["The Roots", "Shelf Steps", "The Long Boughs", "Falling Leaves", "Rotten Wood", "Springcaps"]
const CROWN := 60.0         ## how high the leaves are
const WIDE := 23.0         ## how far you can walk on them
const HOLE := Vector2(6.59, -2.27)
const GAP := 5.0
const CAVE := {
	"id": "canopy", "look": "canopy", "square": false, "floor": 2.0, "hall": 2.7, "buried": true, "box": Rect2(-66, -66, 132, 132), "tiles": ["jademoss", "rock"], "hill": ["jademoss", "rock"],
	"fog": "#2f5a48", "glow": "#d8f0b8", "ambient": "#8fc8a0", "rooms": [[0, 0, 60, 57, 2]], "halls": [],
}
const SKY := {"haze": "#ffe2b8", "zenith": "#3f86d0", "far": "#9ab8d0", "near": "#6fa08a", "clouds": 1.0, "ramp": 0.78, "depth": 2.2, "sun": "#ffe8b8", "ambient": "#e8dcc8"}
const PITS := []
const ROOMS := [["The Ladder Tree", 0, 0, 60]]
const MOBS := []
const HORNS := {}
const PILLARS := []
const CHESTS := []
const HOARDS := []
const GOALS := []

const GADGETS := [
	{"kind": "exit", "x": -4.5, "z": 27, "turn": 2.9},
	{"kind": "camp", "id": "camp_door", "x": 5.0, "z": 23},
	{"kind": "vine", "x": 9.6, "z": 9.6}, {"kind": "vine", "x": -9.6, "z": 9.6}, {"kind": "vine", "x": -9.6, "z": -9.6}, {"kind": "vine", "x": 9.6, "z": -9.6},
	{"kind": "vine", "x": 0, "z": 24}, {"kind": "vine", "x": 24, "z": 0}, {"kind": "vine", "x": -24, "z": 0}, {"kind": "vine", "x": 0, "z": -24},
	# ROUTE: written by tools/canopy_route.py
	{"kind": "shelf", "x": 1.28, "z": 7.29, "y": 3.1, "half": 1.15},
	{"kind": "shelf", "x": 4.76, "z": 5.67, "y": 4.15, "half": 1.15},
	{"kind": "shelf", "x": 6.95, "z": 2.53, "y": 5.2, "half": 1.15},
	{"kind": "shelf", "x": 7.29, "z": -1.28, "y": 6.25, "half": 1.15},
	{"kind": "shelf", "x": 5.67, "z": -4.76, "y": 7.3, "half": 1.15},
	{"kind": "shelf", "x": 2.53, "z": -6.95, "y": 8.35, "half": 1.15},
	{"kind": "shelf", "x": -1.28, "z": -7.29, "y": 9.4, "half": 1.15},
	{"kind": "shelf", "x": -4.76, "z": -5.67, "y": 10.45, "half": 1.15},
	{"kind": "shelf", "x": -6.95, "z": -2.53, "y": 11.5, "half": 1.15},
	{"kind": "shelf", "x": 3.83, "z": -10.52, "y": 9.4, "half": 1.1, "side": true},
	{"kind": "cache", "id": "t1", "x": 3.93, "z": -10.81, "y": 9.4, "turn": -0.35},
	{"kind": "deck", "x": -9.02, "z": 3.28, "y": 12.6, "half": 3.1, "stage": 1},
	{"kind": "beam", "x": -8.83, "z": 6.9, "y": 12.6, "to": [-9.27, 14.4, 15.43]},
	{"kind": "blade", "x": -9.38, "z": 10.79, "y": 13.5, "turn": 1, "every": 3},
	{"kind": "pad", "x": -9.11, "z": 17.13, "y": 14.6, "half": 1.5},
	{"kind": "pad", "x": -4.97, "z": 18.55, "y": 15.6, "half": 1.15},
	{"kind": "pad", "x": -0.67, "z": 19.19, "y": 16.6, "half": 1.15},
	{"kind": "pad", "x": 3.66, "z": 18.85, "y": 17.6, "half": 1.15},
	{"kind": "pad", "x": -0.82, "z": 23.39, "y": 17.4, "half": 1.1, "side": true},
	{"kind": "cache", "id": "t2", "x": -0.83, "z": 23.79, "y": 17.4, "turn": 3.11},
	{"kind": "beam", "x": 6.29, "z": 17.29, "y": 17.9, "to": [9.38, 20.2, 6.82]},
	{"kind": "blade", "x": 8.26, "z": 11.8, "y": 19, "turn": -0.4, "every": 2.7, "lead": 0.8},
	{"kind": "deck", "x": 9.4, "z": 3.42, "y": 20.4, "half": 3.1, "stage": 2},
	{"kind": "drift", "from": [10.83, -1.91], "to": [8.9, -6.47], "every": 6, "y": 20.6, "half": 1.5, "lead": 0},
	{"kind": "pad", "x": 6.31, "z": -9.01, "y": 21.4, "half": 1.2},
	{"kind": "drift", "from": [3.71, -11.41], "to": [5.38, -16.55], "every": 5.6, "y": 21.8, "half": 1.5, "lead": 0},
	{"kind": "pad", "x": 1.3, "z": -18.55, "y": 22.7, "half": 1.2},
	{"kind": "drift", "from": [-2.51, -17.82], "to": [-9.54, -15.26], "every": 6.4, "y": 23, "half": 1.5, "lead": 1.5},
	{"kind": "pad", "x": -12.43, "z": -11.59, "y": 24, "half": 1.2},
	{"kind": "pad", "x": -3.92, "z": -22.26, "y": 24.2, "half": 1.1, "side": true},
	{"kind": "cache", "id": "t3", "x": -3.99, "z": -22.65, "y": 24.2, "turn": 0.17},
	{"kind": "deck", "x": -11.88, "z": -5.29, "y": 25, "half": 3.1, "stage": 3},
	{"kind": "crumble", "x": -11.99, "z": -0.42, "y": 25.9, "half": 1.1},
	{"kind": "crumble", "x": -11.41, "z": 3.71, "y": 26.9, "half": 1.1},
	{"kind": "pad", "x": -9.46, "z": 7.39, "y": 27.9, "half": 1.1},
	{"kind": "crumble", "x": -6.36, "z": 10.18, "y": 28.9, "half": 1.1},
	{"kind": "crumble", "x": -2.49, "z": 11.74, "y": 29.9, "half": 1.1},
	{"kind": "pad", "x": 1.67, "z": 11.88, "y": 30.9, "half": 1.1},
	{"kind": "crumble", "x": 5.63, "z": 10.6, "y": 31.9, "half": 1.1},
	{"kind": "crumble", "x": 8.92, "z": 8.03, "y": 32.9, "half": 1.1},
	{"kind": "pad", "x": 11.13, "z": 4.5, "y": 33.9, "half": 1.1},
	{"kind": "pad", "x": -8.58, "z": 13.74, "y": 29.2, "half": 1.1, "side": true},
	{"kind": "cache", "id": "t4", "x": -8.8, "z": 14.08, "y": 29.2, "turn": 2.58},
	{"kind": "deck", "x": 11.4, "z": 0, "y": 34.9, "half": 3.1, "stage": 4},
	{"kind": "cap", "x": 10.07, "z": -4.91, "y": 35.2, "half": 1.35},
	{"kind": "cap", "x": 7.64, "z": -8.19, "y": 39.6, "half": 1.35},
	{"kind": "cap", "x": 4.2, "z": -10.38, "y": 44, "half": 1.35},
	{"kind": "pad", "x": 10.64, "z": -11.41, "y": 40.6, "half": 1.1, "side": true},
	{"kind": "cache", "id": "t5", "x": 10.91, "z": -11.7, "y": 40.6, "turn": -0.75},
	{"kind": "deck", "x": -0.37, "z": -10.59, "y": 48.4, "half": 3.1, "stage": 5},
	{"kind": "pad", "x": -3.57, "z": -6.71, "y": 49.4, "half": 1.15},
	{"kind": "shelf", "x": -6.37, "z": -4.14, "y": 50.4, "half": 1.15},
	{"kind": "pad", "x": -7.58, "z": -0.53, "y": 51.4, "half": 1.15},
	{"kind": "shelf", "x": -6.89, "z": 3.21, "y": 52.4, "half": 1.15},
	{"kind": "pad", "x": -4.47, "z": 6.15, "y": 53.4, "half": 1.15},
	{"kind": "shelf", "x": -0.93, "z": 7.54, "y": 54.4, "half": 1.15},
	{"kind": "pad", "x": 2.85, "z": 7.05, "y": 55.4, "half": 1.15},
	{"kind": "shelf", "x": 5.91, "z": 4.78, "y": 56.4, "half": 1.15},
	{"kind": "pad", "x": 7.48, "z": 1.32, "y": 57.4, "half": 1.15},
	{"kind": "shelf", "x": 7.19, "z": -2.47, "y": 58.4, "half": 1.15},
	{"kind": "pad", "x": 5.09, "z": -5.65, "y": 59.4, "half": 1.15},
	{"kind": "pad", "x": 6, "z": 10.39, "y": 55.6, "half": 1.1, "side": true},
	{"kind": "cache", "id": "t6", "x": 6.2, "z": 10.74, "y": 55.6, "turn": -2.62},
	# END
	{"kind": "hearth", "x": -11, "z": -6, "y": 60.35},
	{"kind": "prize", "x": -2, "z": -14.5, "y": 60.3, "turn": 0.2},
	{"kind": "exit", "x": -17, "z": 5.5, "y": 60.3, "turn": 2.0, "when": "done"},
]

static func keep_off(_x: float, _z: float) -> bool: return false
static func raw_height(_x: float, _z: float) -> float: return 24.0
static func pick_tile(_x: float, _z: float) -> String: return "jademoss"
